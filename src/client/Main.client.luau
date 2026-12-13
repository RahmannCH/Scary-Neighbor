--!strict

-- Playtest client: panel tengah yang berubah sesuai snapshot publik.
-- Role hanya datang dari RoundPrivate (payload milik pemain sendiri).
-- Tidak menyentuh nameplate dan highlight. Itu urusan server dan POV audit.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Boot UI first: the menu must be on screen before waiting on server remotes.
-- Otherwise a slow or missing remote leaves the player with an empty screen.
local intents: RemoteEvent? = nil
local publicState: RemoteEvent? = nil
local privateState: RemoteEvent? = nil

local INDIGO = Color3.fromRGB(18, 22, 42)
local RAISED = Color3.fromRGB(34, 40, 66)
local AMBER = Color3.fromRGB(255, 205, 112)
local TEAL = Color3.fromRGB(112, 225, 205)
local PAPER = Color3.fromRGB(244, 238, 222)
local DANGER = Color3.fromRGB(255, 112, 105)
local GREEN = Color3.fromRGB(105, 225, 145)

local gui = Instance.new("ScreenGui")
gui.Name = "SNPlaytest"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromScale(0.42, 0.52)
panel.BackgroundColor3 = INDIGO
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Parent = gui

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -24, 0, 44)
title.Position = UDim2.fromOffset(12, 12)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextSize = 30
title.TextColor3 = PAPER
title.TextXAlignment = Enum.TextXAlignment.Center
title.Parent = panel

local body = Instance.new("TextLabel")
body.Name = "Body"
body.Size = UDim2.new(1, -24, 0, 150)
body.Position = UDim2.fromOffset(12, 64)
body.BackgroundTransparency = 1
body.Font = Enum.Font.GothamMedium
body.TextSize = 16
body.TextColor3 = PAPER
body.TextWrapped = true
body.TextYAlignment = Enum.TextYAlignment.Top
body.Parent = panel

local notice = Instance.new("TextLabel")
notice.Name = "Notice"
notice.Size = UDim2.new(1, -24, 0, 30)
notice.Position = UDim2.fromOffset(12, 218)
notice.BackgroundTransparency = 1
notice.Font = Enum.Font.GothamMedium
notice.TextSize = 14
notice.TextColor3 = TEAL
notice.TextXAlignment = Enum.TextXAlignment.Center
notice.Parent = panel

local ROUND_LABEL: { [string]: string } = {
	MainMenu = "Main Menu",
	Lobby = "Lobby Teras",
	ClassSelect = "Pilih Kelas",
	ReadyGate = "Siap",
	Countdown = "Hitung Mundur",
	RoleReveal = "Role Reveal",
	Playing = "Playing",
	Ended = "Ended",
}

local classCards: { { name: string, skill: string } } = {
	{ name = "Scout", skill = "Lebih cepat, buka rute." },
	{ name = "Detective", skill = "Hint kunci terkuantisasi." },
	{ name = "Bagger", skill = "Bawa dua kunci." },
	{ name = "Brave", skill = "Tahan dan rescue." },
	{ name = "Leader", skill = "Ping publik terbatas." },
}

local snapshot: { [string]: any } = {}
local privatePayload: { [string]: any } = {}
local noticeText: string = ""

local function fire(intent: string)
	if intents then
		intents:FireServer(intent)
	end
end

local function rosterLines(): string
	local roster = snapshot.roster
	if type(roster) ~= "table" or #roster == 0 then
		return "Belum ada peserta."
	end
	local lines = {}
	for _, entry in roster do
		if type(entry) == "table" then
			local label = tostring(entry.name)
			if entry.isBot then
				label = label .. " [BOT]"
			end
			label = label .. (entry.ready and " - SIAP" or " - belum siap")
			table.insert(lines, label)
		end
	end
	return table.concat(lines, "\n")
end

local function queueLines(): string
	local queueCount = tonumber(snapshot.queueCount) or 0
	if queueCount <= 0 then
		return ""
	end
	return "\nMenunggu ronde berikutnya: " .. queueCount .. " pemain."
end

local function countdownText(): string
	local endsAt = tonumber(snapshot.countdownEndsAt) or 0
	if endsAt <= 0 then
		return rosterLines() .. "\n\nMenghitung mundur..."
	end
	local remain = math.max(0, math.ceil(endsAt - os.clock()))
	return rosterLines() .. "\n\nMulai dalam " .. remain .. " detik. Gerak dibatasi."
end

local pendingButtons: { TextButton } = {}

local function clearPending()
	for _, old in pendingButtons do
		old:Destroy()
	end
	table.clear(pendingButtons)
end

local function addButton(text: string, color: Color3, isPrimary: boolean, intent: string, offsetY: number)
	local b = Instance.new("TextButton")
	b.Name = "Btn_" .. intent
	b.AnchorPoint = Vector2.new(0.5, 0)
	b.Position = UDim2.fromScale(0.5, 1) + UDim2.fromOffset(0, -offsetY)
	if isPrimary then
		b.Size = UDim2.fromOffset(280, 54)
		b.BackgroundColor3 = color
		b.Font = Enum.Font.GothamBold
		b.TextSize = 20
		b.TextColor3 = Color3.fromRGB(24, 20, 10)
	else
		b.Size = UDim2.fromOffset(200, 40)
		b.BackgroundColor3 = color
		b.Font = Enum.Font.GothamBold
		b.TextSize = 16
		b.TextColor3 = PAPER
	end
	b.Text = text
	b.Parent = panel
	b.Activated:Connect(function()
		b.Active = false
		fire(intent)
	end)
	table.insert(pendingButtons, b)
	return b
end

local function render()
	clearPending()
	local state: string = tostring(snapshot.state or "MainMenu")
	title.Text = ROUND_LABEL[state] or state

	if state == "MainMenu" then
		body.Text = "Masuk ke teras rumah. Semua slot bot menunggu. Kamu yang menentukan mulai."
		addButton("Masuk Lobby", AMBER, true, "EnterLobby", 66)
	elseif state == "Lobby" or state == "ReadyGate" or state == "ClassSelect" then
		local gate = snapshot.gate
		local readyCount = 0
		local humanCount = 0
		if type(gate) == "table" then
			readyCount = tonumber(gate.readyCount) or 0
			humanCount = tonumber(gate.humanCount) or 0
		end
		body.Text = rosterLines()
			.. queueLines()
			.. "\nSiap: "
			.. readyCount
			.. "/"
			.. humanCount
			.. " manusia. Bot tidak bisa memulai ronde."
		if state == "ClassSelect" then
			local lines = {}
			for _, card in classCards do
				table.insert(lines, card.name .. " - " .. card.skill)
			end
			body.Text = body.Text .. "\n\n" .. table.concat(lines, "\n")
			addButton("Tutup Kelas", AMBER, true, "CloseClass", 66)
		else
			addButton("Siap", GREEN, true, "Ready", 122)
			addButton("Belum Siap", RAISED, false, "Unready", 66)
			addButton("Lihat Kelas", TEAL, false, "OpenClassCard", 12)
		end
	elseif state == "Countdown" then
		body.Text = countdownText()
		addButton("Batal Siap", DANGER, true, "Unready", 66)
	elseif state == "RoleReveal" then
		if not privatePayload.role then
			body.Text = "Menunggu role..."
		else
			local role = tostring(privatePayload.role)
			local className = tostring(privatePayload.className or "")
			local objective = tostring(privatePayload.objective or "")
			body.Text = role
				.. (className ~= "" and " - " .. className or "")
				.. "\n\n"
				.. objective
				.. "\n\nKamu boleh bergerak pelan. Sprint mati sampai Playing."
		end
	elseif state == "Playing" then
		local role = tostring(privatePayload.role or "Role belum diterima")
		local objective = tostring(privatePayload.objective or "")
		body.Text = role
			.. "\n"
			.. objective
			.. "\n\nMode playtest flow. Gameplay kunci, basement, grab, dan rescue belum masuk."
			.. queueLines()
	elseif state == "Ended" then
		body.Text = "Ronde selesai.\n\n" .. rosterLines() .. queueLines()
		addButton("Rematch", AMBER, true, "Rematch", 122)
		addButton("Menu", RAISED, false, "Menu", 66)
	end

	if noticeText ~= "" then
		notice.Text = noticeText
	else
		notice.Text = ""
	end
end

-- Render the boot menu first, then bind remotes when the server provides them.
render()
print("[SN] Client UI ready")

task.spawn(function()
	intents = ReplicatedStorage:WaitForChild("RoundIntent") :: RemoteEvent
	publicState = ReplicatedStorage:WaitForChild("RoundPublic") :: RemoteEvent
	privateState = ReplicatedStorage:WaitForChild("RoundPrivate") :: RemoteEvent
	privateState.OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" then
			return
		end
		if payload.role then
			privatePayload = payload
			noticeText = ""
		else
			noticeText = tostring(payload.text or "")
		end
		render()
	end)
	publicState.OnClientEvent:Connect(function(nextSnapshot: any)
		if type(nextSnapshot) ~= "table" then
			return
		end
		local prevState = tostring(snapshot.state or "MainMenu")
		snapshot = nextSnapshot
		if tostring(snapshot.state or "MainMenu") ~= prevState then
			noticeText = ""
		end
		if snapshot.state ~= "RoleReveal" and snapshot.state ~= "Playing" then
			privatePayload = {}
		end
		render()
	end)
end)

-- Countdown timer is derived from snapshot endsAt, so refresh the label without a new remote.
task.spawn(function()
	while true do
		task.wait(1)
		if tostring(snapshot.state or "") == "Countdown" then
			body.Text = countdownText()
		end
	end
end)

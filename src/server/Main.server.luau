--!nonstrict

-- Roblox glue only: remotes, intent validation, public payload fan-out, private role stub.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StateNames = require(Shared.StateNames)
local Payloads = require(Shared.Payloads)
local RoundStateMachine = require(ServerScriptService.Server.RoundStateMachine)

local VALID_INTENTS = table.freeze({
	EnterLobby = true,
	OpenClassCard = true,
	CloseClass = true,
	Ready = true,
	Unready = true,
	Rematch = true,
	Menu = true,
})

local INTENT_BUDGET = 10
local INTENT_WINDOW = 1
local BOT_IDS = { "bot1", "bot2" }

local machine = RoundStateMachine.new({
	now = os.clock,
	roundState = StateNames.RoundState,
})
local intents = Instance.new("RemoteEvent")
intents.Name = "RoundIntent"
intents.Parent = ReplicatedStorage

local publicState = Instance.new("RemoteEvent")
publicState.Name = "RoundPublic"
publicState.Parent = ReplicatedStorage

local privateState = Instance.new("RemoteEvent")
privateState.Name = "RoundPrivate"
privateState.Parent = ReplicatedStorage

local function idOf(player): string
	return tostring(player.UserId)
end

local function broadcast()
	local snapshot = machine:publicSnapshot()
	local ok, path = Payloads.assertPublic(snapshot)
	if not ok then
		warn(`public snapshot rejected at {path}`)
		return
	end
	publicState:FireAllClients(snapshot)
end

local function sendPrivate(player)
	local payload = machine:rolePayloadFor(idOf(player))
	if payload then
		privateState:FireClient(player, payload)
	end
end

local buckets: { [any]: { count: number, start: number } } = {}

local function withinBudget(player): boolean
	local bucket = buckets[player]
	local now = os.clock()
	if not bucket or now - bucket.start >= INTENT_WINDOW then
		buckets[player] = { count = 1, start = now }
		return true
	end
	bucket.count += 1
	return bucket.count <= INTENT_BUDGET
end

local function applyIntent(player, intent: string): (boolean, string)
	local id = idOf(player)
	if intent == "EnterLobby" then
		return machine:enterLobby(id)
	elseif intent == "OpenClassCard" then
		return machine:openClass(id)
	elseif intent == "CloseClass" then
		return machine:closeClass()
	elseif intent == "Ready" then
		return machine:setReady(id, true)
	elseif intent == "Unready" then
		return machine:setReady(id, false)
	elseif intent == "Rematch" then
		return machine:rematch(id)
	elseif intent == "Menu" then
		-- Per-player leave. backToMenu() is server-wide and must never be reachable from one client.
		local state = machine:state()
		if
			state == StateNames.RoundState.Lobby
			or state == StateNames.RoundState.ClassSelect
			or state == StateNames.RoundState.ReadyGate
		then
			return machine:leaveLobby(id)
		end
		return machine:removePlayer(id)
	end
	return false, "unknown intent"
end

intents.OnServerEvent:Connect(function(player, intent: any)
	if type(intent) ~= "string" or not VALID_INTENTS[intent] then
		return
	end
	if not withinBudget(player) then
		return
	end
	local ok, reason = applyIntent(player, intent)
	if not ok then
		privateState:FireClient(player, { key = "intent", text = reason })
	end
	sendPrivate(player)
	broadcast()
end)

Players.PlayerAdded:Connect(function(player)
	-- Join lands in MainMenu. Only the EnterLobby intent puts a player in the lobby (R1).
	sendPrivate(player)
	broadcast()
end)

Players.PlayerRemoving:Connect(function(player)
	buckets[player] = nil
	machine:removePlayer(idOf(player))
	broadcast()
end)

for _, player in Players:GetPlayers() do
	sendPrivate(player)
end
for _, botId in BOT_IDS do
	machine:enterLobby(botId, true)
end
broadcast()

-- Server driver: advances Countdown and RoleReveal on time. endRound stays a stub until a win condition exists.
local DRIVER_TICK = 0.1

task.spawn(function()
	while true do
		task.wait(DRIVER_TICK)
		local state = machine:state()
		local advanced = false
		if state == StateNames.RoundState.Countdown then
			local endsAt = machine:countdownStatus().endsAt
			if endsAt and os.clock() >= endsAt then
				advanced = machine:finishCountdown()
			end
		elseif state == StateNames.RoundState.RoleReveal then
			local endsAt = machine:revealStatus().endsAt
			if endsAt and os.clock() >= endsAt then
				advanced = machine:revealDone()
			end
		end
		-- Broadcast on any state change, including a denied finish that cancelled or settled.
		if machine:state() ~= state or advanced then
			broadcast()
			for _, player in Players:GetPlayers() do
				sendPrivate(player)
			end
		end
	end
end)

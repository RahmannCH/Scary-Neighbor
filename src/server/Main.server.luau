--!nonstrict

-- Roblox glue only: remotes, intent validation, public payload fan-out, private role stub.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

Lighting.ClockTime = 0.2
Lighting.GeographicLatitude = 45
Lighting.Ambient = Color3.fromRGB(13, 15, 31)
Lighting.OutdoorAmbient = Color3.fromRGB(20, 23, 36)
Lighting.FogColor = Color3.fromRGB(18, 23, 41)
Lighting.FogStart = 40
Lighting.FogEnd = 220

local function part(name: string, size: Vector3, pos: Vector3, color: Color3, collide: boolean?)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = collide ~= false
	p.Size = size
	p.Position = pos
	p.Color = color
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = Workspace
	return p
end

local oldMap = Workspace:FindFirstChild("SNMap")
if oldMap then
	oldMap:Destroy()
end
local map = Instance.new("Folder")
map.Name = "SNMap"
map.Parent = Workspace

local function mpart(name: string, size: Vector3, pos: Vector3, color: Color3, collide: boolean?)
	local p = part(name, size, pos, color, collide)
	p.Parent = map
	return p
end

mpart("Baseplate", Vector3.new(160, 1, 160), Vector3.new(0, -0.5, 0), Color3.fromRGB(28, 38, 28))
mpart("LobbyPorch", Vector3.new(40, 1, 10), Vector3.new(0, 0.55, 24), Color3.fromRGB(82, 61, 43))
mpart("HouseFoundation", Vector3.new(57, 1, 45), Vector3.new(0, 0.55, -4), Color3.fromRGB(71, 69, 64))
mpart("FoyerFloor", Vector3.new(18, 1, 22), Vector3.new(-13, 1.05, 6), Color3.fromRGB(107, 77, 48))
mpart("LivingFloor", Vector3.new(20, 1, 22), Vector3.new(14, 1.05, 6), Color3.fromRGB(97, 66, 46))
mpart("BasementDoor", Vector3.new(6, 7, 1), Vector3.new(0, 4.6, -12), Color3.fromRGB(41, 56, 51))
mpart("BasementPit", Vector3.new(17, 1, 15), Vector3.new(0, -9.5, -20), Color3.fromRGB(31, 41, 36))
mpart("FrontWallLeft", Vector3.new(24, 10, 1), Vector3.new(-16.5, 6, 18.5), Color3.fromRGB(92, 61, 48))
mpart("FrontWallRight", Vector3.new(24, 10, 1), Vector3.new(16.5, 6, 18.5), Color3.fromRGB(92, 61, 48))
mpart("FrontWallTop", Vector3.new(9, 3, 1), Vector3.new(0, 9.5, 18.5), Color3.fromRGB(92, 61, 48))
mpart("BackWall", Vector3.new(57, 10, 1), Vector3.new(0, 6, -26.5), Color3.fromRGB(84, 56, 46))
mpart("LeftWall", Vector3.new(1, 10, 45), Vector3.new(-28.5, 6, -4), Color3.fromRGB(84, 56, 46))
mpart("RightWall", Vector3.new(1, 10, 45), Vector3.new(28.5, 6, -4), Color3.fromRGB(84, 56, 46))
mpart("Roof", Vector3.new(60, 1, 48), Vector3.new(0, 11.5, -4), Color3.fromRGB(33, 36, 46))
mpart("HedgeFront", Vector3.new(56, 5.2, 2), Vector3.new(0, 3.1, 54), Color3.fromRGB(26, 51, 28))

local spawn = Instance.new("SpawnLocation")
spawn.Name = "LobbySpawn"
spawn.Anchored = true
spawn.Size = Vector3.new(24, 1, 24)
spawn.Position = Vector3.new(0, 0.6, 42)
spawn.Color = Color3.fromRGB(89, 69, 48)
spawn.AllowTeamChangeOnTouch = false
spawn.Enabled = true
spawn.Duration = 0
spawn.Neutral = true
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.BottomSurface = Enum.SurfaceType.Smooth
spawn.Parent = map

local lantern = mpart(
	"LobbyLantern",
	Vector3.new(1, 1, 1),
	Vector3.new(0, 4, 42),
	Color3.fromRGB(255, 205, 112),
	false
)
local lanternLight = Instance.new("PointLight")
lanternLight.Color = Color3.fromRGB(255, 205, 112)
lanternLight.Brightness = 2
lanternLight.Range = 32
lanternLight.Parent = lantern

local basementGlow = mpart(
	"BasementGlow",
	Vector3.new(1, 1, 1),
	Vector3.new(0, -3, -20),
	Color3.fromRGB(115, 242, 204),
	false
)
local basementLight = Instance.new("PointLight")
basementLight.Color = Color3.fromRGB(115, 242, 204)
basementLight.Brightness = 1.2
basementLight.Range = 26
basementLight.Parent = basementGlow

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

local rng = Random.new()
local machine = RoundStateMachine.new({
	now = os.clock,
	roundState = StateNames.RoundState,
	random = function(n)
		return rng:NextInteger(1, n)
	end,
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

local function broadcast(): boolean
	local snapshot = machine:publicSnapshot()
	local ok, path = Payloads.assertPublic(snapshot)
	if not ok then
		warn(`public snapshot rejected at {path}`)
		return false
	end
	publicState:FireAllClients(snapshot)
	return true
end

local function sendPrivate(player)
	local payload = machine:rolePayloadFor(idOf(player))
	if payload then
		local ok, path = Payloads.assertRolePayload(payload)
		if not ok then
			warn(`private payload rejected for player {player.UserId} at {path}`)
			return
		end
		privateState:FireClient(player, payload)
	end
end

-- ponytail: public broadcast retry flag; retries in driver tick until success.
local publicDirty = false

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
		return machine:closeClass(id)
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
		warn(`intent rejected {intent}: {reason}`)
		privateState:FireClient(player, { key = "intent", text = "Aksi tidak bisa dilakukan sekarang." })
	end
	sendPrivate(player)
	if broadcast() then
		publicDirty = false
	else
		publicDirty = true
		warn("intent broadcast rejected")
	end
end)

Players.PlayerAdded:Connect(function(player)
	-- Join lands in MainMenu. Only the EnterLobby intent puts a player in the lobby (R1).
	sendPrivate(player)
	if broadcast() then
		publicDirty = false
	else
		publicDirty = true
		warn("PlayerAdded broadcast rejected")
	end
end)

Players.PlayerRemoving:Connect(function(player)
	buckets[player] = nil
	machine:removePlayer(idOf(player))
	if broadcast() then
		publicDirty = false
	else
		publicDirty = true
		warn("PlayerRemoving broadcast rejected")
	end
end)

for _, player in Players:GetPlayers() do
	sendPrivate(player)
end
for _, botId in BOT_IDS do
	machine:enterLobby(botId, true)
end
if broadcast() then
	publicDirty = false
else
	publicDirty = true
	warn("boot broadcast rejected")
end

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
		-- Broadcast on any state change, including a denied finish that cancelled or settled. Retries via publicDirty until success.
		if machine:state() ~= state or advanced or publicDirty then
			-- Private first, then broadcast, same as every other path. Private is idempotent on retry.
			for _, player in Players:GetPlayers() do
				sendPrivate(player)
			end
			if broadcast() then
				publicDirty = false
			else
				publicDirty = true
				warn("driver broadcast rejected")
			end
		end
	end
end)

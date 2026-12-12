--!strict

local RoundState: { [string]: string } = table.freeze({
	MainMenu = "MainMenu",
	Lobby = "Lobby",
	ClassSelect = "ClassSelect",
	ReadyGate = "ReadyGate",
	Countdown = "Countdown",
	RoleReveal = "RoleReveal",
	Playing = "Playing",
	Ended = "Ended",
} :: { [string]: string })

local PlayerState: { [string]: string } = table.freeze({
	Active = "Active",
	Hidden = "Hidden",
	Channeling = "Channeling",
	Transforming = "Transforming",
	Stunned = "Stunned",
	Held = "Held",
	Captured = "Captured",
	Escaped = "Escaped",
	Spectator = "Spectator",
	QueueSpectator = "QueueSpectator",
} :: { [string]: string })

-- Base priority, highest first, same order as flow-state-machine 1.3.
-- Terminal Escaped/Captured sit below Spectator but still never yield to Held.
local BASE_PRIORITY = table.freeze({
	PlayerState.QueueSpectator,
	PlayerState.Spectator,
	PlayerState.Escaped,
	PlayerState.Captured,
	PlayerState.Held,
	PlayerState.Active,
})

local BASE_RANK: { [string]: number } = {}
for index, name in BASE_PRIORITY do
	BASE_RANK[name] = index
end

local OVERLAY_RULES: { [string]: { [string]: boolean } } = {
	[PlayerState.Active] = {
		[PlayerState.Hidden] = true,
		[PlayerState.Channeling] = true,
		[PlayerState.Transforming] = true,
		[PlayerState.Stunned] = true,
	},
	[PlayerState.Held] = {
		[PlayerState.Stunned] = true,
	},
	[PlayerState.Channeling] = {
		[PlayerState.Stunned] = true,
	},
	[PlayerState.Transforming] = {
		[PlayerState.Stunned] = true,
	},
}

local function isRoundState(name: string): boolean
	return RoundState[name] ~= nil
end

local function isPlayerState(name: string): boolean
	return PlayerState[name] ~= nil
end

-- True when `overlay` may temporarily sit on top of `base`.
local function canOverlay(base: string, overlay: string): boolean
	local rules = OVERLAY_RULES[base]
	return rules ~= nil and rules[overlay] == true
end

-- True when `incoming` persists over `current` as a base state.
local function outranks(incoming: string, current: string): boolean
	local incomingRank = BASE_RANK[incoming]
	local currentRank = BASE_RANK[current]
	if incomingRank == nil or currentRank == nil then
		return false
	end
	return incomingRank < currentRank
end

local StateNames = table.freeze({
	RoundState = RoundState,
	PlayerState = PlayerState,
	isRoundState = isRoundState,
	isPlayerState = isPlayerState,
	canOverlay = canOverlay,
	outranks = outranks,
})

assert(canOverlay(PlayerState.Active, PlayerState.Hidden))
assert(canOverlay(PlayerState.Active, PlayerState.Stunned))
assert(canOverlay(PlayerState.Channeling, PlayerState.Stunned))
assert(not canOverlay(PlayerState.Captured, PlayerState.Held))
assert(not canOverlay(PlayerState.Escaped, PlayerState.Held))
assert(not canOverlay(PlayerState.QueueSpectator, PlayerState.Stunned))
assert(not canOverlay(PlayerState.Held, PlayerState.Hidden))
assert(outranks(PlayerState.Escaped, PlayerState.Held))
assert(outranks(PlayerState.Captured, PlayerState.Held))
assert(not outranks(PlayerState.Held, PlayerState.Captured))

return StateNames

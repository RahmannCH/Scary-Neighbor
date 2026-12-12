--!strict

-- HUD visibility matrix from flow-state-machine.md section 4.
-- V visible, H hidden, K contextual, P partial or censored.
local V, H, K, P = "V", "H", "K", "P"

local FIELDS = table.freeze({
	"timer",
	"objective",
	"lockDot",
	"roleChip",
	"inventory",
	"ability",
	"stamina",
	"feed",
	"notify",
	"pause",
	"nameplate",
	"highlight",
})

local MATRIX: { [string]: { string } } = {
	MainMenu = { H, H, H, H, H, H, H, H, K, V, H, H },
	Lobby = { H, H, H, H, H, H, H, K, V, V, V, H },
	ClassSelect = { H, H, H, H, H, H, H, H, K, K, V, H },
	ReadyGate = { H, H, H, H, H, H, H, K, V, V, V, H },
	Countdown = { H, H, H, H, H, H, H, K, V, K, V, H },
	RoleReveal = { H, K, H, V, H, H, H, H, V, K, H, H },
	["Playing"] = { V, V, V, V, V, V, K, V, V, V, H, K },
	["Playing:Neighbor"] = { V, V, V, V, V, V, K, V, V, V, H, K },
	["Playing:Monster"] = { V, V, V, V, H, V, K, V, V, V, H, K },
	Hidden = { V, P, H, P, H, K, H, P, K, V, H, H },
	Transforming = { V, P, H, P, H, H, K, P, V, V, H, K },
	Channeling = { V, V, K, V, K, H, K, V, K, V, H, K },
	Stunned = { V, P, H, P, H, H, H, P, K, V, H, H },
	Held = { V, P, H, P, H, K, K, P, V, K, H, V },
	Captured = { V, P, H, P, H, H, H, P, V, V, H, V },
	Escaped = { H, H, H, P, H, H, H, P, K, V, H, H },
	Spectator = { V, H, P, H, H, H, H, P, K, V, H, H },
	QueueSpectator = { V, H, P, H, H, H, H, P, K, V, H, H },
	Ended = { H, H, H, V, H, H, H, K, V, V, V, H },
}

local function forState(stateName: string): { [string]: string }
	local row = MATRIX[stateName]
	assert(row, `unknown HUD state {stateName}`)
	local result: { [string]: string } = {}
	for index, field in FIELDS do
		result[field] = row[index]
	end
	return result
end

-- Compact rows, used by tests and UI to detect permanent stacking.
local function isVisible(stateName: string, field: string): boolean
	local row = forState(stateName)
	local value = row[field]
	assert(value, `unknown HUD field {field}`)
	return value == V
end

assert(forState("Playing").nameplate == H)
assert(forState("Playing:Monster").inventory == H)
assert(forState("Hidden").objective == P)
assert(forState("Hidden").inventory == H)
assert(forState("Lobby").nameplate == V)
assert(isVisible("Countdown", "timer") == false)
assert(isVisible("Captured", "highlight"))

return table.freeze({
	FIELDS = FIELDS,
	forState = forState,
	isVisible = isVisible,
})

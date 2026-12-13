--!strict

-- Public payloads may never carry these fields, at any depth.
local FORBIDDEN_FIELDS: { [string]: boolean } = {
	role = true,
	Role = true,
	neighborIdentity = true,
	preferredClass = true,
	PreferredClass = true,
	keyPosition = true,
	keySeed = true,
	seed = true,
	playerRole = true,
	monster = true,
	code = true,
	lobbyCode = true,
	password = true,
	passwordHash = true,
	accessCode = true,
	reservedAccessCode = true,
	hostUserId = true,
	searchToken = true,
	-- Lobby entry secrets: code, password, and host identity stay server only (E6, E12).
	code = true,
	lobbyCode = true,
	password = true,
	passwordHash = true,
	accessCode = true,
	reservedAccessCode = true,
	hostUserId = true,
	searchToken = true,
}

-- The one public payload: RoundStateMachine.publicSnapshot. Validator below enforces this shape.
local PUBLIC_PAYLOADS = table.freeze({
	PublicSnapshot = { "state", "roundId", "roster", "queueCount", "gate", "countdownEndsAt" },
})

local PRIVATE_PAYLOADS = table.freeze({
	RolePayload = { "role", "className", "objective" },
	OwnSelection = { "className" },
})

-- ponytail: salinan beku ROUND_STATES dari StateNames.RoundState kanonik, drift dijaga payload_test T-PAY-009, migrasi ClassSelect wajib update keduanya.
local ROUND_STATES: { [string]: boolean } = table.freeze({
	MainMenu = true,
	Lobby = true,
	ClassSelect = true,
	ReadyGate = true,
	Countdown = true,
	RoleReveal = true,
	Playing = true,
	Ended = true,
})

local MAX_STRUCTURE_DEPTH = 8
local MAX_STRUCTURE_VISITS = 1024

local function findForbidden(
	value: any,
	path: string,
	depth: number,
	seen: { [any]: boolean },
	budget: { count: number }
): string?
	if type(value) ~= "table" then
		return nil
	end
	if depth > MAX_STRUCTURE_DEPTH then
		return path
	end
	if seen[value] then
		return path
	end
	budget.count += 1
	if budget.count > MAX_STRUCTURE_VISITS then
		return path
	end
	seen[value] = true
	for key, child in value do
		local childPath = path .. "." .. tostring(key)
		if type(key) == "string" and FORBIDDEN_FIELDS[key] then
			return childPath
		end
		local nested = findForbidden(child, childPath, depth + 1, seen, budget)
		if nested then
			return nested
		end
	end
	seen[value] = nil
	return nil
end

local SNAPSHOT_FIELDS: { [string]: boolean } = {
	state = true,
	roundId = true,
	roster = true,
	queueCount = true,
	gate = true,
	countdownEndsAt = true,
}

local ROSTER_FIELDS: { [string]: boolean } = {
	name = true,
	isBot = true,
	ready = true,
}

local GATE_FIELDS: { [string]: boolean } = {
	readyCount = true,
	humanCount = true,
}

local FORBIDDEN_ROSTER_NAMES: { [string]: boolean } = {
	neighbor = true,
	kid = true,
	scout = true,
	detective = true,
	bagger = true,
	brave = true,
	leader = true,
}

local function isValidRosterName(name: any): boolean
	if type(name) ~= "string" then
		return false
	end
	local length = #name
	if length < 1 or length > 64 then
		return false
	end
	if string.find(name, "[^%w_%-%.]") then
		return false
	end
	if FORBIDDEN_ROSTER_NAMES[string.lower(name)] then
		return false
	end
	if string.find(string.lower(name), "neighbor", 1, true) then
		return false
	end
	return true
end

local function isIntegerInRange(value: any, min: number, max: number): boolean
	return type(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value == math.floor(value)
		and value >= min
		and value <= max
end

local function rosterDenseCount(roster: any): number?
	local count = 0
	for index in roster do
		if type(index) ~= "number" or index ~= index or index ~= math.floor(index) or index < 1 then
			return nil
		end
		count += 1
		if count > 64 then
			return nil
		end
	end
	for index = 1, count do
		if roster[index] == nil then
			return nil
		end
	end
	return count
end

-- Denylist stays second layer: a future field named role still fails even if shape code changes.
local function assertPublic(payload: any): (boolean, string?)
	if type(payload) ~= "table" then
		return false, "payload must be a table"
	end
	if getmetatable(payload) ~= nil then
		return false, "payload.metatable"
	end
	local forbidden = findForbidden(payload, "payload", 0, {}, { count = 0 })
	if forbidden then
		return false, forbidden
	end
	if
		payload.state == nil
		or payload.roundId == nil
		or payload.roster == nil
		or payload.queueCount == nil
		or payload.gate == nil
	then
		return false, "payload missing required field"
	end
	for key in payload do
		if type(key) ~= "string" or not SNAPSHOT_FIELDS[key] then
			return false, "payload." .. tostring(key)
		end
	end
	if type(payload.state) ~= "string" or not ROUND_STATES[payload.state] then
		return false, "payload.state"
	end
	if not isIntegerInRange(payload.roundId, 0, 2147483647) then
		return false, "payload.roundId"
	end
	if not isIntegerInRange(payload.queueCount, 0, 64) then
		return false, "payload.queueCount"
	end
	if payload.countdownEndsAt ~= nil then
		local endsAt = payload.countdownEndsAt
		if
			type(endsAt) ~= "number"
			or endsAt ~= endsAt
			or endsAt == math.huge
			or endsAt == -math.huge
			or endsAt < 0
			or endsAt >= 9007199254740992
		then
			return false, "payload.countdownEndsAt"
		end
	end
	if type(payload.roster) ~= "table" then
		return false, "payload.roster must be a table"
	end
	if getmetatable(payload.roster) ~= nil then
		return false, "payload.roster.metatable"
	end
	local rosterCount = rosterDenseCount(payload.roster)
	if rosterCount == nil then
		return false, "payload.roster"
	end
	for index = 1, rosterCount do
		local entry = payload.roster[index]
		if type(entry) ~= "table" then
			return false, "payload.roster entry shape"
		end
		if getmetatable(entry) ~= nil then
			return false, "payload.roster entry metatable"
		end
		if not isValidRosterName(entry.name) or type(entry.isBot) ~= "boolean" or type(entry.ready) ~= "boolean" then
			return false, "payload.roster entry shape"
		end
		for key in entry do
			if type(key) ~= "string" or not ROSTER_FIELDS[key] then
				return false, "payload.roster entry." .. tostring(key)
			end
		end
	end
	if type(payload.gate) ~= "table" then
		return false, "payload.gate must be a table"
	end
	if getmetatable(payload.gate) ~= nil then
		return false, "payload.gate.metatable"
	end
	for key in payload.gate do
		if type(key) ~= "string" or not GATE_FIELDS[key] then
			return false, "payload.gate." .. tostring(key)
		end
	end
	if not isIntegerInRange(payload.gate.readyCount, 0, 64) or not isIntegerInRange(payload.gate.humanCount, 0, 64) then
		return false, "payload.gate shape"
	end
	if payload.gate.readyCount > payload.gate.humanCount then
		return false, "payload.gate"
	end
	return true, nil
end

-- RolePayload is the only payload allowed to carry a role, and only to its owner.
local function assertRolePayload(payload: any): (boolean, string?)
	if type(payload) ~= "table" then
		return false, "payload must be a table"
	end
	local ok, result, reason = pcall(function()
		for key in payload do
			if key ~= "role" and key ~= "className" and key ~= "objective" then
				return false, "payload." .. tostring(key)
			end
		end
		if payload.role ~= "Kid" and payload.role ~= "Neighbor" then
			return false, "payload.role"
		end
		for _, field in { "className", "objective" } do
			local value = payload[field]
			if value ~= nil and (type(value) ~= "string" or #value > 256) then
				return false, "payload." .. field
			end
		end
		return true, nil
	end)
	if not ok then
		return false, "payload hostile"
	end
	return result, reason
end

local validSnapshot: any = {
	state = "Lobby",
	roundId = 1,
	roster = { { name = "a", isBot = false, ready = true } },
	queueCount = 0,
	gate = { readyCount = 1, humanCount = 1 },
	countdownEndsAt = nil,
}
local ok, path = assertPublic(validSnapshot)
assert(ok and path == nil, tostring(path))
assert(not assertPublic({ note = "bot1 adalah Neighbor" }))
assert(not assertPublic({
	state = "Lobby",
	roundId = 1,
	roster = { { name = "a", isBot = false, ready = true } },
	queueCount = 0,
	gate = { readyCount = 1, humanCount = 1 },
	extra = true,
}))
assert(not assertPublic({
	state = "Lobby",
	roundId = 1,
	roster = { { name = "a", isBot = false, ready = true, role = "Neighbor" } },
	queueCount = 0,
	gate = { readyCount = 1, humanCount = 1 },
}))
assert(not assertPublic({
	state = "Lobby",
	roundId = 1,
	roster = { { name = "Neighbor", isBot = false, ready = true } },
	queueCount = 0,
	gate = { readyCount = 1, humanCount = 1 },
}))
local badState = table.clone(validSnapshot)
badState.state = "FakeState123"
assert(not assertPublic(badState))
local nanRound = table.clone(validSnapshot)
nanRound.roundId = 0 / 0
assert(not assertPublic(nanRound))
local badName = table.clone(validSnapshot)
badName.roster = { { name = "NEIGHBOR", isBot = false, ready = true } }
assert(not assertPublic(badName))
local cyclic: any = table.clone(validSnapshot)
cyclic.self = cyclic
assert(not assertPublic(cyclic))
assert(assertRolePayload({ role = "Kid", className = "Scout" }))
assert(not assertRolePayload({ className = "Scout" }))
assert(not assertRolePayload({ role = "Monster" }))
assert(not assertRolePayload({ role = "Kid", neighborIdentity = "kid2" }))

return table.freeze({
	PUBLIC_PAYLOADS = PUBLIC_PAYLOADS,
	PRIVATE_PAYLOADS = PRIVATE_PAYLOADS,
	FORBIDDEN_FIELDS = table.freeze(FORBIDDEN_FIELDS),
	ROUND_STATES = ROUND_STATES,
	assertPublic = assertPublic,
	assertRolePayload = assertRolePayload,
})

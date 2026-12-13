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
}

-- The one public payload: RoundStateMachine.publicSnapshot. Validator below enforces this shape.
local PUBLIC_PAYLOADS = table.freeze({
	PublicSnapshot = { "state", "roundId", "roster", "queueCount", "gate", "countdownEndsAt" },
})

local PRIVATE_PAYLOADS = table.freeze({
	RolePayload = { "role", "className", "objective" },
	OwnSelection = { "className" },
})

local function findForbidden(value: any, path: string): string?
	if type(value) ~= "table" then
		return nil
	end
	for key, child in value do
		local childPath = path .. "." .. tostring(key)
		if type(key) == "string" and FORBIDDEN_FIELDS[key] then
			return childPath
		end
		local nested = findForbidden(child, childPath)
		if nested then
			return nested
		end
	end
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

local SECRET_TOKENS: { [string]: boolean } = {
	Neighbor = true,
	Kid = true,
	Scout = true,
}

-- Denylist stays second layer: a future field named role still fails even if shape code changes.
local function assertPublic(payload: any): (boolean, string?)
	if type(payload) ~= "table" then
		return false, "payload must be a table"
	end
	local forbidden = findForbidden(payload, "payload")
	if forbidden then
		return false, forbidden
	end
	if type(payload.state) ~= "string" then
		return false, "payload.state must be a string"
	end
	if type(payload.roundId) ~= "number" then
		return false, "payload.roundId must be a number"
	end
	if type(payload.queueCount) ~= "number" then
		return false, "payload.queueCount must be a number"
	end
	if payload.countdownEndsAt ~= nil and type(payload.countdownEndsAt) ~= "number" then
		return false, "payload.countdownEndsAt must be a number or nil"
	end
	if type(payload.roster) ~= "table" then
		return false, "payload.roster must be a table"
	end
	if type(payload.gate) ~= "table" then
		return false, "payload.gate must be a table"
	end
	for key in payload do
		if type(key) ~= "string" or not SNAPSHOT_FIELDS[key] then
			return false, "payload." .. tostring(key)
		end
	end
	for index, entry in payload.roster do
		if type(index) ~= "number" or type(entry) ~= "table" then
			return false, "payload.roster"
		end
		if type(entry.name) ~= "string" or type(entry.isBot) ~= "boolean" or type(entry.ready) ~= "boolean" then
			return false, "payload.roster entry shape"
		end
		if SECRET_TOKENS[entry.name] then
			return false, "payload.roster entry name"
		end
		for key in entry do
			if type(key) ~= "string" or not ROSTER_FIELDS[key] then
				return false, "payload.roster entry." .. tostring(key)
			end
		end
	end
	if type(payload.gate.readyCount) ~= "number" or type(payload.gate.humanCount) ~= "number" then
		return false, "payload.gate shape"
	end
	for key in payload.gate do
		if type(key) ~= "string" or not GATE_FIELDS[key] then
			return false, "payload.gate." .. tostring(key)
		end
	end
	return true, nil
end

-- RolePayload is the only payload allowed to carry a role, and only to its owner.
local function assertRolePayload(payload: any): (boolean, string?)
	if type(payload) ~= "table" then
		return false, "payload must be a table"
	end
	if type(payload.role) ~= "string" then
		return false, "payload.role must be a string"
	end
	return true, nil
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
assert(assertRolePayload({ role = "Kid", className = "Scout" }))
assert(not assertRolePayload({ className = "Scout" }))

return table.freeze({
	PUBLIC_PAYLOADS = PUBLIC_PAYLOADS,
	PRIVATE_PAYLOADS = PRIVATE_PAYLOADS,
	FORBIDDEN_FIELDS = table.freeze(FORBIDDEN_FIELDS),
	assertPublic = assertPublic,
	assertRolePayload = assertRolePayload,
})

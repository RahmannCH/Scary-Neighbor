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

-- Documentation of what each payload may carry. Validator below is the runtime guard.
local PUBLIC_PAYLOADS = table.freeze({
	LobbyRoster = { "players", "readyCount", "humanCount", "gateOpen" },
	ClassDetail = { "className", "skillName", "cooldown", "available" },
	GateStatus = { "readyCount", "humanCount", "blockers" },
	CountdownSnapshot = { "endsAt", "roster", "mode", "tipCount" },
	CountdownCancelled = { "reason" },
	RoundStartPublic = { "roundId", "playerCount" },
	EndResult = { "outcome", "reason", "neighborRevealed", "stats", "mvp" },
	Notify = { "key", "text" },
	Feed = { "key", "text" },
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

-- Rejects forbidden fields at any depth. Returns ok plus the offending path.
local function assertPublic(payload: any): (boolean, string?)
	if type(payload) ~= "table" then
		return false, "payload must be a table"
	end
	local forbidden = findForbidden(payload, "payload")
	if forbidden then
		return false, forbidden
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

local ok, path = assertPublic({ roster = { { name = "a", ready = true } }, endsAt = 10 })
assert(ok and path == nil)
assert(not assertPublic({ players = { { name = "a", role = "Neighbor" } } }))
assert(not assertPublic({ neighborIdentity = "x" }))
assert(assertRolePayload({ role = "Kid", className = "Scout" }))
assert(not assertRolePayload({ className = "Scout" }))

return table.freeze({
	PUBLIC_PAYLOADS = PUBLIC_PAYLOADS,
	PRIVATE_PAYLOADS = PRIVATE_PAYLOADS,
	FORBIDDEN_FIELDS = table.freeze(FORBIDDEN_FIELDS),
	assertPublic = assertPublic,
	assertRolePayload = assertRolePayload,
})

--!strict

-- Pure entry rules for the Play sheet, server browser, and lobby codes.
-- No Roblox API: clock, random, and friend predicate are injected.
-- Owner decisions still open (code format, password length, capacity): parameters, not locked numbers.
local EntryRules = {}
EntryRules.__index = EntryRules

local DEFAULTS = table.freeze({
	capacity = 6,
	codeLength = 8,
	lobbyTtl = 1800,
	searchTimeout = 20,
	failWindow = 60,
	failLimit = 5,
	entryTtl = 30,
	entryLimit = 20,
})

-- No 0 O 1 I: unreadable in chat and on a poster.
local CODE_ALPHABET = "ACDEFGHJKLMNPQRSTUVWXYZ23456789"

-- One text for every join failure. The detailed reason stays in server logs.
local GENERIC_JOIN_ERROR = "Tidak bisa masuk server itu."

-- Not cryptography: short lived lobby password, rate limit is the real protection.
local function hashText(text: string): string
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 4294967296
	end
	return tostring(h)
end

local function passwordDigest(code: string, password: string): string
	return hashText(code .. ":" .. password)
end

function EntryRules.new(options: any?)
	local opts = options or {}
	local self = setmetatable({
		_now = opts.now or function(): number
			return 0
		end,
		_rng = opts.rng or function(_n: number): number
			return 1
		end,
		_isFriends = opts.isFriends or function(_a: any, _b: any): boolean
			return false
		end,
		_capacity = opts.capacity or DEFAULTS.capacity,
		_codeLength = opts.codeLength or DEFAULTS.codeLength,
		_lobbyTtl = opts.lobbyTtl or DEFAULTS.lobbyTtl,
		_searchTimeout = opts.searchTimeout or DEFAULTS.searchTimeout,
		_failWindow = opts.failWindow or DEFAULTS.failWindow,
		_failLimit = opts.failLimit or DEFAULTS.failLimit,
		_entryTtl = opts.entryTtl or DEFAULTS.entryTtl,
		_entryLimit = opts.entryLimit or DEFAULTS.entryLimit,
		_players = {},
		_lobbies = {},
		_entries = {},
		_pidFails = {},
		_codeFails = {},
		_nextLobbyId = 0,
		_nextEntryId = 0,
		_nextToken = 0,
	}, EntryRules) :: any
	return self
end

local function playerFor(self: any, pid: string): any
	local player = self._players[pid]
	if not player then
		player = { phase = "Idle", token = 0, deadline = nil, lobbyId = nil }
		self._players[pid] = player
	end
	return player
end

local function recentFails(self: any, bucket: any, key: string, now: number): { number }
	local list = bucket[key]
	if not list then
		return {}
	end
	local kept = {}
	for _, at in list do
		if now - at < self._failWindow then
			table.insert(kept, at)
		end
	end
	bucket[key] = kept
	return kept
end

local function isLocked(self: any, pid: string, code: string?, now: number): boolean
	if #recentFails(self, self._pidFails, pid, now) >= self._failLimit then
		return true
	end
	if code and #recentFails(self, self._codeFails, code, now) >= self._failLimit then
		return true
	end
	return false
end

local function recordFail(self: any, pid: string, code: string?, now: number)
	local pidList = self._pidFails[pid] or {}
	table.insert(pidList, now)
	self._pidFails[pid] = pidList
	if code then
		local codeList = self._codeFails[code] or {}
		table.insert(codeList, now)
		self._codeFails[code] = codeList
	end
end

local function lobbyExpired(self: any, lobby: any, now: number): boolean
	return now >= lobby.createdAt + self._lobbyTtl
end

local function lobbyHasRoom(self: any, lobby: any): boolean
	-- Capacity counts humans: a lobby full of bots still lets a human in.
	return #lobby.humans < self._capacity
end

local function generateCode(self: any): string?
	local existing = {}
	for _, lobby in self._lobbies do
		if lobby.code then
			existing[lobby.code] = true
		end
	end
	for _ = 1, 100 do
		local chars = {}
		for index = 1, self._codeLength do
			local pick = ((self._rng(#CODE_ALPHABET) - 1) % #CODE_ALPHABET) + 1
			chars[index] = string.sub(CODE_ALPHABET, pick, pick)
		end
		local code = table.concat(chars)
		if not existing[code] then
			return code
		end
	end
	-- ponytail: 100 collisions means the code space is broken, not unlucky. Widen codeLength then.
	return nil
end

local function accessAllows(self: any, lobby: any, pid: string, password: string?): boolean
	if lobby.access == "Public" then
		return true
	end
	if lobby.access == "Friends" then
		return self._isFriends(pid, lobby.hostId) == true
	end
	if lobby.access == "Password" then
		if type(password) ~= "string" or lobby.passwordHash == nil then
			return false
		end
		return lobby.passwordHash == passwordDigest(lobby.code or "", password)
	end
	return false
end

local function admit(self: any, pid: string, lobby: any)
	table.insert(lobby.humans, pid)
	local player = playerFor(self, pid)
	player.phase = "Admitted"
	player.lobbyId = lobby.id
	player.deadline = nil
end

-- Most humans first, then lowest id: deterministic and testable.
local function candidates(self: any, now: number): { any }
	local list = {}
	for _, lobby in self._lobbies do
		if
			lobby.access == "Public"
			and lobby.code ~= nil
			and not lobby.started
			and not lobbyExpired(self, lobby, now)
			and lobbyHasRoom(self, lobby)
		then
			table.insert(list, lobby)
		end
	end
	table.sort(list, function(a, b)
		if #a.humans ~= #b.humans then
			return #a.humans > #b.humans
		end
		return a.id < b.id
	end)
	return list
end

function EntryRules.startQuickJoin(self: any, pid: string): any
	local player = playerFor(self, pid)
	if player.phase == "Admitted" then
		return { status = "Admitted", lobbyId = player.lobbyId }
	end
	self._nextToken += 1
	player.phase = "Searching"
	player.token = self._nextToken
	player.deadline = self._now() + self._searchTimeout
	return { status = "Searching", token = player.token }
end

-- Cancel bumps the token: any late match confirmation for the old token is dropped.
function EntryRules.cancelSearch(self: any, pid: string): number
	local player = playerFor(self, pid)
	self._nextToken += 1
	player.token = self._nextToken
	player.phase = "Idle"
	player.deadline = nil
	return player.token
end

function EntryRules.confirmMatch(self: any, pid: string, token: number): (boolean, any?)
	local player = playerFor(self, pid)
	if player.phase ~= "Searching" or player.token ~= token then
		return false, nil
	end
	local now = self._now()
	if player.deadline == nil or now >= player.deadline then
		player.phase = "Idle"
		player.deadline = nil
		return false, nil
	end
	local list = candidates(self, now)
	local picked = list[1]
	if not picked then
		return self:createLobby(pid)
	end
	admit(self, pid, picked)
	return true, picked.id
end

function EntryRules.createLobby(self: any, pid: string, options: any?): (boolean, any)
	local player = playerFor(self, pid)
	if player.phase == "Admitted" then
		return false, "already in lobby"
	end
	local opts = options or {}
	local access = opts.access or "Public"
	if access ~= "Public" and access ~= "Password" and access ~= "Friends" then
		return false, "bad access"
	end
	if access == "Password" and (type(opts.password) ~= "string" or #opts.password < 1) then
		return false, "password required"
	end
	local code = generateCode(self)
	if not code then
		return false, "code space exhausted"
	end
	self._nextLobbyId += 1
	local lobby = {
		id = self._nextLobbyId,
		code = code,
		passwordHash = if access == "Password" then passwordDigest(code, opts.password) else nil,
		hostId = pid,
		createdAt = self._now(),
		started = false,
		access = access,
		humans = { pid },
	}
	self._lobbies[lobby.id] = lobby
	player.phase = "Admitted"
	player.lobbyId = lobby.id
	player.deadline = nil
	return true, lobby.id
end

function EntryRules.joinByCode(self: any, pid: string, code: string?, password: string?): (boolean, string?)
	local now = self._now()
	local player = playerFor(self, pid)
	if player.phase == "Admitted" then
		return false, GENERIC_JOIN_ERROR
	end
	if type(code) ~= "string" or isLocked(self, pid, code, now) then
		local attempted = if type(code) == "string" then code else nil
		recordFail(self, pid, attempted, now)
		return false, GENERIC_JOIN_ERROR
	end
	local lobby = nil
	for _, candidate in self._lobbies do
		if candidate.code == code then
			lobby = candidate
			break
		end
	end
	local allowed = lobby ~= nil
		and not lobby.started
		and not lobbyExpired(self, lobby, now)
		and lobbyHasRoom(self, lobby)
		and accessAllows(self, lobby, pid, password)
	if not allowed then
		recordFail(self, pid, code, now)
		return false, GENERIC_JOIN_ERROR
	end
	admit(self, pid, lobby)
	return true, nil
end

function EntryRules.joinByEntry(self: any, pid: string, entryId: number, password: string?): (boolean, string?)
	local entry = self._entries[entryId]
	if not entry or self._now() >= entry.expiresAt then
		return false, GENERIC_JOIN_ERROR
	end
	local lobby = self._lobbies[entry.lobbyId]
	if not lobby then
		return false, GENERIC_JOIN_ERROR
	end
	return self:joinByCode(pid, lobby.code, password)
end

-- Browser lists only Public and Password lobbies: private lobbies are reachable by code only.
function EntryRules.refreshBrowser(self: any, _pid: string): { any }
	local now = self._now()
	for entryId, entry in self._entries do
		if now >= entry.expiresAt then
			self._entries[entryId] = nil
		end
	end
	local listed = {}
	for _, lobby in self._lobbies do
		if
			(lobby.access == "Public" or lobby.access == "Password")
			and lobby.code ~= nil
			and not lobby.started
			and not lobbyExpired(self, lobby, now)
			and lobbyHasRoom(self, lobby)
		then
			table.insert(listed, lobby)
		end
	end
	table.sort(listed, function(a, b)
		return a.id < b.id
	end)
	local result = {}
	for index = 1, math.min(#listed, self._entryLimit) do
		local lobby = listed[index]
		self._nextEntryId += 1
		local entryId = self._nextEntryId
		self._entries[entryId] = { lobbyId = lobby.id, expiresAt = now + self._entryTtl }
		table.insert(result, {
			entryId = entryId,
			displayName = `Server {lobby.id}`,
			access = lobby.access,
			humans = #lobby.humans,
			acceptingJoin = true,
		})
	end
	return result
end

-- Host leaves: leadership goes to the earliest remaining human and the old code dies.
function EntryRules.leaveLobby(self: any, pid: string)
	local player = playerFor(self, pid)
	local lobbyId = player.lobbyId
	player.phase = "Idle"
	player.lobbyId = nil
	if not lobbyId then
		return
	end
	local lobby = self._lobbies[lobbyId]
	if not lobby then
		return
	end
	local kept = {}
	for _, member in lobby.humans do
		if member ~= pid then
			table.insert(kept, member)
		end
	end
	lobby.humans = kept
	if #kept == 0 then
		self._lobbies[lobbyId] = nil
		for entryId, entry in self._entries do
			if entry.lobbyId == lobbyId then
				self._entries[entryId] = nil
			end
		end
		return
	end
	if lobby.hostId == pid then
		lobby.hostId = kept[1]
		lobby.code = nil
		lobby.passwordHash = nil
	end
end

function EntryRules.tick(self: any)
	local now = self._now()
	for _, player in self._players do
		if player.phase == "Searching" and player.deadline and now >= player.deadline then
			player.phase = "Idle"
			player.deadline = nil
		end
	end
	for entryId, entry in self._entries do
		if now >= entry.expiresAt then
			self._entries[entryId] = nil
		end
	end
end

-- Round start closes the lobby: code expires and joins stop.
function EntryRules.markStarted(self: any, lobbyId: number)
	local lobby = self._lobbies[lobbyId]
	if lobby then
		lobby.started = true
	end
end

function EntryRules.phaseOf(self: any, pid: string): string
	return playerFor(self, pid).phase
end

function EntryRules.lobbyOf(self: any, pid: string): number?
	return playerFor(self, pid).lobbyId
end

function EntryRules.lobbyCode(self: any, lobbyId: number): string?
	local lobby = self._lobbies[lobbyId]
	return if lobby then lobby.code else nil
end

function EntryRules.hostOf(self: any, lobbyId: number): string?
	local lobby = self._lobbies[lobbyId]
	return if lobby then lobby.hostId else nil
end

return table.freeze({
	new = EntryRules.new,
	startQuickJoin = EntryRules.startQuickJoin,
	cancelSearch = EntryRules.cancelSearch,
	confirmMatch = EntryRules.confirmMatch,
	createLobby = EntryRules.createLobby,
	joinByCode = EntryRules.joinByCode,
	joinByEntry = EntryRules.joinByEntry,
	refreshBrowser = EntryRules.refreshBrowser,
	leaveLobby = EntryRules.leaveLobby,
	tick = EntryRules.tick,
	markStarted = EntryRules.markStarted,
	phaseOf = EntryRules.phaseOf,
	lobbyOf = EntryRules.lobbyOf,
	lobbyCode = EntryRules.lobbyCode,
	hostOf = EntryRules.hostOf,
	GENERIC_JOIN_ERROR = GENERIC_JOIN_ERROR,
	DEFAULTS = DEFAULTS,
})

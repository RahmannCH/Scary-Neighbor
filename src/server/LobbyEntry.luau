--!strict

-- Pure lobby entry rules. No Roblox API, no os.clock: time, random, and the friends predicate are injected.
local LobbyEntry = {}
LobbyEntry.__index = LobbyEntry

local CAPACITY = 6
local LOBBY_TTL_SECONDS = 30 * 60
local SEARCH_TIMEOUT_SECONDS = 10
local ENTRY_TTL_SECONDS = 30
local ENTRY_LIMIT = 20
local CODE_LENGTH = 8
-- No 0 O 1 I: the code gets read aloud and typed by hand.
local CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local MAX_CODE_ATTEMPTS = 64
local MAX_FAILURES = 5
local FAILURE_WINDOW_SECONDS = 60
local LOCK_SECONDS = 60
local JOIN_FAILED = "Server tidak tersedia."

local PUBLIC_ACCESS = "Public"
local PASSWORD_ACCESS = "Password"
local FRIENDS_ACCESS = "FriendsOnly"

export type Options = {
	now: (() -> number)?,
	random: ((n: number) -> number)?,
	isFriends: ((joinerId: string, hostId: string) -> boolean)?,
	enterLobby: ((playerId: string, lobbyId: string) -> ())?,
}

export type Lobby = {
	id: number,
	code: string,
	hostId: string,
	access: string,
	passwordHash: string?,
	-- Join order matters: host transfer goes to the earliest remaining human.
	participants: { string },
	started: boolean,
	expiresAt: number,
}

local function hashPassword(password: string): string
	local hash = 5381
	for index = 1, #password do
		hash = (hash * 33 + string.byte(password, index)) % 2147483647
	end
	return string.format("%08x", hash)
end

local function participantCount(lobby: Lobby): number
	return #lobby.participants
end

local function indexOf(list: { string }, value: string): number?
	for index, item in list do
		if item == value then
			return index
		end
	end
	return nil
end

function LobbyEntry.new(options: Options?)
	local opts: Options = options or {}
	return setmetatable({
		_now = opts.now or function(): number
			return 0
		end,
		_random = opts.random,
		_isFriends = opts.isFriends or function(): boolean
			return false
		end,
		_enterLobby = opts.enterLobby or function() end,
		_players = {} :: { [string]: any },
		_lobbies = {} :: { [string]: Lobby },
		_entries = {} :: { [number]: any },
		_failures = {} :: { [string]: any },
		_nextId = 0,
		_nextEntryId = 0,
	}, LobbyEntry) :: any
end

function LobbyEntry._player(self: any, id: string): any
	local player = self._players[id]
	if not player then
		player = { phase = "Idle", token = 0, deadline = nil }
		self._players[id] = player
	end
	return player
end

function LobbyEntry._sweep(self: any)
	local now = self._now()
	for code, lobby in self._lobbies do
		if now >= lobby.expiresAt then
			self._lobbies[code] = nil
		end
	end
end

function LobbyEntry._expire(self: any, id: string)
	local player = self._players[id]
	if player and player.phase == "Searching" and player.deadline and self._now() >= player.deadline then
		player.phase = "Idle"
		player.token += 1
		player.deadline = nil
	end
end

function LobbyEntry._locked(self: any, key: string): boolean
	local record = self._failures[key]
	if not record then
		return false
	end
	local now = self._now()
	if record.lockedUntil then
		if now < record.lockedUntil then
			return true
		end
		self._failures[key] = nil
		return false
	end
	if now - record.windowStart >= FAILURE_WINDOW_SECONDS then
		self._failures[key] = nil
	end
	return false
end

function LobbyEntry._recordFailure(self: any, key: string)
	local now = self._now()
	local record = self._failures[key]
	if not record or now - record.windowStart >= FAILURE_WINDOW_SECONDS then
		record = { count = 0, windowStart = now, lockedUntil = nil }
		self._failures[key] = record
	end
	record.count += 1
	if record.count >= MAX_FAILURES then
		record.lockedUntil = now + LOCK_SECONDS
	end
end

function LobbyEntry._admit(self: any, id: string, lobby: Lobby)
	local player = self:_player(id)
	player.phase = "Admitted"
	player.deadline = nil
	player.lobbyId = lobby.code
	self._enterLobby(id, lobby.code)
end

function LobbyEntry._generateCode(self: any): string?
	if not self._random then
		return nil
	end
	for _ = 1, MAX_CODE_ATTEMPTS do
		local chars = table.create(CODE_LENGTH)
		for index = 1, CODE_LENGTH do
			local pick = math.clamp(self._random(#CODE_ALPHABET), 1, #CODE_ALPHABET)
			chars[index] = string.sub(CODE_ALPHABET, pick, pick)
		end
		local code = table.concat(chars)
		if self._lobbies[code] == nil then
			return code
		end
	end
	return nil
end

function LobbyEntry.quickJoin(self: any, id: string): (boolean, number)
	if type(id) ~= "string" or id == "" then
		return false, 0
	end
	self:_expire(id)
	local player = self:_player(id)
	if player.phase == "Admitted" then
		return false, player.token
	end
	player.token += 1
	player.phase = "Searching"
	player.deadline = self._now() + SEARCH_TIMEOUT_SECONDS
	return true, player.token
end

function LobbyEntry.cancelSearch(self: any, id: string): (boolean, number?)
	self:_expire(id)
	local player = self:_player(id)
	if player.phase ~= "Searching" then
		return false, player.token
	end
	player.token += 1
	player.phase = "Idle"
	player.deadline = nil
	return true, player.token
end

function LobbyEntry.tick(self: any)
	for id in self._players do
		self:_expire(id)
	end
	self:_sweep()
end

function LobbyEntry.entryPhase(self: any, id: string): string
	self:_expire(id)
	local player = self._players[id]
	return if player then player.phase else "Idle"
end

function LobbyEntry.createLobby(self: any, hostId: string, settings: any?): (Lobby?, string?)
	if type(hostId) ~= "string" or hostId == "" then
		return nil, "host required"
	end
	local player = self:_player(hostId)
	if player.phase == "Admitted" then
		return nil, "already in lobby"
	end
	local opts = settings or {}
	local access = opts.access or PUBLIC_ACCESS
	if access ~= PUBLIC_ACCESS and access ~= PASSWORD_ACCESS and access ~= FRIENDS_ACCESS then
		return nil, "bad access"
	end
	local passwordHash = nil
	if access == PASSWORD_ACCESS then
		if type(opts.password) ~= "string" or opts.password == "" then
			return nil, "password required"
		end
		passwordHash = hashPassword(opts.password)
	end
	self:_sweep()
	local code = self:_generateCode()
	if not code then
		return nil, "code unavailable"
	end
	self._nextId += 1
	local lobby: Lobby = {
		id = self._nextId,
		code = code,
		hostId = hostId,
		access = access,
		passwordHash = passwordHash,
		participants = { hostId },
		started = false,
		expiresAt = self._now() + LOBBY_TTL_SECONDS,
	}
	self._lobbies[code] = lobby
	player.phase = "Admitted"
	player.deadline = nil
	player.lobbyId = code
	return lobby, nil
end

function LobbyEntry.startLobby(self: any, code: string): (boolean, string)
	local lobby = self._lobbies[code]
	if not lobby then
		return false, "unknown lobby"
	end
	lobby.started = true
	return true, "started"
end

function LobbyEntry.joinLobby(self: any, id: string, code: string, password: string?): (boolean, string)
	if type(id) ~= "string" or id == "" or type(code) ~= "string" then
		return false, JOIN_FAILED
	end
	-- One lobby per player: a second admit would double-count capacity and split host order.
	if self:_player(id).phase == "Admitted" then
		return false, JOIN_FAILED
	end
	if self:_locked("p:" .. id) or self:_locked("c:" .. code) then
		return false, JOIN_FAILED
	end
	local lobby = self._lobbies[code]
	local allowed = false
	if lobby and not lobby.started and self._now() < lobby.expiresAt and participantCount(lobby) < CAPACITY then
		if lobby.access == FRIENDS_ACCESS then
			allowed = self._isFriends(id, lobby.hostId) == true
		elseif lobby.access == PASSWORD_ACCESS then
			allowed = type(password) == "string" and hashPassword(password) == lobby.passwordHash
		else
			allowed = true
		end
	end
	if not allowed then
		self:_recordFailure("p:" .. id)
		self:_recordFailure("c:" .. code)
		return false, JOIN_FAILED
	end
	if indexOf(lobby.participants, id) == nil then
		lobby.participants[#lobby.participants + 1] = id
	end
	self._failures["p:" .. id] = nil
	self:_admit(id, lobby)
	return true, "Admitted"
end

function LobbyEntry.confirmSearch(self: any, id: string, token: number, code: string, password: string?): (boolean, string)
	self:_expire(id)
	local player = self._players[id]
	if not player or player.phase ~= "Searching" or token ~= player.token then
		return false, "search expired"
	end
	return self:joinLobby(id, code, password)
end

function LobbyEntry.pickCandidate(self: any): Lobby?
	self:_sweep()
	local now = self._now()
	local best: any = nil
	local bestHumans = -1
	for _, lobby in self._lobbies do
		local humans = participantCount(lobby)
		if lobby.access == PUBLIC_ACCESS and not lobby.started and now < lobby.expiresAt and humans < CAPACITY then
			if best == nil then
				best = lobby
				bestHumans = humans
			elseif humans > bestHumans then
				best = lobby
				bestHumans = humans
			elseif humans == bestHumans and lobby.id < best.id then
				best = lobby
			end
		end
	end
	return best
end

function LobbyEntry.resolveSearch(self: any, id: string): (boolean, string)
	self:_expire(id)
	local player = self._players[id]
	if not player or player.phase ~= "Searching" then
		return false, "not searching"
	end
	local candidate = self:pickCandidate()
	if candidate then
		if self:joinLobby(id, candidate.code) then
			return true, "Admitted"
		end
		player.phase = "Idle"
		player.token += 1
		return false, JOIN_FAILED
	end
	local lobby = self:createLobby(id)
	if not lobby then
		player.phase = "Idle"
		player.token += 1
		return false, JOIN_FAILED
	end
	self:_admit(id, lobby)
	return true, "Admitted"
end

-- Browser entries are private to the requester and short lived: display data only, never code, password, or host id.
function LobbyEntry.refreshBrowser(self: any): { any }
	local now = self._now()
	for entryId, entry in self._entries do
		if now >= entry.expiresAt then
			self._entries[entryId] = nil
		end
	end
	self:_sweep()
	local listed = {}
	for _, lobby in self._lobbies do
		-- Friends only lobbies are not advertised (E15).
		if
			lobby.code ~= nil
			and (lobby.access == PUBLIC_ACCESS or lobby.access == PASSWORD_ACCESS)
			and not lobby.started
		then
			table.insert(listed, lobby)
		end
	end
	table.sort(listed, function(a, b)
		if participantCount(a) ~= participantCount(b) then
			return participantCount(a) > participantCount(b)
		end
		return a.id < b.id
	end)
	local result = {}
	for index = 1, math.min(#listed, ENTRY_LIMIT) do
		local lobby = listed[index]
		self._nextEntryId += 1
		local entryId = self._nextEntryId
		self._entries[entryId] = { code = lobby.code, expiresAt = now + ENTRY_TTL_SECONDS }
		table.insert(result, {
			entryId = entryId,
			displayName = "Server " .. lobby.id,
			access = lobby.access,
			participants = participantCount(lobby),
			capacity = CAPACITY,
			passwordRequired = lobby.access == PASSWORD_ACCESS,
		})
	end
	return result
end

function LobbyEntry.joinByEntry(self: any, id: string, entryId: number, password: string?): (boolean, string)
	local entry = self._entries[entryId]
	if not entry or self._now() >= entry.expiresAt then
		return false, JOIN_FAILED
	end
	return self:joinLobby(id, entry.code, password)
end

-- Host leaves: leadership goes to the earliest remaining human and the old code dies (E10).
function LobbyEntry.leaveLobby(self: any, id: string)
	local player = self._players[id]
	if not player then
		return
	end
	player.phase = "Idle"
	player.deadline = nil
	player.lobbyId = nil
	local foundCode = nil
	for code, lobby in self._lobbies do
		if indexOf(lobby.participants, id) then
			foundCode = code
			break
		end
	end
	if not foundCode then
		return
	end
	local lobby = self._lobbies[foundCode]
	table.remove(lobby.participants, indexOf(lobby.participants, id) :: number)
	if #lobby.participants == 0 then
		self._lobbies[foundCode] = nil
		return
	end
	if lobby.hostId == id then
		lobby.hostId = lobby.participants[1]
		lobby.passwordHash = nil
		local newCode = self:_generateCode()
		if newCode then
			lobby.code = newCode
			self._lobbies[foundCode] = nil
			self._lobbies[newCode] = lobby
		else
			-- ponytail: no code source means the old code must not keep opening; close the lobby instead.
			self._lobbies[foundCode] = nil
		end
	end
end

LobbyEntry.CAPACITY = CAPACITY
LobbyEntry.JOIN_FAILED = JOIN_FAILED

local selfClock = { value = 0 }
local selfEntry = LobbyEntry.new({
	now = function(): number
		return selfClock.value
	end,
	random = function(): number
		return 1
	end,
})
local selfLobby = selfEntry:createLobby("host")
assert(selfLobby ~= nil)
assert(#selfLobby.code == CODE_LENGTH)
assert(string.find(selfLobby.code, "[0O1I]") == nil)
assert(selfEntry:pickCandidate() == selfLobby)
assert(selfEntry:startLobby(selfLobby.code))
assert(selfEntry:pickCandidate() == nil)

return LobbyEntry

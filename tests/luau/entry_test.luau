--!nonstrict

local Payloads = require("../../src/shared/Payloads")
local LobbyEntry = require("../../src/server/LobbyEntry")

local function newEntry(options)
	local clock = { value = 0 }
	local admitted = {}
	local seed = 12345
	local opts = options or {}
	local entry = LobbyEntry.new({
		now = function()
			return clock.value
		end,
		random = opts.random or function(n)
			seed = (seed * 48271) % 2147483647
			return seed % n + 1
		end,
		isFriends = opts.isFriends,
		enterLobby = function(id, lobbyCode)
			table.insert(admitted, { id = id, code = lobbyCode })
		end,
	})
	return entry, clock, admitted
end

-- Deterministic pick list for code generation, clamped to the alphabet size.
local function sequenceRandom(picks)
	local cursor = 0
	return function(n)
		cursor += 1
		return math.clamp(picks[cursor] or 1, 1, n)
	end
end

return {
	{
		name = "T-ENTRY-001 QuickJoin from Idle searches, second search replaces the first",
		run = function()
			local entry, clock = newEntry()
			assert(entry:entryPhase("kid1") == "Idle")
			local ok, token = entry:quickJoin("kid1")
			assert(ok and token == 1)
			assert(entry:entryPhase("kid1") == "Searching")
			local okAgain, tokenAgain = entry:quickJoin("kid1")
			assert(okAgain and tokenAgain == 2)
			clock.value = 9
			entry:tick()
			assert(entry:entryPhase("kid1") == "Searching")
		end,
	},
	{
		name = "T-ENTRY-002 CancelSearch bumps token, stale confirm never admits",
		run = function()
			local entry, _, admitted = newEntry()
			local _, token = entry:quickJoin("kid1")
			local cancelled, nextToken = entry:cancelSearch("kid1")
			assert(cancelled and nextToken == token + 1)
			assert(entry:entryPhase("kid1") == "Idle")
			assert(entry:confirmSearch("kid1", token, "ANYCODE") == false)
			assert(#admitted == 0)
		end,
	},
	{
		name = "T-ENTRY-003 Search deadline returns to Idle",
		run = function()
			local entry, clock = newEntry()
			entry:quickJoin("kid1")
			clock.value = 9
			entry:tick()
			assert(entry:entryPhase("kid1") == "Searching")
			clock.value = 10
			entry:tick()
			assert(entry:entryPhase("kid1") == "Idle")
		end,
	},
	{
		name = "T-ENTRY-010 Pick only eligible public lobbies, most humans, tie-break id",
		run = function()
			local entry = newEntry()
			local a = entry:createLobby("hostA")
			local b = entry:createLobby("hostB")
			local c = entry:createLobby("hostC", { access = "Password", password = "pw" })
			local d = entry:createLobby("hostD", { access = "FriendsOnly" })
			local e = entry:createLobby("hostE")
			assert(a and b and c and d and e)
			assert(entry:startLobby(e.code))
			assert(entry:joinLobby("k1", b.code))
			assert(entry:joinLobby("k2", b.code))
			local picked = entry:pickCandidate()
			assert(picked and picked.code == b.code)
			assert(entry:joinLobby("k3", a.code))
			assert(entry:joinLobby("k4", a.code))
			picked = entry:pickCandidate()
			assert(picked and picked.code == a.code, "tie-break smaller id")
		end,
	},
	{
		name = "T-ENTRY-011 Empty candidate list creates a lobby instead of idling",
		run = function()
			local entry, _, admitted = newEntry()
			assert(entry:pickCandidate() == nil)
			assert(entry:quickJoin("kid1"))
			assert(entry:resolveSearch("kid1"))
			assert(entry:entryPhase("kid1") == "Admitted")
			local lobby = entry:pickCandidate()
			assert(lobby and lobby.hostId == "kid1")
			assert(#admitted == 1 and admitted[1].id == "kid1")
		end,
	},
	{
		name = "T-ENTRY-013 Capacity 6 rejects the seventh participant",
		run = function()
			local entry, _, admitted = newEntry()
			local lobby = entry:createLobby("host")
			for i = 1, 5 do
				assert(entry:joinLobby("k" .. i, lobby.code))
			end
			local ok, reason = entry:joinLobby("k6", lobby.code)
			assert(not ok and reason == LobbyEntry.JOIN_FAILED)
			assert(#admitted == 5)
			assert(entry:pickCandidate() == nil)
		end,
	},
	{
		name = "T-ENTRY-020 Secrets stay out of public payloads and error text",
		run = function()
			local base = {
				state = "Lobby",
				roundId = 1,
				roster = { { name = "kid1", isBot = false, ready = true } },
				queueCount = 0,
				gate = { readyCount = 1, humanCount = 1 },
			}
			assert(Payloads.assertPublic(base))
			for _, field in {
				"code",
				"lobbyCode",
				"password",
				"passwordHash",
				"accessCode",
				"reservedAccessCode",
				"hostUserId",
				"searchToken",
			} do
				local top = table.clone(base)
				top[field] = "secret"
				assert(Payloads.assertPublic(top) == false, field)
				local nested = table.clone(base)
				nested.gate = { readyCount = 1, humanCount = 1 }
				nested.gate[field] = "secret"
				assert(Payloads.assertPublic(nested) == false, field .. " nested")
			end
			local entry = newEntry()
			local ok, reason = entry:joinLobby("kid1", "SECRETXX")
			assert(not ok)
			assert(string.find(reason, "SECRETXX", 1, true) == nil)
		end,
	},
	{
		name = "T-ENTRY-021 Every join failure shares one generic text",
		run = function()
			local function failText(prepare)
				local entry, clock = newEntry()
				local code, password = prepare(entry, clock)
				local ok, reason = entry:joinLobby("probe", code, password)
				assert(not ok)
				return reason
			end
			local texts = {
				failText(function()
					return "NOPE0000"
				end),
				failText(function(entry)
					local lobby = entry:createLobby("host", { access = "Password", password = "right" })
					return lobby.code, "wrong"
				end),
				failText(function(entry)
					local lobby = entry:createLobby("host", { access = "FriendsOnly" })
					return lobby.code
				end),
				failText(function(entry)
					local lobby = entry:createLobby("host")
					for i = 1, 5 do
						entry:joinLobby("fill" .. i, lobby.code)
					end
					return lobby.code
				end),
				failText(function(entry)
					local lobby = entry:createLobby("host")
					entry:startLobby(lobby.code)
					return lobby.code
				end),
				failText(function(entry, clock)
					local lobby = entry:createLobby("host")
					clock.value = 1800
					return lobby.code
				end),
			}
			for _, text in texts do
				assert(text == LobbyEntry.JOIN_FAILED, tostring(text))
			end
		end,
	},
	{
		name = "T-ENTRY-022 Lobby expiry boundary and started lobbies",
		run = function()
			local entry, clock = newEntry()
			local lobby = entry:createLobby("host")
			clock.value = 100
			assert(entry:joinLobby("k1", lobby.code))
			clock.value = 1800
			assert(entry:joinLobby("k2", lobby.code) == false)
			clock.value = 1801
			assert(entry:joinLobby("k3", lobby.code) == false)

			local started, _, _ = newEntry()
			local startedLobby = started:createLobby("host2")
			assert(started:startLobby(startedLobby.code))
			assert(started:joinLobby("k4", startedLobby.code) == false)
		end,
	},
	{
		name = "T-ENTRY-024 Five failures in 60 seconds lock, then recover",
		run = function()
			local entry, clock = newEntry()
			local lobby = entry:createLobby("host")
			for i = 0, 4 do
				clock.value = i
				assert(entry:joinLobby("probe", "WRONG" .. i) == false)
			end
			clock.value = 59
			local ok, reason = entry:joinLobby("probe", lobby.code)
			assert(not ok and reason == LobbyEntry.JOIN_FAILED)
			clock.value = 65
			assert(entry:joinLobby("probe", lobby.code))
		end,
	},
	{
		name = "T-ENTRY-025 Friends predicate gates the lobby with the same text",
		run = function()
			local friends = false
			local entry = newEntry({
				isFriends = function()
					return friends
				end,
			})
			local lobby = entry:createLobby("host", { access = "FriendsOnly" })
			local ok, reason = entry:joinLobby("kid1", lobby.code)
			assert(not ok and reason == LobbyEntry.JOIN_FAILED)
			friends = true
			assert(entry:joinLobby("kid2", lobby.code))
		end,
	},
	{
		name = "T-ENTRY-027 Code collision regenerates, exhaustion fails closed",
		run = function()
			local picks = {}
			for _ = 1, 8 do
				table.insert(picks, 1)
			end
			for _ = 1, 8 do
				table.insert(picks, 1)
			end
			for _ = 1, 8 do
				table.insert(picks, 2)
			end
			local entry = newEntry({ random = sequenceRandom(picks) })
			local first = entry:createLobby("hostA")
			local second = entry:createLobby("hostB")
			assert(first and second)
			assert(first.code ~= second.code)
			local count = 0
			for _ in entry._lobbies do
				count += 1
			end
			assert(count == 2)

			local stuck = newEntry({ random = function()
				return 1
			end })
			assert(stuck:createLobby("h1"))
			local failed, why = stuck:createLobby("h2")
			assert(failed == nil and why == "code unavailable")
		end,
	},
}

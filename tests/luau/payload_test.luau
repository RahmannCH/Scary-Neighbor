--!nonstrict

local StateNames = require("../../src/shared/StateNames")
local Payloads = require("../../src/shared/Payloads")
local RoundStateMachine = require("../../src/server/RoundStateMachine")

local RoundState = StateNames.RoundState

local function base()
	return {
		state = "Lobby",
		roundId = 1,
		roster = { { name = "kid1", isBot = false, ready = true } },
		queueCount = 0,
		gate = { readyCount = 1, humanCount = 1 },
		countdownEndsAt = nil,
	}
end

local function rejects(mutate)
	local snapshot = base()
	mutate(snapshot)
	local ok, path = pcall(Payloads.assertPublic, snapshot)
	assert(ok, "validator threw: " .. tostring(path))
	assert(Payloads.assertPublic(snapshot) == false, "must reject: " .. tostring(Payloads.assertPublic(snapshot)))
end

local function accepts(mutate)
	local snapshot = base()
	if mutate then
		mutate(snapshot)
	end
	local ok, path = Payloads.assertPublic(snapshot)
	assert(ok, tostring(path))
end

local function machineAt(targetState)
	local clock = { value = 0 }
	local stateSeed = 11
	local machine = RoundStateMachine.new({
		now = function()
			return clock.value
		end,
		roundState = RoundState,
		random = function(n)
			stateSeed = (stateSeed * 48271) % 2147483647
			return stateSeed % n + 1
		end,
	})
	if targetState == RoundState.MainMenu then
		return machine
	end
	machine:enterLobby("kid1")
	machine:enterLobby("kid2")
	machine:enterLobby("bot1", true)
	if targetState == RoundState.Lobby then
		return machine
	end
	if targetState == RoundState.ClassSelect then
		machine:openClass("kid1")
		return machine
	end
	if targetState == RoundState.ReadyGate then
		machine:setReady("kid1", true)
		return machine
	end
	machine:setReady("kid1", true)
	machine:setReady("kid2", true)
	if targetState == RoundState.Countdown then
		return machine
	end
	clock.value = 15
	machine:finishCountdown()
	if targetState == RoundState.RoleReveal then
		return machine
	end
	machine:revealDone()
	if targetState == RoundState.Playing then
		return machine
	end
	machine:endRound("win")
	return machine
end

return {
	{
		name = "T-PAY-001 real snapshots pass for every RoundState",
		run = function()
			for _, state in {
				RoundState.MainMenu,
				RoundState.Lobby,
				RoundState.ReadyGate,
				RoundState.Countdown,
				RoundState.RoleReveal,
				RoundState.Playing,
				RoundState.Ended,
				RoundState.ClassSelect,
			} do
				local machine = machineAt(state)
				assert(machine:state() == state)
				local snapshot = machine:publicSnapshot()
				local ok, path = Payloads.assertPublic(snapshot)
				assert(ok, state .. " rejected at " .. tostring(path))
			end
			accepts(function(s)
				s.roundId = 0
				s.roster = {}
				s.gate = { readyCount = 0, humanCount = 0 }
				s.countdownEndsAt = nil
			end)
			accepts(function(s)
				s.countdownEndsAt = 12.5
			end)
			accepts(function(s)
				s.state = RoundState.ClassSelect
			end)
		end,
	},
	{
		name = "T-PAY-002 invalid state values rejected",
		run = function()
			for _, bad in {
				"Neighbor",
				"bot1 adalah Neighbor",
				"",
				"FakeState123",
				"lobby",
				" Lobby",
				"Lobby ",
				"PlayerState",
				string.rep("x", 100000),
			} do
				rejects(function(s)
					s.state = bad
				end)
			end
			rejects(function(s)
				s.state = 123
			end)
			rejects(function(s)
				s.state = nil
			end)
			rejects(function(s)
				s.state = true
			end)
			rejects(function(s)
				s.state = {}
			end)
		end,
	},
	{
		name = "T-PAY-003 roundId and queueCount numeric rules",
		run = function()
			for _, bad in { -1, 1.5, 0 / 0, math.huge, -math.huge, "1", true, {} } do
				rejects(function(s)
					s.roundId = bad
				end)
				rejects(function(s)
					s.queueCount = bad
				end)
			end
			rejects(function(s)
				s.roundId = nil
			end)
			rejects(function(s)
				s.queueCount = nil
			end)
			rejects(function(s)
				s.roundId = 2147483648
			end)
			rejects(function(s)
				s.queueCount = 65
			end)
			accepts(function(s)
				s.roundId = 0
			end)
			accepts(function(s)
				s.roundId = 2147483647
			end)
			accepts(function(s)
				s.queueCount = 64
			end)
		end,
	},
	{
		name = "T-PAY-004 countdownEndsAt numeric rules",
		run = function()
			for _, bad in { 0 / 0, math.huge, -math.huge, -1, "15", true, {} } do
				rejects(function(s)
					s.countdownEndsAt = bad
				end)
			end
			accepts(function(s)
				s.countdownEndsAt = nil
			end)
			accepts(function(s)
				s.countdownEndsAt = 0
			end)
			accepts(function(s)
				s.countdownEndsAt = 15.25
			end)
		end,
	},
	{
		name = "T-PAY-005 gate numeric and relation rules",
		run = function()
			for _, bad in { -1, 0.5, 0 / 0, math.huge, -math.huge, "1", true, {} } do
				rejects(function(s)
					s.gate.readyCount = bad
				end)
				rejects(function(s)
					s.gate.humanCount = bad
				end)
			end
			rejects(function(s)
				s.gate.readyCount = nil
			end)
			rejects(function(s)
				s.gate.humanCount = nil
			end)
			rejects(function(s)
				s.gate.readyCount = 65
			end)
			rejects(function(s)
				s.gate.humanCount = 65
			end)
			rejects(function(s)
				s.gate.readyCount = 2
				s.gate.humanCount = 1
			end)
			rejects(function(s)
				s.gate = nil
			end)
			rejects(function(s)
				s.gate = "gate"
			end)
			rejects(function(s)
				s.gate.extra = true
			end)
			rejects(function(s)
				s.gate[1] = true
			end)
			accepts(function(s)
				s.gate = { readyCount = 0, humanCount = 0 }
			end)
			accepts(function(s)
				s.gate = { readyCount = 64, humanCount = 64 }
			end)
		end,
	},
	{
		name = "T-PAY-006 roster name rules",
		run = function()
			for _, bad in {
				"",
				"has space",
				"has\ttab",
				"bot1 adalah Neighbor",
				string.rep("x", 100000),
				string.rep("x", 65),
				"Neighbor",
				"NEIGHBOR",
				"neighbor",
				"NeIgHbOr",
				"Kid",
				"KID",
				"kid",
				"Scout",
				"SCOUT",
				"Detective",
				"detective",
				"Bagger",
				"Brave",
				"Leader",
				"leader",
				"kid!",
				"kid/kid",
				"kid:kid",
				"neighbor1",
				"xNeighbor",
				"kid_neighbor",
			} do
				rejects(function(s)
					s.roster = { { name = bad, isBot = false, ready = true } }
				end)
			end
			rejects(function(s)
				s.roster = { { name = 123, isBot = false, ready = true } }
			end)
			rejects(function(s)
				s.roster = { { name = nil, isBot = false, ready = true } }
			end)
			for _, good in { "kid1", "bot1", "12345", "a", "x_y-z.1", string.rep("x", 64) } do
				accepts(function(s)
					s.roster = { { name = good, isBot = false, ready = true } }
				end)
			end
		end,
	},
	{
		name = "T-PAY-007 roster dense array rules",
		run = function()
			rejects(function(s)
				s.roster = { [2] = { name = "kid2", isBot = false, ready = true } }
			end)
			rejects(function(s)
				s.roster = {
					[1] = { name = "kid1", isBot = false, ready = true },
					[3] = { name = "kid3", isBot = false, ready = true },
				}
			end)
			rejects(function(s)
				s.roster = { [0] = { name = "kid0", isBot = false, ready = true } }
			end)
			rejects(function(s)
				s.roster = { [-1] = { name = "kid1", isBot = false, ready = true } }
			end)
			rejects(function(s)
				s.roster = { [1.5] = { name = "kid1", isBot = false, ready = true } }
			end)
			rejects(function(s)
				s.roster = { { name = "kid1", isBot = false } }
			end)
			rejects(function(s)
				s.roster = { { isBot = false, ready = true } }
			end)
			rejects(function(s)
				s.roster = { { name = "kid1", ready = true } }
			end)
			rejects(function(s)
				s.roster = { { name = "kid1", isBot = false, ready = true, extra = true } }
			end)
			rejects(function(s)
				s.roster = { { name = "kid1", isBot = false, ready = true, [1] = true } }
			end)
			rejects(function(s)
				s.roster = { "kid1" }
			end)
			rejects(function(s)
				s.roster = nil
			end)
			rejects(function(s)
				s.roster = "roster"
			end)
			rejects(function(s)
				local roster = {}
				for i = 1, 65 do
					roster[i] = { name = "kid" .. i, isBot = false, ready = true }
				end
				s.roster = roster
			end)
			accepts(function(s)
				local roster = {}
				for i = 1, 64 do
					roster[i] = { name = "kid" .. i, isBot = false, ready = true }
				end
				s.roster = roster
			end)
			accepts(function(s)
				s.roster = {}
			end)
		end,
	},
	{
		name = "T-PAY-008 hostile structure rejected without throw",
		run = function()
			local cyclic = base()
			cyclic.self = cyclic
			local okCyclic, whyCyclic = pcall(Payloads.assertPublic, cyclic)
			assert(okCyclic, "top cycle threw: " .. tostring(whyCyclic))
			assert(Payloads.assertPublic(cyclic) == false)

			local entryCycle = base()
			local entry: any = { name = "kid1", isBot = false, ready = true }
			entry.self = entry
			entryCycle.roster = { entry }
			local okEntry, whyEntry = pcall(Payloads.assertPublic, entryCycle)
			assert(okEntry, "entry cycle threw: " .. tostring(whyEntry))
			assert(Payloads.assertPublic(entryCycle) == false)

			local deep = base()
			local node: any = { leaf = true }
			for _ = 1, 1000 do
				node = { child = node }
			end
			deep.extra = node
			local okDeep, whyDeep = pcall(Payloads.assertPublic, deep)
			assert(okDeep, "deep chain threw: " .. tostring(whyDeep))
			assert(Payloads.assertPublic(deep) == false)

			rejects(function(s)
				s.extra = true
			end)
			rejects(function(s)
				s[1] = true
			end)
			rejects(function(s)
				s.gate.role = "Neighbor"
			end)
			rejects(function(s)
				s.roster = { { name = "kid1", isBot = false, ready = true, seed = 1 } }
			end)
			rejects(function(s)
				s.countdownEndsAt = {}
			end)
			rejects(function(s)
				setmetatable(s, { __index = {} })
			end)
			rejects(function(s)
				setmetatable(s.roster, { __index = {} })
			end)
			rejects(function(s)
				setmetatable(s.roster[1], { __index = {} })
			end)
			rejects(function(s)
				setmetatable(s.gate, { __index = {} })
			end)
			assert(Payloads.assertPublic(nil) == false)
			assert(Payloads.assertPublic("snapshot") == false)
			assert(Payloads.assertPublic(42) == false)
			assert(Payloads.assertPublic(true) == false)
		end,
	},
	{
		name = "T-PAY-009 frozen ROUND_STATES matches StateNames exactly",
		run = function()
			local frozen = Payloads.ROUND_STATES
			assert(type(frozen) == "table", "ROUND_STATES must be exported")
			local canonicalCount = 0
			for key, value in RoundState do
				canonicalCount += 1
				assert(key == value, "canonical key/value drift at " .. tostring(key))
				assert(frozen[value] == true, "frozen set missing canonical state " .. tostring(value))
			end
			local frozenCount = 0
			for state in frozen do
				frozenCount += 1
				assert(
					RoundState[state] ~= nil,
					"frozen state absent from StateNames.RoundState: " .. tostring(state)
				)
			end
			assert(frozenCount == canonicalCount, `state counts differ: frozen {frozenCount} vs canonical {canonicalCount}`)
		end,
	},
	{
		name = "T-PAY-010 assertRolePayload strict shape and roster neighbor substring",
		run = function()
			local ok, path = Payloads.assertRolePayload({ role = "Kid", className = "Scout", objective = "Escape" })
			assert(ok, tostring(path))
			assert(Payloads.assertRolePayload({ role = "Neighbor", className = "Neighbor" }))
			assert(not Payloads.assertRolePayload({ role = 123 }))
			assert(not Payloads.assertRolePayload({ role = "Monster" }))
			assert(not Payloads.assertRolePayload({ role = "Kid", neighborIdentity = "kid2" }))
			assert(not Payloads.assertRolePayload({ role = "Kid", className = 123 }))
			assert(not Payloads.assertRolePayload({ role = "Kid", objective = {} }))
			assert(not Payloads.assertRolePayload({ role = "Kid", className = string.rep("x", 257) }))
			assert(not Payloads.assertRolePayload(nil))
			assert(not Payloads.assertRolePayload("Kid"))
			local cyclic: any = { role = "Kid", className = "Scout" }
			cyclic.self = cyclic
			local okCyclic, whyCyclic = pcall(Payloads.assertRolePayload, cyclic)
			assert(okCyclic, "cyclic role payload threw: " .. tostring(whyCyclic))
			assert(Payloads.assertRolePayload(cyclic) == false)
			local mtPayload: any = setmetatable({ role = "Kid", className = "Scout" }, {
				__index = { role = "Neighbor" },
			})
			local okMt, whyMt = pcall(Payloads.assertRolePayload, mtPayload)
			assert(okMt, "metatable role payload threw: " .. tostring(whyMt))
			for _, badName in { "neighbor1", "xNeighbor", "kid_neighbor" } do
				local snapshot = base()
				snapshot.roster = { { name = badName, isBot = false, ready = true } }
				assert(Payloads.assertPublic(snapshot) == false, "name must reject: " .. badName)
			end
			local goodSnapshot = base()
			goodSnapshot.roster = { { name = "kid1", isBot = false, ready = true } }
			assert(Payloads.assertPublic(goodSnapshot))
		end,
	},
}

--!nonstrict

local StateNames = require("../../src/shared/StateNames")
local Payloads = require("../../src/shared/Payloads")
local RoundStateMachine = require("../../src/server/RoundStateMachine")

local RoundState = StateNames.RoundState

local function newMachine(clock)
	local seed = 12345
	return RoundStateMachine.new({
		now = function()
			return clock.value
		end,
		roundState = RoundState,
		random = function(n)
			seed = (seed * 48271) % 2147483647
			return seed % n + 1
		end,
	})
end

return {
	{
		name = "T-FLOW-001 MainMenu to Lobby via EnterLobby",
		run = function()
			local machine = newMachine({ value = 0 })
			assert(machine:state() == RoundState.MainMenu)
			local ok = machine:enterLobby("kid1")
			assert(ok and machine:state() == RoundState.Lobby)
			assert(machine:participant("kid1").ready == false)
		end,
	},
	{
		name = "T-FLOW-002 open and close class card",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			assert(machine:openClass("kid1") and machine:state() == RoundState.ClassSelect)
			assert(machine:closeClass("kid1") and machine:state() == RoundState.Lobby)
			assert(machine:closeClass("kid1") == false, "double close must be denied")
		end,
	},
	{
		name = "T-FLOW-003 class card denied for outsider",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			assert(machine:openClass("stranger") == false)
			assert(machine:state() == RoundState.Lobby)
		end,
	},
	{
		name = "T-FLOW-004 one human ready enters ReadyGate, not Countdown",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			assert(machine:state() == RoundState.ReadyGate)
			assert(machine:gateStatus().readyCount == 1 and machine:gateStatus().humanCount == 2)
		end,
	},
	{
		name = "T-FLOW-005 unready in ReadyGate returns to Lobby",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid1", false)
			assert(machine:state() == RoundState.Lobby)
		end,
	},
	{
		name = "T-FLOW-006 all humans ready starts Countdown with snapshot",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			assert(machine:state() == RoundState.Countdown)
			local status = machine:countdownStatus()
			assert(status.endsAt == 15)
			assert(#status.snapshot == 2)
			assert(machine:finishCountdown() == false, "early finish must be denied")
		end,
	},
	{
		name = "T-FLOW-006A bots never start a round",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			machine:enterLobby("bot1", true)
			machine:setReady("bot1", true)
			assert(machine:state() == RoundState.Lobby)
			assert(machine:gateStatus().humanCount == 1 and machine:gateStatus().readyCount == 0)
			machine:setReady("kid1", true)
			assert(machine:state() == RoundState.Countdown)
		end,
	},
	{
		name = "T-FLOW-007 countdown cancel keeps roster",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			assert(machine:cancelCountdown() and machine:state() == RoundState.Lobby)
			assert(machine:participant("kid1") and machine:participant("kid2"))
			assert(machine:countdownStatus().endsAt == nil)
		end,
	},
	{
		name = "T-FLOW-007A unready during Countdown returns to Lobby with roster intact",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			assert(machine:state() == RoundState.Countdown)
			machine:setReady("kid2", false)
			assert(machine:state() == RoundState.Lobby)
			assert(machine:participant("kid1") and machine:participant("kid2"))
		end,
	},
	{
		name = "T-FLOW-008 countdown finish goes RoleReveal and assigns private roles",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			clock.value = 15
			assert(machine:finishCountdown())
			assert(machine:state() == RoundState.RoleReveal)
			local neighborCount = 0
			for _, id in { "kid1", "kid2" } do
				local payload = machine:rolePayloadFor(id)
				assert(payload and payload.role)
				if payload.role == "Neighbor" then
					neighborCount += 1
				end
			end
			assert(neighborCount == 1)
		end,
	},
	{
		name = "T-FLOW-008A RolePayload is private, public snapshot carries no role",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			clock.value = 15
			machine:finishCountdown()
			assert(machine:rolePayloadFor("stranger") == nil)
			local snapshot = machine:publicSnapshot()
			local ok, path = Payloads.assertPublic(snapshot)
			assert(ok, path)
			local function hasSecret(value)
				if type(value) == "string" then
					return value == "Neighbor" or value == "Kid" or value == "Scout"
				end
				if type(value) == "table" then
					for key, child in value do
						if hasSecret(key) or hasSecret(child) then
							return true
						end
					end
				end
				return false
			end
			assert(not hasSecret(snapshot), "public snapshot leaked a role")
		end,
	},
	{
		name = "T-FLOW-009 reveal done starts Playing",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:setReady("kid1", true)
			clock.value = 15
			machine:finishCountdown()
			assert(machine:revealDone() and machine:state() == RoundState.Playing)
			assert(machine:revealDone() == false)
		end,
	},
	{
		name = "T-FLOW-010 Playing to Ended builds end screen",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:setReady("kid1", true)
			clock.value = 15
			machine:finishCountdown()
			machine:revealDone()
			assert(machine:endRound("win") and machine:state() == RoundState.Ended)
			assert(machine:rematchStatus().denominator == 1)
		end,
	},
	{
		name = "T-FLOW-010A rematch denominator ignores players not on end screen",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			clock.value = 15
			machine:finishCountdown()
			machine:revealDone()
			machine:enterLobby("late", false)
			assert(#machine:queueSpectators() == 1, "join during Playing must queue")
			machine:endRound("win")
			local status = machine:rematchStatus()
			assert(status.denominator == 2, `expected 2 got {status.denominator}`)
			assert(machine:rematch("late") == false, "queue spectator cannot vote")
			machine:rematch("kid1")
			assert(machine:state() == RoundState.Ended, "one of two votes is not majority")
			machine:rematch("kid2")
			assert(machine:state() == RoundState.Lobby)
		end,
	},
	{
		name = "T-FLOW-011 rematch resets ready and returns to Lobby",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:setReady("kid1", true)
			clock.value = 15
			machine:finishCountdown()
			machine:revealDone()
			machine:endRound("win")
			machine:rematch("kid1")
			assert(machine:state() == RoundState.Lobby)
			assert(machine:participant("kid1").ready == false)
		end,
	},
	{
		name = "T-FLOW-012 Ended to MainMenu clears roster",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:setReady("kid1", true)
			clock.value = 15
			machine:finishCountdown()
			machine:revealDone()
			machine:endRound("win")
			assert(machine:backToMenu() and machine:state() == RoundState.MainMenu)
			assert(machine:participant("kid1") == nil)
		end,
	},
	{
		name = "T-FLOW-013 leave lobby last player returns to MainMenu",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			assert(machine:leaveLobby("kid1") and machine:state() == RoundState.MainMenu)
			assert(machine:leaveLobby("kid1") == false)
		end,
	},
	{
		name = "T-FLOW-014 disconnect during Playing with no human left leaves Ended",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("bot1", true)
			machine:setReady("bot1", true)
			machine:setReady("kid1", true)
			clock.value = 15
			assert(machine:finishCountdown())
			machine:revealDone()
			assert(machine:state() == RoundState.Playing)
			machine:removePlayer("kid1")
			-- No human can act on the end screen, so Ended is unreachable and the room settles.
			assert(machine:state() == RoundState.Lobby)
		end,
	},
	{
		name = "denies invalid transition with reason, not error",
		run = function()
			local machine = newMachine({ value = 0 })
			local ok, reason = machine:revealDone()
			assert(ok == false and type(reason) == "string")
			ok, reason = machine:endRound("win")
			assert(ok == false and type(reason) == "string")
		end,
	},
	{
		name = "join during Countdown becomes QueueSpectator and is admitted after cancel",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			machine:setReady("kid1", true)
			assert(machine:state() == RoundState.Countdown)
			local ok, reason = machine:enterLobby("late")
			assert(ok and reason == "QueueSpectator")
			machine:cancelCountdown()
			assert(machine:participant("late") ~= nil, "queued player joins lobby after cancel")
			assert(#machine:queueSpectators() == 0)
		end,
	},
	{
		name = "join during Playing becomes QueueSpectator and is admitted after end",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:setReady("kid1", true)
			clock.value = 15
			machine:finishCountdown()
			machine:revealDone()
			local ok, reason = machine:enterLobby("late")
			assert(ok and reason == "QueueSpectator")
			local botOk, botReason = machine:enterLobby("bot-late", true)
			assert(botOk and botReason == "QueueSpectator")
			machine:endRound("win")
			local bot = machine:participant("bot-late")
			assert(bot ~= nil and bot.isBot == true, "queued bot keeps bot identity after admit")
			assert(machine:participant("late") ~= nil)
			assert(#machine:queueSpectators() == 0)
		end,
	},
	{
		name = "T-FLOW-016 ended cannot softlock when end screen empties",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			clock.value = 15
			machine:finishCountdown()
			machine:revealDone()
			assert(machine:endRound("win") and machine:state() == RoundState.Ended)
			machine:removePlayer("kid1")
			machine:removePlayer("kid2")
			assert(machine:state() ~= RoundState.Ended, "Ended terkunci: " .. machine:state())
			local ok, reason = machine:enterLobby("kid3")
			assert(ok, "kid3 cannot enter after end screen emptied: " .. tostring(reason))
		end,
	},
	{
		name = "T-FLOW-017 no humans in ReadyGate returns to Lobby",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("bot1", true)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			assert(machine:state() == RoundState.ReadyGate)
			machine:removePlayer("kid2")
			machine:removePlayer("kid1")
			assert(machine:state() ~= RoundState.ReadyGate, "ReadyGate terkunci: " .. machine:state())
			local ok, reason = machine:enterLobby("kid3")
			assert(ok, "kid3 rejected: " .. tostring(reason))
		end,
	},
	{
		name = "T-FLOW-018 role is not predictable from join order",
		run = function()
			local found = {}
			for seed = 1, 40 do
				local state = seed * 31 + 7
				local clock = { value = 0 }
				local machine = RoundStateMachine.new({
					now = function()
						return clock.value
					end,
					roundState = RoundState,
					random = function(n)
						state = (state * 48271) % 2147483647
						return state % n + 1
					end,
				})
				machine:enterLobby("alice")
				machine:enterLobby("bob")
				machine:setReady("alice", true)
				machine:setReady("bob", true)
				clock.value = 15
				assert(machine:finishCountdown())
				local a = machine:rolePayloadFor("alice")
				local b = machine:rolePayloadFor("bob")
				assert(a and b and ((a.role == "Neighbor") ~= (b.role == "Neighbor")))
				local who = if a.role == "Neighbor" then "alice" else "bob"
				found[who] = (found[who] or 0) + 1
			end
			assert(found.alice and found.bob, "one player never becomes Neighbor: oracle")
		end,
	},
	{
		name = "T-FLOW-019 reveal with no humans never enters Playing",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:setReady("kid1", true)
			clock.value = 15
			assert(machine:finishCountdown())
			assert(machine:state() == RoundState.RoleReveal)
			machine:removePlayer("kid1")
			assert(machine:state() ~= RoundState.Playing)
			assert(machine:revealDone() == false)
			assert(machine:state() ~= RoundState.Playing)
		end,
	},
	{
		name = "T-FLOW-021 only opener can close class card",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			assert(machine:openClass("kid1") and machine:state() == RoundState.ClassSelect)
			local ok, reason = machine:closeClass("kid2")
			assert(ok == false and type(reason) == "string", "non-opener close must be denied")
			assert(machine:state() == RoundState.ClassSelect)
			assert(machine:closeClass() == false, "close without id must be denied")
			assert(machine:closeClass("kid1") and machine:state() == RoundState.Lobby)
		end,
	},
	{
		name = "T-FLOW-020 class select released when opener leaves",
		run = function()
			local machine = newMachine({ value = 0 })
			machine:enterLobby("bot1", true)
			machine:enterLobby("kid1")
			assert(machine:openClass("kid1") and machine:state() == RoundState.ClassSelect)
			machine:removePlayer("kid1")
			assert(machine:state() ~= RoundState.ClassSelect, "ClassSelect terkunci: " .. machine:state())
			local ok, reason = machine:enterLobby("kid3")
			assert(ok, "kid3 rejected: " .. tostring(reason))
		end,
	},
	{
		name = "T-FLOW-022 injected random picks Neighbor, not clock and roundId",
		run = function()
			local function neighborForced(pick: number, finishAt: number): string
				local clock = { value = 0 }
				local machine = RoundStateMachine.new({
					now = function()
						return clock.value
					end,
					roundState = RoundState,
					random = function(n)
						assert(n == 2)
						return pick
					end,
				})
				machine:enterLobby("kid1")
				machine:enterLobby("kid2")
				machine:setReady("kid1", true)
				machine:setReady("kid2", true)
				clock.value = finishAt
				assert(machine:finishCountdown())
				local count = 0
				local who = ""
				for _, id in { "kid1", "kid2" } do
					if machine:rolePayloadFor(id).role == "Neighbor" then
						count += 1
						who = id
					end
				end
				assert(count == 1)
				return who
			end
			-- Same clock and roundId: only the injected pick differs.
			assert(neighborForced(1, 15) == "kid1")
			assert(neighborForced(2, 15) == "kid2")
			assert(neighborForced(1, 9999) == "kid1", "finish clock must not move the pick")

			-- No injection: must fail closed to Lobby with no role at any clock.
			for _, finishAt in { 15, 123456 } do
				local clock = { value = 0 }
				local machine = RoundStateMachine.new({
					now = function()
						return clock.value
					end,
					roundState = RoundState,
				})
				machine:enterLobby("kid1")
				machine:enterLobby("kid2")
				machine:setReady("kid1", true)
				machine:setReady("kid2", true)
				assert(machine:state() == RoundState.Countdown)
				clock.value = finishAt
				local ok, reason = machine:finishCountdown()
				assert(ok == false and type(reason) == "string" and #reason > 0)
				assert(machine:state() == RoundState.Lobby, "no injection must cancel to Lobby")
				assert(machine:rolePayloadFor("kid1") == nil)
				assert(machine:rolePayloadFor("kid2") == nil)
			end

			-- Same injected machine: pick must move across consecutive rounds.
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			local picks = {}
			for round = 1, 10 do
				machine:setReady("kid1", true)
				machine:setReady("kid2", true)
				assert(machine:state() == RoundState.Countdown)
				clock.value += 15
				assert(machine:finishCountdown())
				local count = 0
				for _, id in { "kid1", "kid2" } do
					if machine:rolePayloadFor(id).role == "Neighbor" then
						count += 1
						picks[id] = (picks[id] or 0) + 1
					end
				end
				assert(count == 1)
				assert(machine:revealDone())
				assert(machine:endRound("win"))
				if round < 10 then
					-- Majority rematch returns to Lobby and resets ready for next round.
					assert(machine:rematch("kid1") and machine:rematch("kid2"))
					assert(machine:state() == RoundState.Lobby)
				end
			end
			assert(picks.kid1 and picks.kid2, "injected pick never moved across 10 rounds on same machine")
		end,
	},
	{
		name = "T-FLOW-023 public allowlist rejects note, foreign fields, nested role, secret name",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			local snapshot = machine:publicSnapshot()
			assert(Payloads.assertPublic(snapshot))

			local note = table.clone(snapshot)
			note.note = "bot1 adalah Neighbor"
			assert(not Payloads.assertPublic(note))

			local foreign = table.clone(snapshot)
			foreign.extra = true
			assert(not Payloads.assertPublic(foreign))

			local nestedRole = table.clone(snapshot)
			nestedRole.roster = { { name = "kid1", isBot = false, ready = true, role = "Neighbor" } }
			assert(not Payloads.assertPublic(nestedRole))

			local secretName = table.clone(snapshot)
			secretName.roster = { { name = "Neighbor", isBot = false, ready = true } }
			assert(not Payloads.assertPublic(secretName))

			local wrongType = table.clone(snapshot)
			wrongType.queue = { { id = "kid1", isBot = false } }
			assert(not Payloads.assertPublic(wrongType), "raw queue field must fail allowlist")
		end,
	},
	{
		name = "T-FLOW-024 public snapshot carries queueCount only and clean roster shape",
		run = function()
			local clock = { value = 0 }
			local machine = newMachine(clock)
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			assert(machine:state() == RoundState.Countdown)
			machine:enterLobby("late")
			local snapshot = machine:publicSnapshot()
			assert(snapshot.queue == nil, "queue ids must not be public")
			assert(snapshot.queueCount == 1)
			assert(type(snapshot.roster) == "table" and #snapshot.roster == 2)
			for _, entry in snapshot.roster do
				assert(type(entry.name) == "string" and type(entry.isBot) == "boolean" and type(entry.ready) == "boolean")
				local fields = 0
				for key in entry do
					fields += 1
					assert(key == "name" or key == "isBot" or key == "ready", "foreign roster field: " .. tostring(key))
				end
				assert(fields == 3)
			end
			assert(Payloads.assertPublic(snapshot))
		end,
	},
	{
		name = "T-FLOW-025 injected seed distribution covers every human, never bot",
		run = function()
			local function neighborIdFor(seedValue, humanIds)
				local seed = seedValue
				local clock = { value = 0 }
				local machine = RoundStateMachine.new({
					now = function()
						return clock.value
					end,
					roundState = RoundState,
					random = function(n)
						seed = (seed * 48271) % 2147483647
						return seed % n + 1
					end,
				})
				for _, id in humanIds do
					machine:enterLobby(id)
				end
				machine:enterLobby("bot1", true)
				for _, id in humanIds do
					machine:setReady(id, true)
				end
				clock.value = 15
				assert(machine:finishCountdown())
				local found = nil
				for _, id in humanIds do
					local payload = machine:rolePayloadFor(id)
					assert(payload and payload.role)
					if payload.role == "Neighbor" then
						assert(found == nil, "exactly one Neighbor")
						found = id
					end
				end
				local botPayload = machine:rolePayloadFor("bot1")
				assert(botPayload and botPayload.role == "Kid", "bot must never be Neighbor")
				assert(found ~= nil, "exactly one human Neighbor")
				return found
			end

			local seen2 = {}
			for seedValue = 1, 80 do
				seen2[neighborIdFor(seedValue, { "kid1", "kid2" })] = true
			end
			assert(seen2.kid1 and seen2.kid2, "2-human seeds never covered both humans")

			local seen5 = {}
			for seedValue = 1, 120 do
				seen5[neighborIdFor(seedValue, { "kid1", "kid2", "kid3", "kid4", "kid5" })] = true
			end
			for _, id in { "kid1", "kid2", "kid3", "kid4", "kid5" } do
				assert(seen5[id], "5-human seeds never picked " .. id)
			end
		end,
	},
	{
		name = "T-FLOW-026 internal failure reason absent from machine payloads",
		run = function()
			local clock = { value = 0 }
			local machine = RoundStateMachine.new({
				now = function()
					return clock.value
				end,
				roundState = RoundState,
			})
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			clock.value = 15
			local ok, reason = machine:finishCountdown()
			assert(ok == false and type(reason) == "string" and #reason > 0)
			assert(machine:state() == RoundState.Lobby)
			local stateAfter = machine:publicSnapshot().state
			local _, badReason = machine:revealDone()
			assert(type(badReason) == "string" and #badReason > 0)
			for _, subject in { machine:publicSnapshot(), machine:rolePayloadFor("kid1"), machine:rolePayloadFor("kid2") } do
				local function leaks(value)
					if type(value) == "string" then
						return value == reason or value == badReason
					end
					if type(value) == "table" then
						for key, child in value do
							if leaks(key) or leaks(child) then
								return true
							end
						end
					end
					return false
				end
				assert(not leaks(subject), "internal reason reached a machine payload")
			end
			assert(machine:publicSnapshot().state == stateAfter)
		end,
	},
	{
		name = "T-FLOW-027 removed player role cleared after removePlayer and QueueSpectator rejoin",
		run = function()
			local clock = { value = 0 }
			local machine = RoundStateMachine.new({
				now = function()
					return clock.value
				end,
				roundState = RoundState,
				random = function(n)
					assert(n == 2)
					return 1
				end,
			})
			machine:enterLobby("kid1")
			machine:enterLobby("kid2")
			machine:setReady("kid1", true)
			machine:setReady("kid2", true)
			clock.value = 15
			assert(machine:finishCountdown())
			assert(machine:revealDone())
			assert(machine:state() == RoundState.Playing)
			assert(machine:rolePayloadFor("kid1").role == "Neighbor")
			assert(machine:rolePayloadFor("kid2").role == "Kid")
			machine:removePlayer("kid1")
			assert(machine:rolePayloadFor("kid1") == nil, "removed player must hold no role")
			local ok, reason = machine:enterLobby("kid1")
			assert(ok and reason == "QueueSpectator")
			assert(machine:rolePayloadFor("kid1") == nil, "queue spectator must hold no stale role")
			assert(machine:rolePayloadFor("kid2").role == "Kid", "legit kid keeps role")
		end,
	},
}

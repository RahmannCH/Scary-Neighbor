--!nonstrict

local StateNames = require("../../src/shared/StateNames")
local Payloads = require("../../src/shared/Payloads")
local RoundStateMachine = require("../../src/server/RoundStateMachine")

local RoundState = StateNames.RoundState

local function newMachine(clock)
	return RoundStateMachine.new({
		now = function()
			return clock.value
		end,
		roundState = RoundState,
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
			assert(machine:closeClass() and machine:state() == RoundState.Lobby)
			assert(machine:closeClass() == false, "double close must be denied")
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
}

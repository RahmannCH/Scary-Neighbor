--!nonstrict
-- TEMP adversarial probe. Delete after run.
local StateNames = require("../../src/shared/StateNames")
local Payloads = require("../../src/shared/Payloads")
local RSM = require("../../src/server/RoundStateMachine")
local RS = StateNames.RoundState

local function show(label, payload)
	local ok, path = Payloads.assertPublic(payload)
	print(string.format("ALLOW %-58s ok=%s path=%s", label, tostring(ok), tostring(path)))
end

local function base()
	return {
		state = "Lobby",
		roundId = 1,
		roster = { { name = "a", isBot = false, ready = true } },
		queueCount = 0,
		gate = { readyCount = 1, humanCount = 1 },
		countdownEndsAt = nil,
	}
end

print("== ALLOWLIST VALUE BYPASS ==")
show("valid base", base())
local p
p = base(); p.state = "Neighbor"; show("state='Neighbor'", p)
p = base(); p.state = "bot1 adalah Neighbor"; show("state=sentence secret", p)
p = base(); p.state = ""; show("state=''", p)
p = base(); p.state = "FakeState123"; show("state=fake enum", p)
p = base(); p.roundId = -1; show("roundId=-1", p)
p = base(); p.roundId = 1.5; show("roundId=1.5", p)
p = base(); p.roundId = 0/0; show("roundId=NaN", p)
p = base(); p.roundId = 1/0; show("roundId=inf", p)
p = base(); p.queueCount = -1; show("queueCount=-1", p)
p = base(); p.queueCount = 0.5; show("queueCount=0.5", p)
p = base(); p.queueCount = 0/0; show("queueCount=NaN", p)
p = base(); p.queueCount = 1/0; show("queueCount=inf", p)
p = base(); p.countdownEndsAt = 0/0; show("countdownEndsAt=NaN", p)
p = base(); p.countdownEndsAt = 1/0; show("countdownEndsAt=inf", p)
p = base(); p.countdownEndsAt = -999; show("countdownEndsAt=-999", p)
p = base(); p.gate = { readyCount = -1, humanCount = -5 }; show("gate negative", p)
p = base(); p.gate = { readyCount = 0/0, humanCount = 1/0 }; show("gate NaN/inf", p)
p = base(); p.gate = { readyCount = 99, humanCount = 1 }; show("gate ready>human", p)
p = base(); p.gate = { readyCount = 0.5, humanCount = 1.5 }; show("gate fractional", p)
p = base(); p.roster = { { name = "Neighbor ", isBot = false, ready = true } }; show("name='Neighbor ' trailing space", p)
p = base(); p.roster = { { name = "neighbor", isBot = false, ready = true } }; show("name='neighbor' lowercase", p)
p = base(); p.roster = { { name = " Neighbor", isBot = false, ready = true } }; show("name=' Neighbor' leading space", p)
p = base(); p.roster = { { name = "x adalah Neighbor", isBot = false, ready = true } }; show("name=sentence secret", p)
p = base(); p.roster = { { name = "NEIGHBOR", isBot = false, ready = true } }; show("name='NEIGHBOR' upper", p)
p = base(); p.roster = { { name = "Kid\t", isBot = false, ready = true } }; show("name='Kid tab'", p)
p = base(); p.roster = { { name = "", isBot = false, ready = true } }; show("name=''", p)
p = base(); p.roster = { [2] = { name = "a", isBot = false, ready = true } }; show("roster sparse index2 only", p)
p = base(); p.roster = {}; show("roster empty", p)
p = base(); p.roster = { { name = string.rep("A", 100000), isBot = false, ready = true } }; show("name 100k chars", p)
p = base(); p.state = string.rep("S", 100000); show("state 100k chars", p)
p = base(); p[1] = "Neighbor"; show("top numeric key 1='Neighbor'", p)
p = base(); p.roster[1][1] = "Neighbor"; show("roster numeric key 1='Neighbor'", p)
p = base(); p.gate.open = true; show("gate extra open=true (shape)", p)

print("== FALLBACK RANDOM (no injection) ==")
local function neighborIndex(n, rounds)
	local clock = { value = 0 }
	local m = RSM.new({ now = function() return clock.value end, roundState = RS })
	local ids = {}
	for i = 1, n do
		ids[i] = "kid" .. i
		m:enterLobby(ids[i])
	end
	local results = {}
	for r = 1, rounds do
		for _, id in ids do m:setReady(id, true) end
		clock.value += 15
		local ok, why = m:finishCountdown()
		if not ok then results[r] = "finishFail:" .. tostring(why); break end
		local idx = 0
		for i, id in ids do
			if m:rolePayloadFor(id).role == "Neighbor" then idx = i end
		end
		results[r] = idx
		m:revealDone()
		m:endRound("probe")
		m:rematch(ids[1])
		if n > 1 then m:rematch(ids[2]) end
		-- for n>2 majority needs >half; force extra votes
		for i = 3, n do m:rematch(ids[i]) end
		if m:state() ~= RS.Lobby then results[r] = tostring(results[r]) .. "(state=" .. m:state() .. ")"; break end
	end
	return table.concat(results, ",")
end
for _, n in { 2, 3, 4, 5, 6 } do
	print(string.format("fallback n=%d neighborIdx per round (same machine): %s", n, neighborIndex(n, 3)))
	print(string.format("fallback n=%d fresh machines idx: %s / %s", n, neighborIndex(n, 1), neighborIndex(n, 1)))
end
-- expected first-call: 16807 % n + 1
for _, n in { 2, 3, 4, 5, 6 } do
	print(string.format("expected 16807%%%d+1 = %d", n, 16807 % n + 1))
end

print("== FALLBACK n=1 ==")
print("neighborIdx n=1:", neighborIndex(1, 2))

print("== CYCLE ==")
local cyc = base()
cyc.self = cyc
local okc, errc = pcall(function() return Payloads.assertPublic(cyc) end)
print("cycle pcall ok=", okc, " err/result=", tostring(errc))
print("== DONE ==")

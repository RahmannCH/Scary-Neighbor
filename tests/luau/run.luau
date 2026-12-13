--!nonstrict

local SUITE = {
	"flow_test",
	"event_bus_test",
	"hud_matrix_test",
	"payload_test",
	"entry_test",
	"entry_test",
}

local passed, failed = 0, 0

local function report(ok: boolean, name: string, detail: string?)
	if ok then
		passed += 1
		print(`PASS {name}`)
	else
		failed += 1
		print(`FAIL {name}{detail and ": " .. detail or ""}`)
	end
end

for _, suite in SUITE do
	local chunk = require(`./{suite}`)
	for _, case in chunk do
		local ok, err = pcall(case.run)
		report(ok, `{suite}/{case.name}`, ok and nil or tostring(err))
	end
end

print(`\n{passed} passed, {failed} failed`)
if failed > 0 then
	error(`{failed} test(s) failed`, 0)
end

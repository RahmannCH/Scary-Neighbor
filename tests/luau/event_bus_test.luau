--!nonstrict

local EventBus = require("../../src/shared/EventBus")

return {
	{
		name = "dedupe key drops duplicate on same channel",
		run = function()
			local bus = EventBus.new()
			assert(bus:publish("notify", { key = "evt-1" }))
			assert(not bus:publish("notify", { key = "evt-1" }))
			assert(#bus:drain("notify") == 1)
		end,
	},
	{
		name = "same key allowed on feed and notify separately",
		run = function()
			local bus = EventBus.new()
			assert(bus:publish("notify", { key = "evt-1" }))
			assert(bus:publish("feed", { key = "evt-1" }))
			assert(#bus:drain("notify") == 1)
			assert(#bus:drain("feed") == 1)
		end,
	},
	{
		name = "queue orders by priority and keeps insertion order on ties",
		run = function()
			local bus = EventBus.new()
			bus:publish("feed", { key = "low", priority = 1 })
			bus:publish("feed", { key = "high", priority = 5 })
			bus:publish("feed", { key = "low2", priority = 1 })
			local drained = bus:drain("feed")
			assert(drained[1].key == "high")
			assert(drained[2].key == "low")
			assert(drained[3].key == "low2")
		end,
	},
	{
		name = "subscriber receives event, unsubscribe stops it",
		run = function()
			local bus = EventBus.new()
			local seen = {}
			local unsubscribe = bus:subscribe("notify", function(event)
				table.insert(seen, event.key)
			end)
			bus:publish("notify", { key = "a" })
			unsubscribe()
			bus:publish("notify", { key = "b" })
			assert(#seen == 1 and seen[1] == "a")
		end,
	},
	{
		name = "unknown channel rejected",
		run = function()
			local bus = EventBus.new()
			assert(not pcall(function()
				bus:publish("chat", { key = "a" })
			end))
		end,
	},
}

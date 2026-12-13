--!strict

-- One bus for feed and notify. Feed carries world events, notify carries personal events.
-- Dedupe by event.key so the same event never lands twice on the same channel.
local EventBus = {}
EventBus.__index = EventBus

export type Event = {
	key: string,
	text: string?,
	priority: number?,
	data: any?,
}

export type Bus = typeof(setmetatable(
	{} :: {
		_queues: { [string]: { Event } },
		_seen: { [string]: { [string]: boolean } },
		_seenOrder: { [string]: { string } },
		_subscribers: { [string]: { (Event) -> () } },
		_maxSeen: number,
	},
	EventBus
))

local DEFAULT_PRIORITY = 0
local MAX_SEEN_KEYS = 256

function EventBus.new(): Bus
	return setmetatable({
		_queues = { feed = {}, notify = {} },
		_seen = { feed = {}, notify = {} },
		_seenOrder = { feed = {}, notify = {} },
		_subscribers = { feed = {}, notify = {} },
		_maxSeen = MAX_SEEN_KEYS,
	}, EventBus)
end

local function channelOf(bus: Bus, channel: string): (any, any)
	local queue = bus._queues[channel]
	local seen = bus._seen[channel]
	assert(queue and seen, `unknown channel {channel}, expected feed or notify`)
	return queue, seen
end

function EventBus.subscribe(bus: Bus, channel: string, listener: (Event) -> ()): () -> ()
	channelOf(bus, channel)
	local subscribers = bus._subscribers[channel]
	table.insert(subscribers, listener)
	return function()
		-- Find by reference: earlier unsubscribes shift indexes.
		for index, other in subscribers do
			if other == listener then
				table.remove(subscribers, index)
				return
			end
		end
	end
end

local function insertByPriority(queue: { Event }, event: Event)
	local priority = event.priority or DEFAULT_PRIORITY
	local position = #queue + 1
	while position > 1 do
		local previous = queue[position - 1]
		if (previous.priority or DEFAULT_PRIORITY) >= priority then
			break
		end
		position -= 1
	end
	table.insert(queue, position, event)
end

-- Returns false when the key was already published on this channel.
function EventBus.publish(bus: Bus, channel: string, event: Event): boolean
	assert(type(event) == "table" and type(event.key) == "string", "event.key must be a string")
	local queue: { Event }, seen: { [string]: boolean } = channelOf(bus, channel)
	if seen[event.key] then
		return false
	end
	local seenOrder = bus._seenOrder[channel]
	if #seenOrder >= bus._maxSeen then
		local oldest = table.remove(seenOrder, 1)
		if oldest then
			seen[oldest] = nil
		end
	end
	seen[event.key] = true
	table.insert(seenOrder, event.key)
	insertByPriority(queue, event)
	for _, listener in bus._subscribers[channel] do
		listener(event)
	end
	return true
end

-- Draining frees the keys: a drained event may be published again.
function EventBus.drain(bus: Bus, channel: string): { Event }
	local queue: { Event } = channelOf(bus, channel)
	local drained = table.clone(queue)
	table.clear(bus._queues[channel])
	local seen = bus._seen[channel]
	for key in seen do
		seen[key] = nil
	end
	table.clear(bus._seenOrder[channel])
	return drained
end

local bus = EventBus.new()
local received = {}
bus:subscribe("notify", function(event)
	table.insert(received, event.key)
end)
assert(bus:publish("notify", { key = "a", priority = 1 }))
assert(not bus:publish("notify", { key = "a" }))
assert(bus:publish("notify", { key = "b", priority = 5 }))
assert(bus:publish("feed", { key = "a" }))
local drained = bus:drain("notify")
assert(#drained == 2 and drained[1].key == "b" and drained[2].key == "a")
assert(#bus:drain("feed") == 1)
assert(#received == 2)
-- Drained keys are free again.
assert(bus:publish("notify", { key = "a" }))
assert(not bus:publish("notify", { key = "a" }))

return table.freeze({ new = EventBus.new })

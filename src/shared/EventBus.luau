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
	local index = #subscribers
	return function()
		if subscribers[index] == listener then
			table.remove(subscribers, index)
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
	local keyCount = 0
	for _ in seen do
		keyCount += 1
	end
	if keyCount >= bus._maxSeen then
		local oldest = next(seen)
		if oldest then
			seen[oldest] = nil
		end
	end
	seen[event.key] = true
	insertByPriority(queue, event)
	for _, listener in bus._subscribers[channel] do
		listener(event)
	end
	return true
end

function EventBus.drain(bus: Bus, channel: string): { Event }
	local queue: { Event } = channelOf(bus, channel)
	local drained = table.clone(queue)
	table.clear(bus._queues[channel])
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

return table.freeze({ new = EventBus.new })

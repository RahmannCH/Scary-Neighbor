--!strict

-- Pure round state machine. No Roblox API, no os.clock: time, clock, and the state enum are injected.
local RoundStateMachine = {}
RoundStateMachine.__index = RoundStateMachine

local DEFAULT_COUNTDOWN_SECONDS = 15

export type Participant = {
	id: string,
	isBot: boolean,
	ready: boolean,
}

export type Options = {
	now: (() -> number)?,
	countdownSeconds: number?,
	roundState: { [string]: string }?,
	assignRoles: ((participants: { Participant }, roundId: number) -> { [string]: any })?,
}

-- Stub assignment: one human Neighbor, everyone else Kid. Deterministic, no oracle, seed never leaves the server.
local function defaultAssignRoles(participants: { Participant }): { [string]: any }
	local roles: { [string]: any } = {}
	local neighborChosen = false
	for _, participant in participants do
		if not neighborChosen and not participant.isBot then
			neighborChosen = true
			roles[participant.id] = {
				role = "Neighbor",
				className = "Neighbor",
				objective = "Pura-pura jadi Kid, kunci basement, jangan sampai ketahuan.",
			}
		else
			roles[participant.id] = {
				role = "Kid",
				className = "Scout",
				objective = "Cari kunci berwarna, buka basement, escape sebelum waktu habis.",
			}
		end
	end
	return roles
end

function RoundStateMachine.new(options: Options?)
	local opts: Options = options or {}
	-- Injected in Roblox, relative require in Luau CLI tests.
	local RoundState: { [string]: string } = opts.roundState or require("../shared/StateNames").RoundState
	local machine: any = setmetatable({
		_states = RoundState,
		_state = RoundState.MainMenu,
		_now = opts.now or function(): number
			return 0
		end,
		_countdownSeconds = opts.countdownSeconds or DEFAULT_COUNTDOWN_SECONDS,
		_assignRoles = opts.assignRoles or defaultAssignRoles,
		_roster = {} :: { [string]: Participant },
		_order = {} :: { string },
		_queue = {} :: { string },
		_gate = { readyCount = 0, humanCount = 0 } :: { readyCount: number, humanCount: number },
		_snapshot = nil :: { string }?,
		_countdownEndsAt = nil :: number?,
		_roundId = 0,
		_roles = {} :: { [string]: any },
		_endScreen = {} :: { [string]: boolean },
		_rematchVotes = {} :: { [string]: boolean },
	}, RoundStateMachine) :: any
	return machine
end

function RoundStateMachine.state(self: any): string
	return self._state
end

function RoundStateMachine.participant(self: any, id: string): Participant?
	return self._roster[id]
end

function RoundStateMachine.queueSpectators(self: any): { string }
	return table.clone(self._queue)
end

function RoundStateMachine.gateStatus(self: any): { readyCount: number, humanCount: number, open: boolean }
	return {
		readyCount = self._gate.readyCount,
		humanCount = self._gate.humanCount,
		open = self._gate.humanCount > 0 and self._gate.readyCount == self._gate.humanCount,
	}
end

function RoundStateMachine.countdownStatus(self: any): { endsAt: number?, snapshot: { string }? }
	return {
		endsAt = self._countdownEndsAt,
		snapshot = self._snapshot and table.clone(self._snapshot) or nil,
	}
end

local function participantsInOrder(self: any): { Participant }
	local list = {}
	for _, id in self._order do
		local participant = self._roster[id]
		if participant then
			table.insert(list, participant)
		end
	end
	return list
end

local function refreshGate(self: any)
	local humanCount = 0
	local readyCount = 0
	for _, participant in participantsInOrder(self) do
		if not participant.isBot then
			humanCount += 1
			if participant.ready then
				readyCount += 1
			end
		end
	end
	self._gate = { readyCount = readyCount, humanCount = humanCount }
end

local function removeFromOrder(self: any, id: string)
	local kept = {}
	for _, otherId in self._order do
		if otherId ~= id then
			table.insert(kept, otherId)
		end
	end
	self._order = kept
end

local function enqueue(self: any, id: string): boolean
	for _, queued in self._queue do
		if queued == id then
			return false
		end
	end
	table.insert(self._queue, id)
	return true
end

-- Round ended or countdown cancelled: waiting players return to the lobby.
local function admitQueued(self: any)
	for _, id in self._queue do
		if not self._roster[id] then
			self._roster[id] = { id = id, isBot = false, ready = false }
			table.insert(self._order, id)
		end
	end
	table.clear(self._queue)
end

local function snapshotValid(self: any): boolean
	local snapshot = self._snapshot
	if not snapshot then
		return false
	end
	if #snapshot ~= #self._order then
		return false
	end
	for _, id in snapshot do
		local participant = self._roster[id]
		if not participant or (not participant.isBot and not participant.ready) then
			return false
		end
	end
	return true
end

local function startCountdown(self: any)
	refreshGate(self)
	self._snapshot = {}
	for _, participant in participantsInOrder(self) do
		table.insert(self._snapshot, participant.id)
	end
	self._roundId += 1
	self._countdownEndsAt = self._now() + self._countdownSeconds
	self._state = self._states.Countdown
end

-- Ready resets after cancel so the gate cannot reopen into a countdown loop. Owner decision still open.
local function cancelCountdown(self: any)
	self._state = self._states.Lobby
	self._snapshot = nil
	self._countdownEndsAt = nil
	admitQueued(self)
	for _, participant in participantsInOrder(self) do
		participant.ready = false
	end
	refreshGate(self)
end

-- R1. Joins during Countdown, RoleReveal, or Playing become QueueSpectator (L4).
function RoundStateMachine.enterLobby(self: any, id: string, isBot: boolean?): (boolean, string)
	local state = self._state
	if state == self._states.Countdown or state == self._states.RoleReveal or state == self._states.Playing then
		if self._roster[id] then
			return true, "QueueSpectator"
		end
		if enqueue(self, id) then
			return true, "QueueSpectator"
		end
		return false, "already in round"
	end
	if state ~= self._states.MainMenu and state ~= self._states.Lobby and state ~= self._states.Ended then
		return false, `cannot enter lobby from {state}`
	end
	if self._roster[id] then
		return false, "already in lobby"
	end
	self._roster[id] = { id = id, isBot = isBot == true, ready = false }
	table.insert(self._order, id)
	if state == self._states.MainMenu then
		self._state = self._states.Lobby
	end
	refreshGate(self)
	return true, self._state
end

-- R13
function RoundStateMachine.leaveLobby(self: any, id: string): (boolean, string)
	local state = self._state
	if state ~= self._states.Lobby and state ~= self._states.ClassSelect and state ~= self._states.ReadyGate then
		return false, `cannot leave lobby from {state}`
	end
	if not self._roster[id] then
		return false, "not in lobby"
	end
	self._roster[id] = nil
	removeFromOrder(self, id)
	refreshGate(self)
	if #self._order == 0 then
		self._state = self._states.MainMenu
	end
	return true, self._state
end

-- R2
function RoundStateMachine.openClass(self: any, id: string): (boolean, string)
	if self._state ~= self._states.Lobby then
		return false, `cannot open class from {self._state}`
	end
	if not self._roster[id] then
		return false, "not in lobby"
	end
	self._state = self._states.ClassSelect
	return true, self._state
end

-- R3
function RoundStateMachine.closeClass(self: any): (boolean, string)
	if self._state ~= self._states.ClassSelect then
		return false, `cannot close class from {self._state}`
	end
	self._state = self._states.Lobby
	return true, self._state
end

-- R4, R5, R6, R7. Bots may be ready but never open the gate (L3).
function RoundStateMachine.setReady(self: any, id: string, ready: boolean): (boolean, string)
	local state = self._state
	if state ~= self._states.Lobby and state ~= self._states.ReadyGate and state ~= self._states.Countdown then
		return false, `cannot change ready from {state}`
	end
	local participant = self._roster[id]
	if not participant then
		return false, "not in lobby"
	end
	-- Bots may be ready but never open, hold, or cancel the gate (L3).
	if participant.isBot then
		participant.ready = ready
		refreshGate(self)
		return true, self._state
	end
	if state == self._states.Countdown then
		if ready then
			return true, self._state
		end
		cancelCountdown(self)
		return true, self._state
	end
	participant.ready = ready
	refreshGate(self)
	if self._gate.humanCount == 0 or not ready then
		self._state = self._states.Lobby
	elseif self._gate.readyCount == self._gate.humanCount then
		startCountdown(self)
	else
		self._state = self._states.ReadyGate
	end
	return true, self._state
end

-- R7
function RoundStateMachine.cancelCountdown(self: any): (boolean, string)
	if self._state ~= self._states.Countdown then
		return false, `cannot cancel countdown from {self._state}`
	end
	cancelCountdown(self)
	return true, self._state
end

-- R8
function RoundStateMachine.finishCountdown(self: any): (boolean, string)
	if self._state ~= self._states.Countdown then
		return false, `cannot finish countdown from {self._state}`
	end
	if not snapshotValid(self) then
		cancelCountdown(self)
		return false, "roster changed"
	end
	if self._now() < (self._countdownEndsAt or 0) then
		return false, "countdown not finished"
	end
	self._roles = self._assignRoles(participantsInOrder(self), self._roundId)
	self._state = self._states.RoleReveal
	return true, self._state
end

-- R9
function RoundStateMachine.revealDone(self: any): (boolean, string)
	if self._state ~= self._states.RoleReveal then
		return false, `cannot finish reveal from {self._state}`
	end
	self._state = self._states.Playing
	return true, self._state
end

-- R10, R14
function RoundStateMachine.endRound(self: any, reason: string): (boolean, string)
	if self._state ~= self._states.Playing then
		return false, `cannot end round from {self._state}`
	end
	self._state = self._states.Ended
	local snapshotSet = {}
	for _, id in self._snapshot or {} do
		snapshotSet[id] = true
	end
	admitQueued(self)
	self._endScreen = {}
	for _, participant in participantsInOrder(self) do
		if snapshotSet[participant.id] then
			self._endScreen[participant.id] = true
		end
	end
	self._rematchVotes = {}
	return true, `Ended:{reason}`
end

function RoundStateMachine.rematchStatus(self: any): { votes: number, needed: number, denominator: number }
	local denominator = 0
	for id in self._endScreen do
		local participant = self._roster[id]
		if participant and not participant.isBot then
			denominator += 1
		end
	end
	local votes = 0
	for id in self._rematchVotes do
		if self._endScreen[id] then
			votes += 1
		end
	end
	return {
		votes = votes,
		needed = math.floor(denominator / 2) + 1,
		denominator = denominator,
	}
end

local function evaluateRematch(self: any): boolean
	if self._state ~= self._states.Ended then
		return false
	end
	local status = self:rematchStatus()
	if status.denominator == 0 or status.votes < status.needed then
		return false
	end
	self._state = self._states.Lobby
	self._endScreen = {}
	self._rematchVotes = {}
	self._snapshot = nil
	self._countdownEndsAt = nil
	self._roles = {}
	for _, participant in participantsInOrder(self) do
		participant.ready = false
	end
	refreshGate(self)
	return true
end

-- R11. Denominator is the end screen only, re-evaluated on every leave.
function RoundStateMachine.rematch(self: any, id: string): (boolean, string)
	if self._state ~= self._states.Ended then
		return false, `cannot rematch from {self._state}`
	end
	if not self._endScreen[id] then
		return false, "not on end screen"
	end
	self._rematchVotes[id] = true
	if evaluateRematch(self) then
		return true, self._state
	end
	local status = self:rematchStatus()
	return true, `vote {status.votes}/{status.needed}`
end

-- R12
function RoundStateMachine.backToMenu(self: any): (boolean, string)
	if self._state ~= self._states.Ended then
		return false, `cannot go to menu from {self._state}`
	end
	self._state = self._states.MainMenu
	self._roster = {}
	self._order = {}
	self._queue = {}
	self._endScreen = {}
	self._rematchVotes = {}
	self._roles = {}
	self._snapshot = nil
	self._countdownEndsAt = nil
	refreshGate(self)
	return true, self._state
end

-- Disconnect or explicit leave. Countdown cancels (R7), Playing ends when no human is left (R14).
function RoundStateMachine.removePlayer(self: any, id: string): (boolean, string)
	for index, queued in self._queue do
		if queued == id then
			table.remove(self._queue, index)
			return true, "QueueSpectator removed"
		end
	end
	if not self._roster[id] then
		return false, "not in round"
	end
	if self._state == self._states.Countdown then
		self._roster[id] = nil
		removeFromOrder(self, id)
		cancelCountdown(self)
		return true, self._state
	end
	self._roster[id] = nil
	removeFromOrder(self, id)
	if self._state == self._states.Ended then
		self._endScreen[id] = nil
		if evaluateRematch(self) then
			return true, self._state
		end
	end
	refreshGate(self)
	local state = self._state
	if state == self._states.Lobby or state == self._states.ReadyGate or state == self._states.ClassSelect then
		if #self._order == 0 then
			self._state = self._states.MainMenu
		end
	elseif state == self._states.Playing then
		local humansLeft = false
		for _, participant in participantsInOrder(self) do
			if not participant.isBot then
				humansLeft = true
				break
			end
		end
		if not humansLeft then
			self:endRound("no humans left")
		end
	end
	return true, self._state
end

-- Private per-player payload. Never part of the public snapshot.
function RoundStateMachine.rolePayloadFor(self: any, id: string): any?
	local payload = self._roles[id]
	if not payload then
		return nil
	end
	return table.clone(payload)
end

-- Everything here may be replicated. No role, class of others, key position, or Neighbor identity.
function RoundStateMachine.publicSnapshot(self: any): { [string]: any }
	local roster = {}
	for _, participant in participantsInOrder(self) do
		table.insert(roster, {
			name = participant.id,
			isBot = participant.isBot,
			ready = participant.ready,
		})
	end
	return {
		state = self._state,
		roundId = self._roundId,
		roster = roster,
		queue = table.clone(self._queue),
		gate = { readyCount = self._gate.readyCount, humanCount = self._gate.humanCount },
		countdownEndsAt = self._countdownEndsAt,
	}
end

return RoundStateMachine

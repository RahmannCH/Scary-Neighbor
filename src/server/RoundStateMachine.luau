--!strict

-- Pure round state machine. No Roblox API, no os.clock: time, clock, and the state enum are injected.
local RoundStateMachine = {}
RoundStateMachine.__index = RoundStateMachine

local DEFAULT_COUNTDOWN_SECONDS = 15
-- Owner decision still open: reveal length is a named constant, not a magic number.
local DEFAULT_REVEAL_SECONDS = 4.5

export type Participant = {
	id: string,
	isBot: boolean,
	ready: boolean,
}

export type Queued = {
	id: string,
	isBot: boolean,
}

export type Options = {
	now: (() -> number)?,
	countdownSeconds: number?,
	revealSeconds: number?,
	roundState: { [string]: string }?,
	assignRoles: (
		(participants: { Participant }, roundId: number, random: ((number) -> number)?) -> { [string]: any }
	)?,
	random: ((n: number) -> number)?,
}

-- Park-Miller LCG. Pure Luau so the CLI tests never need Roblox Random.
local function seededRandom(seed: number): (number) -> number
	local state = math.floor(seed) % 2147483647
	if state <= 0 then
		state += 2147483646
	end
	return function(n: number): number
		state = (state * 16807) % 2147483647
		return state % n + 1
	end
end

-- Neighbor is always a human when one exists, never a bot, and never decided by join order.
local function defaultAssignRoles(
	participants: { Participant },
	roundId: number,
	random: ((number) -> number)?
): { [string]: any }
	local humans = {}
	for _, participant in participants do
		if not participant.isBot then
			table.insert(humans, participant.id)
		end
	end
	local neighborId = nil
	if #humans > 0 then
		local pick = random and random(#humans) or (roundId - 1) % #humans + 1
		neighborId = humans[math.clamp(pick, 1, #humans)]
	end
	local roles: { [string]: any } = {}
	for _, participant in participants do
		if participant.id == neighborId then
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
		_revealSeconds = opts.revealSeconds or DEFAULT_REVEAL_SECONDS,
		_random = opts.random,
		_assignRoles = opts.assignRoles or defaultAssignRoles,
		_roster = {} :: { [string]: Participant },
		_order = {} :: { string },
		_queue = {} :: { Queued },
		_gate = { readyCount = 0, humanCount = 0 } :: { readyCount: number, humanCount: number },
		_snapshot = nil :: { string }?,
		_countdownEndsAt = nil :: number?,
		_revealEndsAt = nil :: number?,
		_roundId = 0,
		_roles = {} :: { [string]: any },
		_endScreen = {} :: { [string]: boolean },
		_rematchVotes = {} :: { [string]: boolean },
		_classOpener = nil :: string?,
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
	local ids = {}
	for _, queued in self._queue do
		table.insert(ids, queued.id)
	end
	return ids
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

function RoundStateMachine.revealStatus(self: any): { endsAt: number? }
	return { endsAt = self._revealEndsAt }
end

function RoundStateMachine.revealSeconds(self: any): number
	return self._revealSeconds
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

local function humanCount(self: any): number
	local count = 0
	for _, participant in participantsInOrder(self) do
		if not participant.isBot then
			count += 1
		end
	end
	return count
end

-- Empty room rule: no humans means MainMenu unless bots are still around to keep a Lobby.
local function settleEmptyRoom(self: any)
	if humanCount(self) > 0 then
		return
	end
	if #self._order > 0 then
		self._state = self._states.Lobby
	else
		self._state = self._states.MainMenu
	end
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

local function enqueue(self: any, id: string, isBot: boolean): boolean
	for _, queued in self._queue do
		if queued.id == id then
			return false
		end
	end
	table.insert(self._queue, { id = id, isBot = isBot })
	return true
end

-- Round ended or countdown cancelled: waiting players return to the lobby.
local function admitQueued(self: any)
	for _, queued in self._queue do
		if not self._roster[queued.id] then
			self._roster[queued.id] = { id = queued.id, isBot = queued.isBot, ready = false }
			table.insert(self._order, queued.id)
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
		if enqueue(self, id, isBot == true) then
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
	if self._classOpener == id then
		self._classOpener = nil
		if self._state == self._states.ClassSelect then
			self._state = self._states.Lobby
		end
	end
	refreshGate(self)
	settleEmptyRoom(self)
	return true, self._state
end

-- R2. ClassSelect is global: if the opener leaves, nobody is left holding the card.
function RoundStateMachine.openClass(self: any, id: string): (boolean, string)
	if self._state ~= self._states.Lobby then
		return false, `cannot open class from {self._state}`
	end
	if not self._roster[id] then
		return false, "not in lobby"
	end
	self._state = self._states.ClassSelect
	self._classOpener = id
	return true, self._state
end

-- R3. Only the opener closes the card, unless the opener already left (release handled elsewhere).
function RoundStateMachine.closeClass(self: any, id: string?): (boolean, string)
	if self._state ~= self._states.ClassSelect then
		return false, `cannot close class from {self._state}`
	end
	if self._classOpener ~= nil and id ~= self._classOpener then
		return false, "only opener can close class card"
	end
	self._state = self._states.Lobby
	self._classOpener = nil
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
	if humanCount(self) == 0 then
		cancelCountdown(self)
		return false, "no humans"
	end
	local random = self._random
	if not random then
		random = seededRandom(math.floor(self._now()) + self._roundId * 7919)
	end
	self._roles = self._assignRoles(participantsInOrder(self), self._roundId, random)
	self._countdownEndsAt = nil
	self._revealEndsAt = self._now() + self._revealSeconds
	self._state = self._states.RoleReveal
	return true, self._state
end

-- R9. Empty reveal never enters Playing.
function RoundStateMachine.revealDone(self: any): (boolean, string)
	if self._state ~= self._states.RoleReveal then
		return false, `cannot finish reveal from {self._state}`
	end
	if humanCount(self) == 0 then
		settleEmptyRoom(self)
		return false, "no humans"
	end
	self._revealEndsAt = nil
	self._state = self._states.Playing
	return true, self._state
end

-- Ended with no human able to act on the end screen is a softlock, so leave it: bots never vote.
local function leaveEndedIfUnreachable(self: any): boolean
	if self._state ~= self._states.Ended then
		return false
	end
	for id in self._endScreen do
		local participant = self._roster[id]
		if participant and not participant.isBot then
			return false
		end
	end
	self._endScreen = {}
	self._rematchVotes = {}
	self._snapshot = nil
	self._countdownEndsAt = nil
	self._revealEndsAt = nil
	self._roles = {}
	for _, participant in participantsInOrder(self) do
		participant.ready = false
	end
	refreshGate(self)
	-- Anyone left is no longer on an end screen, so the room is a fresh lobby, not Ended.
	self._state = if #self._order > 0 then self._states.Lobby else self._states.MainMenu
	return true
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
	leaveEndedIfUnreachable(self)
	return true, self._state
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
		if queued.id == id then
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
	local state = self._state
	if state == self._states.RoleReveal then
		-- Empty reveal never enters Playing with no roster.
		if humanCount(self) == 0 then
			self._roles = {}
			self._snapshot = nil
			self._revealEndsAt = nil
			self._state = self._states.Lobby
			admitQueued(self)
			for _, participant in participantsInOrder(self) do
				participant.ready = false
			end
			refreshGate(self)
			settleEmptyRoom(self)
		end
		return true, self._state
	end
	if state == self._states.Ended then
		self._endScreen[id] = nil
		if evaluateRematch(self) then
			return true, self._state
		end
		if leaveEndedIfUnreachable(self) then
			return true, self._state
		end
	end
	if self._classOpener == id then
		self._classOpener = nil
		if self._state == self._states.ClassSelect then
			self._state = self._states.Lobby
		end
	end
	refreshGate(self)
	state = self._state
	if state == self._states.Lobby or state == self._states.ReadyGate or state == self._states.ClassSelect then
		settleEmptyRoom(self)
	elseif state == self._states.Playing then
		if humanCount(self) == 0 then
			self:endRound("no humans left")
			-- A round with no human left cannot rest on an unreachable Ended screen.
			-- T-FLOW-014: settles to Lobby or MainMenu instead of softlocking.
			if self._state == self._states.Ended then
				leaveEndedIfUnreachable(self)
			end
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

--!nonstrict

local HudMatrix = require("../../src/shared/HudMatrix")

return {
	{
		name = "T-HUD-001a Playing hides nameplate and shows timer",
		run = function()
			local row = HudMatrix.forState("Playing")
			assert(row.nameplate == "H")
			assert(row.timer == "V")
			assert(row.inventory == "V")
		end,
	},
	{
		name = "T-HUD-001b Hidden shrinks objective and hides inventory",
		run = function()
			local row = HudMatrix.forState("Hidden")
			assert(row.objective == "P")
			assert(row.inventory == "H")
			assert(row.ability == "K")
			assert(row.nameplate == "H")
		end,
	},
	{
		name = "T-HUD-001c Lobby shows nameplate, MainMenu does not",
		run = function()
			assert(HudMatrix.forState("Lobby").nameplate == "V")
			assert(HudMatrix.forState("MainMenu").nameplate == "H")
		end,
	},
	{
		name = "T-HUD-001d Monster hides inventory, Neighbor keeps Kid parity",
		run = function()
			assert(HudMatrix.forState("Playing:Monster").inventory == "H")
			local kid = HudMatrix.forState("Playing")
			local neighbor = HudMatrix.forState("Playing:Neighbor")
			for _, field in HudMatrix.FIELDS do
				assert(kid[field] == neighbor[field], `parity broke on {field}`)
			end
		end,
	},
	{
		name = "T-HUD-001e every state has every field",
		run = function()
			for _, state in
				{
					"MainMenu",
					"Lobby",
					"ClassSelect",
					"ReadyGate",
					"Countdown",
					"RoleReveal",
					"Playing",
					"Playing:Neighbor",
					"Playing:Monster",
					"Hidden",
					"Transforming",
					"Channeling",
					"Stunned",
					"Held",
					"Captured",
					"Escaped",
					"Spectator",
					"QueueSpectator",
					"Ended",
				}
			do
				local row = HudMatrix.forState(state)
				for _, field in HudMatrix.FIELDS do
					assert(
						row[field] == "V" or row[field] == "H" or row[field] == "K" or row[field] == "P",
						`{state}.{field}`
					)
				end
			end
		end,
	},
}

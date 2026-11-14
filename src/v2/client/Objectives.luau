--!strict
local Objectives = {}
function Objectives.describe(
	s: any,
	_aimed: boolean,
	_launched: boolean,
	_inFlight: boolean?
): (number, string, string, string)
	local lesson = s.tutorialStage
	if lesson == 1 and s.stored >= s.capacity then
		return 21,
			"FREE A STORAGE SLOT",
			"Launch one round, then pull the training bracket.",
			"Practice target"
	end
	if lesson == 1 then
		return 21, "PULL METAL", "Pull the steel bracket from its cradle.", "Training steel bracket"
	end
	if lesson == 2 then
		return 22, "LAUNCH METAL", "Aim at the amber target and launch.", "Practice target"
	end
	if lesson == 3 then
		return 23,
			"DISMANTLE THE RIG",
			"Pull the exposed regulator. Watch the rotor stop.",
			"Training regulator"
	end
	local stage = s.contractStage or 0
	if stage == 4 then
		return 10,
			"SEPARATOR ONLINE",
			"Contract complete. Replay at the chamber terminal; equipment stays yours.",
			"Separator restart terminal"
	end
	if stage == 3 then
		return 9,
			"RESTART THE FACILITY",
			"Warden disabled. Press F at the restart terminal.",
			"Separator restart terminal"
	end
	if stage == 2 then
		if not s.owned then
			return 7,
				"FORGE INDUCTION",
				"Kit secured. Forge Induction for 180 Salvage at the nearby bench to unlock the gate.",
				"Lane maintenance Forge"
		end
		if s.equipped ~= 2 then
			return 7,
				"EQUIP INDUCTION",
				"Fit Induction at the nearby Forge to pull heavy regulators.",
				"Lane maintenance Forge"
		end
		if not s.baffleRemoved then
			return 8,
				"REMOVE THE HEAVY BARRIER",
				"Induction online. Hold E on the heavy baffle: open the route and store its metal.",
				"Heavy separator baffle"
		end
		if not s.relaysCleared then
			return 8,
				"BREAK THE SECURITY INTERLOCK",
				"Load three pieces, aim at the Sentry group and use R / Volley. Single launches also work.",
				"Interlock Sentry"
		end
		return 8,
			"DISABLE THE SEPARATOR WARDEN",
			"Heavy hits interrupt. Pull exposed regulators to disable its shield or wide press.",
			"Separator Warden hull"
	end
	if stage == 1 then
		if not s.feedRestored then
			return 5,
				"PULL THE JAMMED COUPLING",
				"Hold E: remove the jammed coupling to power the scrap feeds.",
				"Jammed feed coupling"
		end
		if s.securityCleared then
			return 6,
				"RECOVER THE INDUCTION KIT",
				"F at the locker: kit and 180 Salvage cover your Forge fitting.",
				"Induction kit locker"
		end
		return 6,
			"DEFEAT SECURITY MACHINES",
			"Carrier guards supply; Sentry covers the lane. Pull the shield during recovery or flank.",
			"Shield Carrier hull"
	end
	if s.processingReleased then
		return 5,
			"OPEN THE LOADING ROUTE",
			"Press F at the bulkhead console, then remove the loading-feed jam.",
			"Processing lift console"
	end
	return 4,
		"DISABLE INSPECTION SECURITY",
		"Dodge amber warnings. Dismantle and launch metal.",
		"Sentry hull"
end
return Objectives

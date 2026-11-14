--!strict
local Objectives = {}
function Objectives.describe(
	s: any,
	aimed: boolean,
	_launched: boolean,
	_inFlight: boolean?
): (number, string, string, string)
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
				"FIT YOUR INDUCTION KIT",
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
				"OPEN THE HEAVY BAFFLE",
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
				"RESTORE THE LOADING LINE",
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
			"DISABLE LOADING SECURITY",
			"Carrier guards supply; Sentry covers the lane. Pull the shield during recovery or flank.",
			"Shield Carrier hull"
	end
	if s.processingReleased then
		return 5,
			"OPEN THE LOADING ROUTE",
			"Press F at the bulkhead console, then remove the loading-feed jam.",
			"Processing lift console"
	end
	if s.hits > 0 then
		return 4,
			"DISABLE INSPECTION SECURITY",
			"Move off amber warnings, then launch. Scrap outlet keeps you supplied.",
			"Sentry hull"
	end
	if s.learnedExtraction and not s.learnedLaunch then
		return 3,
			"TEST A MAGNETIC LAUNCH",
			"Click to hit the amber target. Metal is your ammunition.",
			"Practice target"
	end
	if s.learnedLaunch then
		return 3,
			"LAND A CONFIRMED HIT",
			"Hold E to reload; click to hit the amber target.",
			"Practice target"
	end
	if aimed then
		return 2,
			"LOAD YOUR FIELD RAIL",
			"Hold E at outlined metal. Rusthand holds two pieces.",
			if s.introRecovered then "Metal deposit" else "Exposed drive coupling"
	end
	return 1,
		"RECOVER YOUR FIRST METAL",
		"Pull the exposed winch coupling beside spawn.",
		if s.introRecovered then "Metal deposit" else "Exposed drive coupling"
end
return Objectives

--!strict
-- Quest goals stay separate from the immediate control banner.
local Objectives = {}
function Objectives.describe(
	s: any,
	_aimed: boolean,
	_launched: boolean,
	_inFlight: boolean?
): (number, string, string, string)
	if s.owned then
		if s.processingActive then
			return 8,
				"PROCESSING ACCESS RESTORED",
				"Complete • shutter open. Sentry combat and Scavenger recovery remain available.",
				"Processing lift console"
		end
		if s.processingReleased then
			return 7,
				"OPEN THE PROCESSING SHUTTER",
				"Latch released. Press F at the console to open the route and earn 15 Salvage.",
				"Processing lift console"
		end
		if s.nextMetal == "HEAVY" then
			return 7,
				"BYPASS THE SECURITY LOCK",
				"Hit the orange pin with the flywheel. This bypasses security and releases the shutter.",
				"Shutter shear pin"
		end
		return 7,
			"RESTORE PROCESSING ACCESS",
			"Use an Induction flywheel on the orange pin, OR defeat the Sentry to release the latch.",
			if s.equipped == 2 then "Heavy flywheel" else "Forge bench"
	end
	if s.hits > 0 then
		if s.ferrite < 6 then
			return 4,
				"RECOVER FERRITE",
				s.ferrite
					.. " / 6 Ferrite • red stock at the separator. Launch metal to free storage.",
				"Ferrite seam"
		end
		if s.salvage < 50 then
			return 5,
				"EARN INDUCTION",
				s.salvage .. " / 50 Salvage • scrap +5, practice hits +10.",
				"Practice target"
		end
		return 6,
			"FORGE INDUCTION",
			"Ready: 50 Salvage + 6 Ferrite. Open the Forge beside spawn.",
			"Forge bench"
	end
	if s.stored > 0 then
		return 3,
			"TEST A MAGNETIC LAUNCH",
			"Hit the amber practice target to earn Salvage.",
			"Practice target"
	end
	if _aimed then
		return 2,
			"LOAD YOUR FIELD RAIL",
			"Hold E at outlined metal. Rusthand stores two pieces.",
			if s.introRecovered then "Metal deposit" else "Exposed drive coupling"
	end
	return 1,
		"RECOVER YOUR FIRST METAL",
		"Pull the winch coupling or outlined scrap near spawn.",
		if s.introRecovered then "Metal deposit" else "Exposed drive coupling"
end
return Objectives

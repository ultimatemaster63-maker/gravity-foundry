--!strict
-- Presentation follows confirmed server state; it never awards resources.
local Objectives = {}
function Objectives.describe(
	s: any,
	aimed: boolean,
	launched: boolean,
	inFlight: boolean?
): (number, string, string, string)
	if s.owned then
		if s.equipped ~= 2 and s.kills == 0 then
			return 7,
				"FIT INDUCTION",
				"Induction is owned. Press B at the Forge and equip it before approaching the Sentry.",
				"Forge bench"
		end
		if not s.processingReleased then
			return 8,
				"RELEASE THE PROCESSING LOCK",
				if (s.heavyStored or 0) > 0 and s.nextMetal ~= "HEAVY"
					then "Light scrap is next on the rail. Launch it first, then send the heavy flywheel into the orange pin."
					elseif
						(s.heavyStored or 0) > 0
					then "Launch the heavy flywheel at the orange shear pin. Light scrap cannot release it."
					else "Induction can extract the heavy flywheel near the separator. Recover it to release the shutter pin.",
				if (s.heavyStored or 0) > 0 then "Shutter shear pin" else "Heavy flywheel"
		end
		if s.kills > 0 and not s.processingActive then
			return 8,
				"RESTART THE PROCESSING LIFT",
				"The pin is free and security is disabled. Press F at the lift console to raise the shutter and restore access.",
				"Processing lift console"
		end
		if s.kills > 0 then
			if s.droneUnlocked and (s.droneCollections or 0) < 3 then
				return 8,
					"CALIBRATE SCAVENGER",
					"Recover nearby scrap with your drone: "
						.. (s.droneCollections or 0)
						.. " / 3. V deploys it. Calibration improves reach and recovery speed.",
					"Metal deposit"
			end
			return 8,
				"QUAY SECURED",
				if s.droneUnlocked
					then "Scavenger recovered! V deploys or recalls it. Nearby scrap earns +5 Salvage; it pauses in combat."
					else "Induction unlocked. Refit at the Forge or challenge the returning Sentry.",
				"Metal deposit"
		end
		return 8,
			"TEST YOUR UPGRADE",
			"Load metal, dodge the amber lock, then hit the Sentry. Victory earns 20 Salvage and recovers a Scavenger Drone.",
			"Sentry hull"
	elseif s.hits > 0 then
		if s.ferrite < 6 then
			return 5,
				"COLLECT FERRITE",
				"Hold E on the red seams. Each extraction earns 2 Ferrite. "
					.. s.ferrite
					.. " / 6 ready.",
				"Ferrite seam"
		end
		if s.salvage < 50 then
			return 6,
				"EARN YOUR FIRST FRAME",
				"Extract scrap (+5) and hit the amber target (+10). "
					.. s.salvage
					.. " / 50 Salvage.",
				"Practice target"
		end
		if s.forge then
			return 7,
				"UNLOCK INDUCTION",
				"Select Induction and Forge it: 50 Salvage + 6 Ferrite.",
				"Forge bench"
		end
		return 6,
			"VISIT THE FORGE",
			"Follow the Forge marker. Press B at the bench to fabricate Induction.",
			"Forge bench"
	elseif inFlight then
		return 4,
			"HIT A TARGET TO EARN SALVAGE",
			"Metal in flight. A confirmed target hit earns 10 Salvage.",
			"Practice target"
	elseif s.stored > 0 then
		return 3,
			"LEFT CLICK TO LAUNCH",
			"Aim at the amber practice target. A confirmed hit earns 10 Salvage.",
			"Practice target"
	elseif launched then
		return 4,
			"HIT A TARGET TO EARN SALVAGE",
			"Missed? Hold E on another scrap source, then aim at the amber target and click.",
			"Metal deposit"
	elseif aimed then
		return 2,
			"HOLD E TO EXTRACT",
			"Keep recoverable metal in your sights. Fresh metal earns Salvage and loads your field rail.",
			if s.introRecovered then "Metal deposit" else "Exposed drive coupling"
	end
	return 1,
		"FIND RECOVERABLE METAL",
		if s.introRecovered
			then "The winch coupling was recovered. Follow the marker to another copper scrap source and hold E."
			else "The damaged winch is left of spawn. Aim at its exposed copper drive coupling.",
		if s.introRecovered then "Metal deposit" else "Exposed drive coupling"
end
return Objectives

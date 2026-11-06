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
		if s.kills > 0 then
			return 8,
				"QUAY SECURED",
				"Induction unlocked. Refit at the Forge or challenge the returning Sentry.",
				"Forge bench"
		end
		return 8,
			"TEST YOUR UPGRADE",
			"Load metal, then launch at the Inspection Sentry. Induction deals twice the damage.",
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
			"Keep the copper coupling in your sights. Fresh metal earns Salvage and loads your field rail.",
			"Exposed drive coupling"
	end
	return 1,
		"FIND RECOVERABLE METAL",
		"The damaged winch is left of spawn. Aim at its exposed copper drive coupling.",
		"Exposed drive coupling"
end
return Objectives

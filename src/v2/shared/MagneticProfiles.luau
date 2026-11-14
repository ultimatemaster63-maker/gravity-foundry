--!strict
-- Client-safe presentation and ability capabilities. No prices or unlock rules.
local Profiles = {}
local profiles: { [number]: any } = {
	[1] = {
		name = "Rusthand",
		heavy = false,
		color = Color3.fromRGB(146, 224, 219),
		intensity = 0.65,
		filaments = 1,
		pulseSpeed = 3.8,
		pullLight = 0.58,
		pullHeavy = 0.88,
		recovery = 2.8,
		stroke = 0.85,
		soundPitch = 1.35,
		trailLife = 0.12,
	},
	[2] = {
		name = "Induction",
		heavy = true,
		color = Color3.fromRGB(102, 212, 245),
		intensity = 1,
		filaments = 2,
		pulseSpeed = 2.8,
		pullLight = 0.48,
		pullHeavy = 0.78,
		recovery = 1.8,
		stroke = 1.2,
		soundPitch = 0.85,
		trailLife = 0.17,
		volley = { charge = 0.20, cooldown = 8 },
	},
}
function Profiles.get(tier: number): any
	return profiles[tier] or profiles[1]
end
return Profiles

--!strict
-- Local zone profiles and a bounded ambience bed; no server lighting churn.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local player = Players.LocalPlayer
local grade = Instance.new("ColorCorrectionEffect")
grade.Name, grade.Parent = "FoundryZoneGrade", Lighting
local air = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
air.Parent = Lighting
air.Density, air.Offset, air.Haze, air.Glare = 0.18, 0.1, 0.7, 0
air.Color, air.Decay = Color3.fromRGB(174, 194, 209), Color3.fromRGB(92, 114, 132)
local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
bloom.Intensity, bloom.Size, bloom.Threshold, bloom.Parent = 0.22, 20, 1.8, Lighting
Lighting.ClockTime, Lighting.Brightness, Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale =
	15.6, 1.8, 0.45, 0.7
local ambience = Instance.new("SoundGroup")
ambience.Name, ambience.Volume, ambience.Parent = "FoundryAmbience", 0.35, SoundService
local bed = Instance.new("Sound")
bed.Name, bed.SoundId, bed.Volume, bed.Looped, bed.SoundGroup, bed.Parent =
	"Facility ventilation bed", "rbxassetid://9125767459", 0, true, ambience, SoundService
bed:SetAttribute(
	"Source",
	"Creator Store / ProSoundEffects / Pod Idle Or Cruising Fast Speed Constant Tone / 2026-11-15"
)
bed:Play()
local profiles = {
	{
		ambient = Color3.fromRGB(86, 92, 104),
		outdoor = Color3.fromRGB(126, 139, 150),
		tint = Color3.fromRGB(255, 243, 224),
		contrast = 0.08,
		saturation = -0.1,
		volume = 0.025,
	},
	{
		ambient = Color3.fromRGB(72, 86, 100),
		outdoor = Color3.fromRGB(114, 132, 146),
		tint = Color3.fromRGB(234, 246, 255),
		contrast = 0.1,
		saturation = -0.13,
		volume = 0.045,
	},
	{
		ambient = Color3.fromRGB(82, 83, 88),
		outdoor = Color3.fromRGB(125, 130, 140),
		tint = Color3.fromRGB(255, 237, 217),
		contrast = 0.09,
		saturation = -0.11,
		volume = 0.055,
	},
	{
		ambient = Color3.fromRGB(60, 77, 98),
		outdoor = Color3.fromRGB(105, 126, 147),
		tint = Color3.fromRGB(223, 240, 255),
		contrast = 0.12,
		saturation = -0.12,
		volume = 0.07,
	},
	{
		ambient = Color3.fromRGB(73, 86, 111),
		outdoor = Color3.fromRGB(114, 131, 156),
		tint = Color3.fromRGB(229, 239, 255),
		contrast = 0.08,
		saturation = -0.08,
		volume = 0.035,
	},
}
local current = 0
while player.Parent do
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if r then
		local z = r.Position.Z
		local index = if z > -17
			then 1
			else if z > -57 then 2 else if z > -103 then 3 else if z > -159 then 4 else 5
		if index ~= current then
			current = index
			local p = profiles[index]
			local blend = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			TweenService
				:Create(Lighting, blend, { Ambient = p.ambient, OutdoorAmbient = p.outdoor })
				:Play()
			TweenService:Create(
				grade,
				blend,
				{ TintColor = p.tint, Contrast = p.contrast, Saturation = p.saturation }
			):Play()
			TweenService:Create(bed, blend, { Volume = p.volume }):Play()
		end
	end
	task.wait(0.25)
end
bed:Destroy()

--!strict
-- Small client voice pool. IDs are actual Creator Store licensed-catalogue results.
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Audio = {}
local group = Instance.new("SoundGroup")
group.Name, group.Volume, group.Parent = "FoundryMechanicalSFX", 0.65, SoundService
local voices: { Sound } = {}
local cursor = 0
local take = 0
local impacts = { "rbxassetid://9125672726", "rbxassetid://9125672562", "rbxassetid://9116673944" }
local source = "Creator Store / ProSoundEffects / Metal Impact / 2026-11-15"
for _ = 1, 12 do
	local s = Instance.new("Sound")
	s.SoundGroup, s.RollOffMaxDistance, s.RollOffMinDistance, s.Parent = group, 65, 6, SoundService
	table.insert(voices, s)
end
function Audio.play(file: string, parent: Instance, volume: number, pitch: number)
	cursor = cursor % #voices + 1
	local sound = voices[cursor]
	sound:Stop()
	if file == "action_jump_land.mp3" then
		take = take % #impacts + 1
		sound.SoundId = if pitch < 1 then "rbxassetid://9116673678" else impacts[take]
		sound:SetAttribute("Source", source)
	else
		sound.SoundId = "rbxasset://sounds/" .. file
		sound:SetAttribute("Source", "Roblox bundled sample")
	end
	local emitter = Instance.new("Attachment")
	if parent:IsA("BasePart") then
		emitter.WorldPosition = parent.Position
		emitter.Parent = workspace.Terrain
	else
		emitter.Parent = workspace.Terrain
	end
	sound.Parent, sound.Volume, sound.PlaybackSpeed = emitter, math.min(volume, 0.42), pitch
	sound:Play()
	Debris:AddItem(emitter, 3)
	-- Reparent pooled voices before their emitter is cleaned up.
	task.delay(2.8, function()
		if sound.Parent == emitter then
			sound:Stop()
			sound.Parent = SoundService
		end
	end)
end
return Audio

--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local shared = game.ReplicatedStorage:WaitForChild("GravityFoundryShared")
local Profiles = require(shared:WaitForChild("MagneticProfiles"))
local Motion = require(shared:WaitForChild("Motion"))
local FX = require(script.Parent.MagneticFX)
local remote = shared:WaitForChild("V2Motion") :: RemoteEvent
local animations: { [Player]: any } = {}
local rigs: { [Player]: any } = {}
local function joint(i: Instance?): boolean
	return i ~= nil and (i:IsA("Motor6D") or i:IsA("AnimationConstraint"))
end
local function rig(p: Player): any
	local c = p.Character
	local cached = rigs[p]
	if cached and cached.character == c and cached.gear.Parent then
		return cached
	end
	if not c then
		return nil
	end
	local gear = c:FindFirstChild("GravityGauntlet")
	local shoulder = c:FindFirstChild("RightShoulder", true)
	local elbow = c:FindFirstChild("RightElbow", true)
	if not gear or not shoulder or not joint(shoulder) then
		return nil
	end
	local r = {
		character = c,
		gear = gear,
		shoulder = shoulder,

		elbow = elbow,

		joints = {},
		coils = {},
		light = gear:FindFirstChild("FieldLight", true),
		pose = CFrame.identity,
		bend = CFrame.identity,
	}
	local glow = Instance.new("Highlight")
	glow.Name, glow.Adornee, glow.Enabled = "Active magnetic housing", gear, false
	glow.FillColor, glow.OutlineColor =
		Profiles.get((p:GetAttribute("V2Equipment") :: number?) or 1).color,
		Color3.fromRGB(205, 255, 235)
	glow.FillTransparency, glow.OutlineTransparency = 0.72, 0.05
	glow.DepthMode, glow.Parent = Enum.HighlightDepthMode.Occluded, gear
	r.glow = glow
	for _, d in gear:GetDescendants() do
		if joint(d) and d:GetAttribute("Mechanism") then
			table.insert(r.joints, d)
		end
		if d:IsA("BasePart") and (d:GetAttribute("Coil") or d.Name:find("Copper lamination")) then
			table.insert(r.coils, { part = d, color = d.Color, material = d.Material })
		end
	end
	rigs[p] = r
	return r
end
remote.OnClientEvent:Connect(function(event)
	FX.event(event)
	local actor = event.actor
	if event.kind == "launch" and event.metal and event.metal:GetAttribute("Volley") then
		local active = animations[actor]
		if active and active.kind == "launch" and event.time - active.start < 0.08 then
			return
		end
	end
	if typeof(actor) == "Instance" and actor:IsA("Player") then
		animations[actor] =
			{ kind = event.kind, start = event.time, target = event.target, tier = event.tier }
	end
end)
Players.PlayerRemoving:Connect(function(p)
	animations[p] = nil
	rigs[p] = nil
end)
-- Remove only our previous layer before Animator evaluation; then compose the
-- new layer after evaluation. Works with throttled and standard R15 rigs.
RunService.PreAnimation:Connect(function()
	for _, r in rigs do
		if r.applied and r.shoulder.Parent then
			r.shoulder.Transform = r.pose:Inverse() * r.shoulder.Transform
			if joint(r.elbow) and r.elbow.Parent then
				r.elbow.Transform = r.bend:Inverse() * r.elbow.Transform
			end
			r.applied = false
		end
	end
end)
RunService.PreSimulation:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	for _, p in Players:GetPlayers() do
		local r = rig(p)
		if r then
			local a = animations[p]
			local profile = Profiles.get((p:GetAttribute("V2Equipment") :: number?) or 1)
			local shoulder, elbow, energy = 0, 0, 0
			if a then
				local elapsed = now - a.start
				shoulder, elbow, energy = Motion.sample(a.kind, elapsed)
				if elapsed > 1.05 then
					animations[p] = nil
				end
			end
			if p == Players.LocalPlayer and p:GetAttribute("V2PullActive") then
				energy = math.max(energy, 0.8)
				shoulder = math.max(shoulder, 45)
			end
			local yaw = 0
			if a and typeof(a.target) == "Vector3" then
				local torso = r.shoulder.Part0
				if torso then
					local direction = torso.CFrame:VectorToObjectSpace(a.target - torso.Position)
					yaw = math.clamp(math.atan2(-direction.X, -direction.Z), -0.55, 0.55) * energy
				end
			end
			local alpha = 1 - math.exp(-24 * dt)
			r.pose =
				r.pose:Lerp(CFrame.Angles(math.rad(shoulder), yaw, math.rad(8 * energy)), alpha)
			r.bend = r.bend:Lerp(CFrame.Angles(math.rad(elbow), 0, 0), alpha)
			r.shoulder.Transform = r.pose * r.shoulder.Transform
			r.applied = true
			r.shoulder:SetAttribute("MotionLayerAngle", shoulder)
			if joint(r.elbow) then
				r.elbow.Transform = r.bend * r.elbow.Transform
			end
			for _, j in r.joints do
				j.Transform =
					CFrame.new(0, (j:GetAttribute("Stroke") or 0.12) * energy * profile.stroke, 0)
			end
			for _, coil in r.coils do
				coil.part.Color = coil.color:Lerp(profile.color, energy * 0.9)
				coil.part.Material = if energy > 0.35 then Enum.Material.Neon else coil.material
			end
			if r.light then
				r.light.Brightness, r.light.Range = energy * 4, 7
			end
			r.glow.Enabled = energy > 0.15
			r.gear:SetAttribute("AnimationEnergy", energy)
		end
	end
end)

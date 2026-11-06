--!strict
-- One bounded update loop. Only validated server events animate other players.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local shared = game.ReplicatedStorage:WaitForChild("GravityFoundryShared")
local Motion = require(shared:WaitForChild("Motion"))
local remote = shared:WaitForChild("V2Motion") :: RemoteEvent
local jade = Color3.fromRGB(131, 191, 178)
local animations: { [Player]: any } = {}
local rigs: { [Player]: any } = {}
local effects = Instance.new("Folder")
effects.Name = "GravityFoundryMotionFX"
effects.Parent = workspace
local function soundAt(parent: Instance, file: string, volume: number, pitch: number)
	local sound = Instance.new("Sound")
	sound.SoundId, sound.Volume, sound.PlaybackSpeed = "rbxasset://sounds/" .. file, volume, pitch
	sound.RollOffMaxDistance = 45
	sound.Parent = parent
	sound:Play()
	Debris:AddItem(sound, 2)
end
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
	glow.FillColor, glow.OutlineColor = jade, Color3.fromRGB(205, 255, 235)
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
local function beam(p: Player, metal: BasePart?, launching: boolean?)
	local r = rig(p)
	if not r or not metal or #effects:GetChildren() > 34 then
		return
	end
	local emitter = r.gear:FindFirstChild("FieldEmitter", true)
	if not emitter or not emitter:IsA("BasePart") then
		return
	end
	local a = emitter:FindFirstChildOfClass("Attachment")
	if not a then
		return
	end
	local b = Instance.new("Attachment")
	b.Name = "PullContact"
	b.Parent = metal
	local duration = if launching
		then Motion.releaseDelay + 0.12
		else metal:GetAttribute("PullDuration") or Motion.pullTime
	if not launching then
		soundAt(emitter, "action_get_up.mp3", 0.22, 1.6)
	end
	for i = -1, 1 do
		local line = Instance.new("Beam")
		line.Attachment0, line.Attachment1 = if launching then a else b, if launching then b else a
		line.Color = ColorSequence.new(jade, Color3.fromRGB(222, 245, 233))
		line.Width0, line.Width1 = 0.12, 0.18
		line.LightEmission, line.LightInfluence = 0.8, 0.2
		line.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		line.TextureLength, line.TextureSpeed = 0.8, 3
		line.Transparency = NumberSequence.new(0.2)
		line.FaceCamera, line.Segments = true, 8
		line.CurveSize0, line.CurveSize1 = i * 0.7, -i * 0.5
		line.Parent = effects
		Debris:AddItem(line, duration + 0.06)
	end
	for i = 1, 3 do
		local pulse = Instance.new("Part")
		pulse.Name, pulse.Shape, pulse.Size =
			"Inward field pulse", Enum.PartType.Ball, Vector3.one * 0.22
		pulse.Color, pulse.Material = jade, Enum.Material.Neon
		pulse.Anchored, pulse.CanCollide, pulse.CanQuery, pulse.CanTouch = true, false, false, false
		pulse.Parent = effects
		local start = os.clock()
		local connection: RBXScriptConnection
		connection = RunService.Heartbeat:Connect(function()
			local elapsed = os.clock() - start
			if elapsed > duration or not metal.Parent or not emitter.Parent then
				connection:Disconnect()
				pulse:Destroy()
				return
			end
			local t = (elapsed * 4 + i / 3) % 1
			pulse.Position = (
				if launching
					then emitter.Position:Lerp(metal.Position, t)
					else metal.Position:Lerp(emitter.Position, t)
			) + Vector3.new(0, math.sin(t * math.pi) * 0.15, 0)
		end)
	end
	Debris:AddItem(b, duration + 0.08)
end
local function impact(pos: Vector3, hit: boolean, tint: Color3?, heavy: boolean?)
	if #effects:GetChildren() > 24 then
		return
	end
	local f = Instance.new("Part")
	f.Name = "Confirmed magnetic impact"
	f.Shape = Enum.PartType.Ball
	f.Size = Vector3.one * 0.3
	f.CFrame = CFrame.new(pos)
	f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch = true, false, false, false
	f.Material = Enum.Material.Neon
	f.Color = tint or (if hit then Color3.fromRGB(230, 183, 92) else Color3.fromRGB(159, 173, 173))
	f.Parent = effects
	if not tint then
		soundAt(
			f,
			if hit then "impact_explosion_03.mp3" else "action_jump_land.mp3",
			if heavy then 0.25 elseif hit then 0.18 else 0.1,
			if heavy then 0.85 elseif hit then 1.5 else 1.8
		)
	end
	local tween = game:GetService("TweenService"):Create(
		f,
		TweenInfo.new(0.22),
		{ Size = Vector3.one * (if heavy then 2 elseif hit then 1.4 else 0.55), Transparency = 1 }
	)
	tween:Play()
	Debris:AddItem(f, 0.24)
end
remote.OnClientEvent:Connect(function(event)
	if event.kind == "stored" then
		if event.actor and event.actor:IsA("Player") then
			animations[event.actor] = { kind = "stored", start = event.time }
		end
		if event.metal and event.metal.Parent then
			impact(event.metal.Position, false, jade)
			soundAt(event.metal, "volume_slider.ogg", 0.3, 1.7)
		end
		return
	end
	if event.kind == "impact" then
		impact(event.position, event.hit, nil, event.heavy)
		for i = 1, (if event.heavy then 7 else 4) do
			if #effects:GetChildren() > 40 then
				break
			end
			local spark = Instance.new("Part")
			spark.Name, spark.Size, spark.Position =
				"Contact shard", Vector3.new(0.07, 0.07, 0.35), event.position
			spark.Color, spark.Material = Color3.fromRGB(235, 185, 95), Enum.Material.Neon
			spark.Anchored, spark.CanCollide, spark.CanQuery, spark.CanTouch =
				true, false, false, false
			spark.Parent = effects
			local normal = event.normal or Vector3.yAxis
			local direction = (normal + Vector3.new(math.sin(i * 2.4), 0.5, math.cos(i * 2.4))).Unit
			game:GetService("TweenService")
				:Create(spark, TweenInfo.new(0.22), {
					Position = event.position + direction * (if event.heavy then 3 else 1.6),
					Transparency = 1,
				})
				:Play()
			Debris:AddItem(spark, 0.24)
		end
		if event.damage and #effects:GetChildren() < 24 then
			local anchor = Instance.new("Part")
			anchor.Name, anchor.Size, anchor.Position =
				"Confirmed damage", Vector3.one * 0.1, event.position
			anchor.Transparency = 1
			anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch =
				true, false, false, false
			anchor.Parent = effects
			local gui = Instance.new("BillboardGui")
			gui.Size, gui.AlwaysOnTop, gui.MaxDistance = UDim2.fromOffset(100, 40), false, 80
			gui.Parent = anchor
			local text = Instance.new("TextLabel")
			text.Size, text.BackgroundTransparency = UDim2.fromScale(1, 1), 1
			text.Font, text.TextSize = Enum.Font.BuilderSansBold, 28
			text.Text, text.TextColor3, text.TextStrokeTransparency =
				"-" .. event.damage, Color3.fromRGB(244, 190, 87), 0.2
			text.Parent = gui
			game:GetService("TweenService")
				:Create(
					anchor,
					TweenInfo.new(0.7),
					{ Position = event.position + Vector3.new(0, 2, 0) }
				)
				:Play()
			game:GetService("TweenService")
				:Create(
					text,
					TweenInfo.new(0.7),
					{ TextTransparency = 1, TextStrokeTransparency = 1 }
				)
				:Play()
			Debris:AddItem(anchor, 0.75)
		end
		return
	end
	local p = event.actor
	if typeof(p) ~= "Instance" or not p:IsA("Player") then
		return
	end
	animations[p] =
		{ kind = event.kind, start = event.time, target = event.target, tier = event.tier }
	if event.kind == "pull" then
		beam(p, event.metal)
	elseif event.kind == "launch" and event.metal then
		local metal = event.metal
		beam(p, metal, true)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, 0.15, 0), Vector3.new(0, -0.15, 0)
		a.Parent, b.Parent = metal, metal
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1, trail.Lifetime =
			a, b, if metal:GetAttribute("MetalClass") == "Heavy" then 0.28 else 0.16
		trail.Color = ColorSequence.new(jade)
		trail.Transparency = NumberSequence.new(0.25, 1)
		trail.Parent = metal
		soundAt(
			metal,
			"action_jump_land.mp3",
			0.22,
			if metal:GetAttribute("MetalClass") == "Heavy" then 0.75 else 1.4
		)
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
				j.Transform = CFrame.new(0, (j:GetAttribute("Stroke") or 0.12) * energy, 0)
			end
			for _, coil in r.coils do
				coil.part.Color = coil.color:Lerp(jade, energy * 0.9)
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

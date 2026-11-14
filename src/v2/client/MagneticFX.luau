--!strict
-- Original split-pole field language. Cosmetic proxies never decide hits or rewards.
local FX = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local shared = game.ReplicatedStorage.GravityFoundryShared
local Motion = require(shared.Motion)
local Gear = require(shared.Gear)
local player = Players.LocalPlayer
local mint, amber = Color3.fromRGB(126, 224, 194), Color3.fromRGB(238, 174, 91)
local folder = Instance.new("Folder")
folder.Name, folder.Parent = "MagneticPresentation", workspace
local tracked: { [BasePart]: any } = {}
local view: any = nil
local energy, recoil, heavyAction = 0, 0, false
local function cosmetic(name: string, size: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color = name, size, color
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
		true, false, false, false, false
	p.Parent = folder
	return p
end
local function sound(parent: Instance, file: string, volume: number, pitch: number)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed = "rbxasset://sounds/" .. file, volume, pitch
	s.RollOffMaxDistance, s.Parent = 65, parent
	s:Play()
	Debris:AddItem(s, 2)
end
local function band(parent: BasePart, radius: number, color: Color3, tilt: number): { Beam }
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.CFrame = CFrame.new(0, radius, 0) * CFrame.Angles(0, tilt, 0)
	b.CFrame = CFrame.new(0, -radius, 0) * CFrame.Angles(0, tilt, 0)
	a.Parent, b.Parent = parent, parent
	local beams = {}
	for _, side in { -1, 1 } do
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = a, b
		beam.CurveSize0, beam.CurveSize1 = radius * 1.333 * side, -radius * 1.333 * side
		beam.Width0, beam.Width1, beam.Segments = 0.026, 0.026, 16
		beam.Color, beam.LightEmission, beam.LightInfluence = ColorSequence.new(color), 0.55, 0
		beam.Transparency, beam.FaceCamera =
			NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.18, 0.45),
				NumberSequenceKeypoint.new(0.38, 0.45),
				NumberSequenceKeypoint.new(0.5, 1),
				NumberSequenceKeypoint.new(0.62, 0.45),
				NumberSequenceKeypoint.new(0.82, 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}), true
		beam.Parent = parent
		table.insert(beams, beam)
	end
	return beams
end
local function cradle(parent: BasePart, color: Color3): { Beam }
	local beams = {}
	local half = parent.Size * 0.5 + Vector3.one * 0.12
	for _, x in { -1, 1 } do
		for _, y in { -1, 1 } do
			local a, b = Instance.new("Attachment"), Instance.new("Attachment")
			a.Position = Vector3.new(x * half.X, y * half.Y * 0.55, half.Z)
			b.Position = Vector3.new(x * half.X * 0.55, y * half.Y, half.Z)
			a.Axis, b.Axis = Vector3.new(0, y, 0), Vector3.new(-x, 0, 0)
			a.Parent, b.Parent = parent, parent
			local line = Instance.new("Beam")
			line.Attachment0, line.Attachment1 = a, b
			line.CurveSize0, line.CurveSize1 = half.Y * 0.32, half.X * 0.32
			line.Width0, line.Width1, line.Segments = 0.025, 0.025, 6
			line.Color, line.LightEmission, line.LightInfluence = ColorSequence.new(color), 0.5, 0
			line.Transparency, line.FaceCamera = NumberSequence.new(0.3), true
			line.Parent = parent
			table.insert(beams, line)
		end
	end
	return beams
end
local function attachTrail(p: BasePart, width: number, color: Color3, lifetime: number): Trail
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, width / 2, 0), Vector3.new(0, -width / 2, 0)
	a.Parent, b.Parent = p, p
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1, t.Lifetime = a, b, lifetime
	t.Color, t.LightEmission, t.LightInfluence = ColorSequence.new(color), 0.6, 0
	t.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
		NumberSequenceKeypoint.new(0.25, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	t.WidthScale = NumberSequence.new(1, 0)
	t.MinLength, t.FaceCamera, t.Enabled, t.Parent = 0.03, true, false, p
	return t
end
local function firstPerson(): boolean
	local c = player.Character
	local head = c and c:FindFirstChild("Head") :: BasePart?
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then
		return false
	end
	return head ~= nil and (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude < 1.5
end
local function viewmodel()
	local tier = player:GetAttribute("V2Equipment") or 1
	if view and (view.tier ~= tier or view.character ~= player.Character) then
		view.model:Destroy()
		view = nil
	end
	if not view then
		local model = Gear.build(tier)
		model.Name = "First person fitted gauntlet"
		local pieces = {}
		local pivot = model:GetPivot()
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
					true, false, false, false, false
				table.insert(pieces, {
					part = p,
					offset = pivot:ToObjectSpace(p.CFrame),
					color = p.Color,
					material = p.Material,
					transparency = p.Transparency,
				})
			end
		end
		model.Parent = folder
		view = {
			model = model,
			pieces = pieces,
			tier = tier,
			character = player.Character,
			emitter = model:FindFirstChild("FieldEmitter", true),
		}
	end
end
local function emitter(actor: Player): BasePart?
	if actor == player and firstPerson() and view then
		return view.emitter
	end
	local gear = actor.Character and actor.Character:FindFirstChild("GravityGauntlet")
	return gear and gear:FindFirstChild("FieldEmitter", true) :: BasePart?
end
function FX.impact(event: any)
	if not event.hit or #folder:GetChildren() > 55 then
		return
	end
	local pos, normal = event.position, event.normal or Vector3.yAxis
	if (workspace.CurrentCamera.CFrame.Position - pos).Magnitude > 140 then
		return
	end
	local anchor = cosmetic("Metal contact", Vector3.one * 0.05, amber)
	anchor.Transparency, anchor.CFrame = 1, CFrame.lookAt(pos, pos + normal)
	local flash = Instance.new("ParticleEmitter")
	flash.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	flash.Rate, flash.Lifetime, flash.Speed, flash.LightEmission =
		0, NumberRange.new(0.065, 0.1), NumberRange.new(0), 1
	flash.Size = NumberSequence.new(if event.heavy then 1.8 else 0.95, 0)
	flash.Color, flash.Parent = ColorSequence.new(Color3.fromRGB(255, 234, 194)), anchor
	flash:Emit(1)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Parent =
		amber, if event.heavy then 9 else 5, 3, anchor
	TweenService:Create(light, TweenInfo.new(0.14), { Brightness = 0 }):Play()
	for i = 1, (if event.heavy then 10 else 6) do
		local angle = i * 2.399
		local direction = anchor.CFrame:VectorToWorldSpace(
			Vector3.new(math.cos(angle) * 0.75, math.sin(angle) * 0.75, -0.65)
		).Unit
		local shard = cosmetic(
			"Directional hot swarf",
			Vector3.new(0.035, 0.035, if event.heavy then 0.6 else 0.35),
			amber
		)
		shard.Material, shard.CFrame = Enum.Material.Neon, CFrame.lookAt(pos, pos + direction)
		local trail = attachTrail(shard, 0.045, amber, 0.1)
		trail.Enabled = true
		TweenService
			:Create(shard, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = pos + direction * (if event.heavy then 4 else 2.3) - Vector3.yAxis * 0.6,
				Transparency = 1,
			})
			:Play()
		Debris:AddItem(shard, 0.45)
	end
	if event.heavy then
		local arcs = band(anchor, 0.5, amber, 0)
		for _, arc in arcs do
			arc.Width0, arc.Width1 = 0.06, 0.06
		end
		task.delay(0.06, function()
			for _, a in anchor:GetChildren() do
				if a:IsA("Attachment") then
					TweenService:Create(a, TweenInfo.new(0.22), { Position = a.Position * 4 })
						:Play()
				end
			end
		end)
	end
	sound(
		anchor,
		"action_jump_land.mp3",
		if event.heavy then 0.38 else 0.22,
		if event.heavy then 0.7 else 1.3
	)
	if event.heavy then
		sound(anchor, "impact_explosion_03.mp3", 0.16, 0.72)
	end
	if event.damage and event.damage > 0 then
		local gui = Instance.new("BillboardGui")
		gui.Size, gui.StudsOffset, gui.MaxDistance =
			UDim2.fromOffset(100, 35), Vector3.new(0, 1.2, 0), 90
		gui.Parent = anchor
		local text = Instance.new("TextLabel")
		text.Size, text.BackgroundTransparency, text.Font, text.TextSize =
			UDim2.fromScale(1, 1), 1, Enum.Font.BuilderSansBold, 23
		text.Text, text.TextColor3, text.TextStrokeTransparency = tostring(event.damage), amber, 0.3
		text.Parent = gui
		TweenService:Create(gui, TweenInfo.new(0.55), { StudsOffset = Vector3.new(0, 2.5, 0) })
			:Play()
		TweenService
			:Create(text, TweenInfo.new(0.55), { TextTransparency = 1, TextStrokeTransparency = 1 })
			:Play()
	end
	Debris:AddItem(anchor, 0.6)
end
function FX.event(event: any)
	if event.kind == "impact" then
		FX.impact(event)
		return
	end
	local metal = event.metal
	if not metal or not metal:IsA("BasePart") then
		return
	end
	local data = tracked[metal]
	if event.kind == "pull" and not data then
		if #folder:GetChildren() > 45 then
			return
		end
		local proxy = metal:Clone()
		proxy:ClearAllChildren()
		proxy.Name = "Suspended " .. (metal:GetAttribute("SourceName") or "metal")
		proxy.Anchored, proxy.CanQuery, proxy.CanCollide, proxy.CanTouch, proxy.LocalTransparencyModifier =
			true, false, false, false, 0
		proxy.Parent = folder
		local heavy = metal:GetAttribute("MetalClass") == "Heavy"
		data = {
			proxy = proxy,
			actor = event.actor,
			tier = event.tier,
			heavy = heavy,
			start = event.time,
			origin = metal:GetAttribute("PullOrigin") or metal.CFrame,
			bands = {},
			state = "pull",
		}
		tracked[metal] = data
		metal.LocalTransparencyModifier = 1
		data.bands = cradle(proxy, if heavy then amber else mint)
		data.trail = attachTrail(
			proxy,
			if heavy then 0.25 else 0.12,
			if heavy then amber else mint,
			if heavy then 0.25 else 0.17
		)
		data.coreTrail = attachTrail(proxy, 0.035, Color3.fromRGB(232, 255, 243), 0.09)
		local e = emitter(event.actor)
		if e then
			local a, b = Instance.new("Attachment"), Instance.new("Attachment")
			a.Parent, b.Parent = e, proxy
			data.contact = a
			for i = 1, (if heavy then 2 else 1) do
				local beam = Instance.new("Beam")
				beam.Attachment0, beam.Attachment1 = a, b
				beam.Width0, beam.Width1 = 0.035, 0.065
				beam.CurveSize0, beam.CurveSize1 = (if i == 1 then 1 else -1) * 0.8, 0.4
				beam.Color, beam.LightEmission, beam.LightInfluence =
					ColorSequence.new(if heavy and i == 2 then amber else mint), 0.65, 0
				beam.Segments, beam.FaceCamera = 12, true
				beam.Transparency = NumberSequence.new(0.25)
				beam.Parent = a
			end
			sound(e, "action_get_up.mp3", 0.18, if heavy then 0.8 else 1.45)
		end
	elseif event.kind == "launch" and data then
		data.state, data.launchOrigin, data.destination, data.launchAt =
			"launch", data.proxy.CFrame, event.target, event.time
		data.duration = metal:GetAttribute("FlightDuration") or 0.3
		data.trail.Enabled, data.coreTrail.Enabled = true, true
		if data.contact then
			data.contact:Destroy()
			data.contact = nil
		end
		sound(data.proxy, "action_jump.mp3", 0.22, if data.heavy then 0.65 else 1.25)
	elseif event.kind == "stored" and data then
		data.state = "stored"
		if data.contact then
			data.contact:Destroy()
			data.contact = nil
		end
		sound(data.proxy, "volume_slider.ogg", 0.15, if data.heavy then 0.7 else 1.25)
	end
	if event.actor == player then
		energy = 1
		heavyAction = metal:GetAttribute("MetalClass") == "Heavy"
		if event.kind == "launch" then
			recoil = if heavyAction then 0.16 else 0.08
		end
	end
end
RunService:BindToRenderStep(
	"MagneticPresentation",
	Enum.RenderPriority.Camera.Value + 2,
	function(dt)
		local cam = workspace.CurrentCamera
		local fp = firstPerson()
		viewmodel()
		energy = math.max(0, energy - dt * (if heavyAction then 1.2 else 2))
		recoil *= math.exp(-14 * dt)
		local active = math.max(energy, if player:GetAttribute("V2PullActive") then 0.65 else 0)
		local t = workspace:GetServerTimeNow()
		if view then
			local cf = cam.CFrame
				* CFrame.new(0.96, -1.05 + active * 0.12, -1.9 + recoil)
				* CFrame.Angles(math.rad(65) - active * 0.08, math.rad(-12), math.rad(-12))
			for _, v in view.pieces do
				local p = v.part
				p.LocalTransparencyModifier = if fp then 0 else 1
				p.CFrame = cf
					* v.offset
					* (
						if p:GetAttribute("Mechanism")
							then CFrame.new(0, (p:GetAttribute("Stroke") or 0.06) * active, 0)
							else CFrame.identity
					)
				if p:GetAttribute("Coil") or p.Name:lower():find("inlay") then
					p.Color = v.color:Lerp(if view.tier == 2 then amber else mint, active * 0.8)
					p.Material = if active > 0.25 then Enum.Material.Neon else v.material
				end
			end
		end
		for metal, data in tracked do
			local root = data.actor.Character
				and data.actor.Character:FindFirstChild("HumanoidRootPart")
			if not metal.Parent or not root then
				if data.contact then
					data.contact:Destroy()
				end
				data.proxy:Destroy()
				tracked[metal] = nil
			else
				metal.LocalTransparencyModifier = 1
				local slot = metal:GetAttribute("RailSlot") or 1
				-- Size-aware four-lane rack: secondary pieces sit farther out and back.
				local extent = data.proxy.Size.Magnitude * 0.5
				local row = math.floor((slot - 1) / 2)
				local side = if slot % 2 == 1 then -1 else 1
				local spacing = 2.15 + extent * 0.45 + row * 1.6
				local destination = root.CFrame
					* CFrame.new(side * spacing, 0.15 - row * 0.5, -2.8 + row * 1.8)
					* CFrame.Angles(0.1, 0, side * 0.08)
				if fp and data.actor == player then
					local depth = 7.2 + extent * 0.75 + row * 1.5
					local positions = {
						Vector2.new(-0.38, -0.22),
						Vector2.new(-0.72, 0.04),
						Vector2.new(0.72, 0.04),
						Vector2.new(0.4, 0.3),
					}
					local lane = positions[slot] or positions[4]
					destination = cam.CFrame
						* CFrame.new(
							depth * lane.X,
							depth * lane.Y + math.sin(t * 2 + slot) * 0.025,
							-depth
						)
						* CFrame.Angles(0.1, math.sin(t * 0.7) * 0.08, side * 0.08)
				end

				if data.state == "launch" then
					data.proxy.CFrame = Motion.flight(
						data.launchOrigin,
						data.destination,
						t - data.launchAt,
						data.duration,
						data.heavy
					)
				elseif t - data.start < (metal:GetAttribute("PullDuration") or Motion.pullTime) then
					data.proxy.CFrame = Motion.pull(
						data.origin,
						destination,
						root.Position,
						t - data.start,
						metal:GetAttribute("PullDuration")
					)
				else
					data.proxy.CFrame = data.proxy.CFrame:Lerp(destination, 1 - math.exp(-18 * dt))
				end
				for _, b in data.bands do
					b.Enabled = data.state ~= "launch"
				end
			end
		end
	end
)
return FX

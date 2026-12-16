--!strict
-- Local presentation only. Server metal instances remain the ammunition authority.
local FX = {}
local Audio = require(script.Parent.MechanicalAudio)
local Body = require(game.ReplicatedStorage.GravityFoundryShared.MetalBody)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local shared = game.ReplicatedStorage:WaitForChild("GravityFoundryShared")
local Motion = require(shared:WaitForChild("Motion"))
local Gear = require(shared:WaitForChild("Gear"))
local Profiles = require(shared:WaitForChild("MagneticProfiles"))
local player = Players.LocalPlayer
local white, amber = Color3.fromRGB(229, 254, 255), Color3.fromRGB(238, 174, 91)
local folder = Instance.new("Folder")
folder.Name, folder.Parent = "MagneticPresentation", workspace
local tracked: { [BasePart]: any } = {}
local charges: { [Player]: any } = {}
local view: any = nil
local energy, recoil, scanClock = 0, 0, 0
local lastRelease, lastImpact = -10, -10
local lastImpactPosition = Vector3.zero
local targetSource: BasePart? = nil
local targetStatus = "UNAVAILABLE"
local acquisition: any = nil
local function cosmetic(name: string, size: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color = name, size, color
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
		true, false, false, false, false
	p.Parent = folder
	return p
end
local function sound(parent: Instance, file: string, volume: number, pitch: number)
	Audio.play(file, parent, volume, pitch)
end
local function burst(parent: BasePart, color: Color3, count: number, size: number, speed: number)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Rate, e.Lifetime, e.Speed =
		0, NumberRange.new(0.09, 0.22), NumberRange.new(speed * 0.6, speed)
	e.LightEmission, e.LightInfluence = 0.8, 0
	e.SpreadAngle, e.EmissionDirection = Vector2.new(35, 35), Enum.NormalId.Front
	e.Size, e.Color = NumberSequence.new(size, 0), ColorSequence.new(color)
	e.Transparency = NumberSequence.new(0.05, 1)
	e.Drag, e.Parent = 4, parent
	e:Emit(count)
	Debris:AddItem(e, 0.3)
end
local function trail(p: BasePart, width: number, color: Color3, lifetime: number): Trail
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, width / 2, 0), Vector3.new(0, -width / 2, 0)
	a.Parent, b.Parent = p, p
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1, t.Lifetime = a, b, lifetime
	t.Color, t.LightEmission, t.LightInfluence = ColorSequence.new(color), 0.55, 0
	t.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(0.2, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	t.WidthScale, t.MinLength, t.FaceCamera = NumberSequence.new(1, 0), 0.035, true
	t.Enabled, t.Parent = false, p
	return t
end
local function filament(a: Attachment, b: Attachment, color: Color3, width: number): Beam
	local line = Instance.new("Beam")
	line.Attachment0, line.Attachment1 = a, b
	line.Width0, line.Width1, line.Segments = width, width * 0.55, 16
	line.Color, line.LightEmission, line.LightInfluence = ColorSequence.new(color), 0.5, 0
	line.FaceCamera, line.Transparency, line.Parent = true, NumberSequence.new(0.45), a
	return line
end
local function firstPerson(): boolean
	local c = player.Character
	local head = c and c:FindFirstChild("Head") :: BasePart?
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return h ~= nil
		and h.Health > 0
		and head ~= nil
		and (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude < 1.5
end
local function viewmodel()
	local tier = player:GetAttribute("V2Equipment") or 1
	if view and (view.tier ~= tier or view.character ~= player.Character) then
		view.model:Destroy()
		view = nil
	end
	if view then
		return
	end
	local model = Gear.build(tier)
	model.Name = "First person fitted gauntlet"
	local pieces, pivot = {}, model:GetPivot()
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
				true, false, false, false, false
			table.insert(pieces, {
				part = p,
				offset = pivot:ToObjectSpace(p.CFrame),
				color = p.Color,
				material = p.Material,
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
		light = model:FindFirstChild("FieldLight", true),
	}
end
local function emitter(actor: Player): BasePart?
	if actor == player and firstPerson() and view then
		return view.emitter
	end
	local gear = actor.Character and actor.Character:FindFirstChild("GravityGauntlet")
	return gear and gear:FindFirstChild("FieldEmitter", true) :: BasePart?
end
local function disconnect(data: any)
	if data.connection then
		data.connection.anchor:Destroy()
		data.connection.a:Destroy()
		for _, bead in data.connection.beads do
			bead:Destroy()
		end
		data.connection = nil
	end
end
local function connect(data: any)
	if data.connection then
		return
	end
	local anchor = cosmetic("Field contact endpoint", Vector3.one * 0.02, white)
	anchor.Transparency = 1
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = data.proxy, anchor
	local lines, beads = {}, {}
	for i = 1, data.profile.filaments do
		local line = filament(
			a,
			b,
			data.profile.color,
			if data.heavy then 0.026 else if i == 1 then 0.018 else 0.011
		)
		line.CurveSize0, line.CurveSize1 = if i == 1 then 0.55 else -0.55, 0.35
		table.insert(lines, line)
	end
	for _ = 1, (if data.heavy then 5 else 4) do
		local p = cosmetic("Travelling white field charge", Vector3.one * 0.065, white)
		p.Shape, p.Material = Enum.PartType.Ball, Enum.Material.Neon
		table.insert(beads, p)
	end
	data.connection = { anchor = anchor, a = a, b = b, lines = lines, beads = beads }
end
local function cubic(line: Beam, t: number): Vector3
	local a, b = line.Attachment0 :: Attachment, line.Attachment1 :: Attachment
	local p0, p3 = a.WorldPosition, b.WorldPosition
	local p1, p2 = p0 + a.WorldAxis * line.CurveSize0, p3 - b.WorldAxis * line.CurveSize1
	return p0 * (1 - t) ^ 3 + p1 * (3 * (1 - t) ^ 2 * t) + p2 * (3 * (1 - t) * t * t) + p3 * t ^ 3
end
local function cradle(parent: BasePart, color: Color3, scale: number, width: number): { Beam }
	local lines = {}
	local half = parent.Size * (0.5 * scale) + Vector3.one * 0.045
	for _, x in { -1, 1 } do
		for _, y in { -1, 1 } do
			local a, b = Instance.new("Attachment"), Instance.new("Attachment")
			a.Position = Vector3.new(x * half.X, y * half.Y * 0.55, half.Z)
			b.Position = Vector3.new(x * half.X * 0.55, y * half.Y, half.Z)
			a.Axis, b.Axis = Vector3.new(0, y, 0), Vector3.new(-x, 0, 0)
			a.Parent, b.Parent = parent, parent
			local line = filament(a, b, color, width)
			line.CurveSize0, line.CurveSize1, line.Segments = half.Y * 0.32, half.X * 0.32, 8
			line.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.16, 0.5),
				NumberSequenceKeypoint.new(0.82, 0.5),
				NumberSequenceKeypoint.new(1, 1),
			})
			table.insert(lines, line)
		end
	end
	return lines
end
local function track(metal: BasePart, actor: Player, tier: number): any
	if tracked[metal] then
		return tracked[metal]
	end
	if not metal.Parent or not metal:GetAttribute("CapturedAt") then
		return nil
	end
	local proxy = metal:Clone()
	Body.clean(proxy)
	proxy.Name = "Suspended " .. ((metal:GetAttribute("SourceName") :: string?) or "metal")
	proxy.Anchored, proxy.CanQuery, proxy.CanCollide, proxy.CanTouch, proxy.CastShadow =
		true, false, false, false, false
	-- Always reset visibility: a renewable source/proxy may have been locally hidden.
	proxy.Transparency, proxy.LocalTransparencyModifier, proxy.Parent = 0, 0, folder
	local profile = Profiles.get(tier)
	local data = {
		proxy = proxy,
		actor = actor,
		character = actor.Character,
		tier = tier,
		profile = profile,
		heavy = metal:GetAttribute("MetalClass") == "Heavy",
		start = metal:GetAttribute("CapturedAt"),
		origin = metal:GetAttribute("PullOrigin") or metal.CFrame,
		state = "pull",
	}
	tracked[metal] = data
	data.bands = cradle(proxy, profile.color, 1.08, 0.018)
	if data.heavy then
		for _, line in cradle(proxy, amber, 1.34, 0.028) do
			table.insert(data.bands, line)
		end
	end
	data.trail = trail(proxy, if data.heavy then 0.22 else 0.1, profile.color, profile.trailLife)
	data.coreTrail = trail(proxy, 0.025, white, 0.075)
	data.motes = {}
	for _ = 1, (if data.heavy then 4 else 2) do
		local p = cosmetic("Containment charge", Vector3.one * 0.035, white)
		p.Shape, p.Material, p.Parent = Enum.PartType.Ball, Enum.Material.Neon, proxy
		table.insert(data.motes, p)
	end
	Body.hide(metal, 1)
	return data
end
local function launch(data: any, metal: BasePart, event: any)
	if data.state == "launch" then
		return
	end
	data.state, data.launchOrigin, data.destination, data.launchAt =
		"launch", data.proxy.CFrame, event.target, event.time
	data.duration = metal:GetAttribute("FlightDuration") or 0.3
	data.trail:Clear()
	data.coreTrail:Clear()
	data.trail.Enabled, data.coreTrail.Enabled = true, true
	disconnect(data)
	burst(data.proxy, white, if data.heavy then 5 else 3, 0.16, 7)
	local now = workspace:GetServerTimeNow()
	if now - lastRelease > 0.07 then
		sound(
			data.proxy,
			"action_jump.mp3",
			if metal:GetAttribute("Volley") then 0.3 else 0.21,
			data.profile.soundPitch
		)
		lastRelease = now
		if data.actor == player then
			recoil = if metal:GetAttribute("Volley")
				then 0.24
				else if data.heavy then 0.19 else 0.08
		end
	end
end
function FX.target(source: BasePart?, status: string)
	targetSource, targetStatus = source, status
end
function FX.impact(event: any)
	if not event.hit or #folder:GetChildren() > 100 then
		return
	end
	local pos, normal = event.position, event.normal or Vector3.yAxis
	if (workspace.CurrentCamera.CFrame.Position - pos).Magnitude > 140 then
		return
	end
	local now = workspace:GetServerTimeNow()
	local combined = now - lastImpact < 0.11 and (pos - lastImpactPosition).Magnitude < 5
	if not combined then
		lastImpact, lastImpactPosition = now, pos
	end
	local anchor = cosmetic("Metal contact", Vector3.one * 0.04, white)
	anchor.Transparency, anchor.CFrame = 1, CFrame.lookAt(pos, pos + normal)
	local color = if event.disabled then white else Color3.fromRGB(137, 226, 250)
	burst(
		anchor,
		color,
		if combined then 2 else if event.heavy then 8 else 5,
		if combined then 0.18 else if event.wreck then 0.48 else if event.heavy then 0.35 else 0.25,
		if event.heavy then 18 else 12
	)
	if not combined then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Parent =
			color, if event.heavy then 7 else 4, 2, anchor
		TweenService:Create(light, TweenInfo.new(0.12), { Brightness = 0 }):Play()
		sound(
			anchor,
			"action_jump_land.mp3",
			if event.heavy then 0.36 else 0.2,
			if event.heavy then 0.66 else 1.25
		)
	end
	for i = 1, (if combined then 2 else if event.heavy then 9 else 5) do
		local angle = i * 2.399
		local direction = anchor.CFrame:VectorToWorldSpace(
			Vector3.new(math.cos(angle) * 0.7, math.sin(angle) * 0.7, -0.7)
		).Unit
		local shard = cosmetic(
			"Directional hot swarf",
			Vector3.new(0.03, 0.03, if event.heavy then 0.48 else 0.28),
			amber
		)
		shard.Material, shard.CFrame = Enum.Material.Neon, CFrame.lookAt(pos, pos + direction)
		local streak = trail(shard, 0.025, amber, 0.09)
		streak.Enabled = true
		TweenService
			:Create(shard, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = pos + direction * (if event.heavy then 3.4 else 2) - Vector3.yAxis * 0.5,
				Transparency = 1,
			})
			:Play()
		Debris:AddItem(shard, 0.42)
	end
	if event.heavy and not combined then
		local radius = if event.wreck then 3.6 else 2.2
		local origin = pos + normal * 0.07
		local cf = CFrame.lookAt(origin, origin + normal)
		for i = 1, 12 do
			local angle = i * math.pi / 6
			local v = cf:VectorToWorldSpace(Vector3.new(math.cos(angle), math.sin(angle), 0))
			local line = cosmetic(
				"Heavy contact compression",
				Vector3.new(0.045, 0.045, 0.5),
				Color3.fromRGB(79, 162, 201)
			)
			line.Material = Enum.Material.Neon
			line.CFrame = CFrame.lookAt(origin + v * 0.5, origin + v)
			TweenService:Create(
				line,
				TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Position = origin + v * radius, Transparency = 1 }
			):Play()
			Debris:AddItem(line, 0.26)
		end
	end
	if event.disabled then
		burst(anchor, Color3.fromRGB(159, 213, 237), 6, 0.25, 8)
		for i = 1, 3 do
			local chip = cosmetic(
				"Disabled component chip",
				Vector3.new(0.14, 0.09, 0.2),
				Color3.fromRGB(57, 73, 79)
			)
			chip.Material, chip.Position = Enum.Material.Metal, pos
			TweenService:Create(chip, TweenInfo.new(0.4), {
				CFrame = CFrame.new(pos + normal * 1.8 + Vector3.new(i - 2, -0.9, 0))
					* CFrame.Angles(i, i * 2, 1),
				Transparency = 1,
			}):Play()
			Debris:AddItem(chip, 0.45)
		end
	end
	if event.damage and event.damage > 0 then
		local gui = Instance.new("BillboardGui")
		gui.Size, gui.StudsOffset, gui.MaxDistance, gui.Parent =
			UDim2.fromOffset(120, 34), Vector3.new(0, 1.2, 0), 90, anchor
		local text = Instance.new("TextLabel")
		text.Size, text.BackgroundTransparency, text.Font, text.TextSize =
			UDim2.fromScale(1, 1), 1, Enum.Font.BuilderSansBold, if event.disabled then 20 else 23
		text.Text, text.TextColor3, text.TextStrokeTransparency, text.Parent =
			if event.disabled
				then tostring(event.damage) .. " / DISABLED"
				else tostring(event.damage),
			color,
			0.35,
			gui
		TweenService:Create(
			gui,
			TweenInfo.new(0.55),
			{ StudsOffset = Vector3.new(if combined then 0.6 else 0, 2.6, 0) }
		):Play()
		TweenService
			:Create(text, TweenInfo.new(0.55), { TextTransparency = 1, TextStrokeTransparency = 1 })
			:Play()
	end
	Debris:AddItem(anchor, 0.6)
end
function FX.event(event: any)
	if event.kind == "mechanical" then
		if (workspace.CurrentCamera.CFrame.Position - event.position).Magnitude > 100 then
			return
		end
		local count = if event.shutdown then 3 else 1
		for i = 1, count do
			task.delay((i - 1) * 0.18, function()
				if not folder.Parent then
					return
				end
				local p = cosmetic("Mechanical contact discharge", Vector3.one * 0.03, white)
				p.Transparency = 1
				p.Position = event.position + Vector3.new((i - 2) * 0.35, 0, 0)
				burst(
					p,
					if event.shutdown then Color3.fromRGB(85, 166, 211) else amber,
					if event.shutdown then 4 else 3,
					0.13,
					if event.shutdown then 4 else 2
				)
				Debris:AddItem(p, 0.35)
			end)
		end
		return
	end
	if event.kind == "impact" then
		FX.impact(event)
		return
	end
	local actor = event.actor
	if not actor or not actor:IsA("Player") then
		return
	end
	if event.kind == "volley" then
		charges[actor] = { start = event.time, finish = event.time + event.duration }
		local e = emitter(actor)
		if e then
			sound(e, "action_get_up.mp3", 0.24, 0.65)
		end
		return
	end
	local metal = event.metal
	if not metal or not metal:IsA("BasePart") then
		return
	end
	local data = track(metal, actor, event.tier)
	if not data then
		return
	end
	if event.kind == "launch" then
		launch(data, metal, event)
	elseif event.kind == "stored" then
		data.state = "stored"
		disconnect(data)
		burst(data.proxy, white, 3, 0.12, 2)
		sound(data.proxy, "volume_slider.ogg", 0.10, data.profile.soundPitch)
	elseif event.kind == "pull" then
		connect(data)
		burst(data.proxy, data.profile.color, 4, 0.13, 3)
		local e = emitter(actor)
		if e then
			sound(e, "action_get_up.mp3", 0.16, data.profile.soundPitch)
		end
	end
	if actor == player then
		energy = 1
	end
end
local function reconcile()
	local runtime = workspace:FindFirstChild("GravityFoundryV2Runtime")
	if not runtime then
		return
	end
	for _, metal in runtime:GetChildren() do
		if metal:IsA("BasePart") and metal.Name == "Loaded metal" then
			local owner = metal:GetAttribute("Owner")
			local actor = owner and Players:GetPlayerByUserId(owner)
			if actor then
				local data = track(metal, actor, metal:GetAttribute("EquipmentTier") or 1)
				if data and metal:GetAttribute("Launched") then
					launch(data, metal, {
						target = metal:GetAttribute("FlightTarget"),
						time = metal:GetAttribute("FlightAt"),
					})
				end
			end
		end
	end
end
RunService:BindToRenderStep(
	"MagneticPresentation",
	Enum.RenderPriority.Camera.Value + 2,
	function(dt)
		local cam, t = workspace.CurrentCamera, workspace:GetServerTimeNow()
		local fp = firstPerson()
		viewmodel()
		scanClock += dt
		if scanClock > 0.25 then
			scanClock = 0
			reconcile()
		end
		energy = math.max(0, energy - dt * Profiles.get(view.tier).recovery)
		recoil *= math.exp(-14 * dt)
		for actor, charge in charges do
			if t > charge.finish + 0.2 or not actor.Parent then
				charges[actor] = nil
			end
		end
		local charge = charges[player]
		local charging = charge ~= nil and t < charge.finish
		local active = math.max(
			energy,
			if player:GetAttribute("V2PullActive")
				then 0.65
				else if targetSource and targetStatus == "READY" then 0.08 else 0,
			if charging
				then 0.6 + 0.4 * math.clamp(
					(t - charge.start) / (charge.finish - charge.start),
					0,
					1
				)
				else 0
		)
		local profile = Profiles.get(view.tier)
		local cf = cam.CFrame
			* CFrame.new(
				0.96,
				-1.05 + active * 0.12,
				-1.9 + recoil - (if charging then 0.07 else 0)
			)
			* CFrame.Angles(
				math.rad(65) - active * 0.08 - recoil * 0.25,
				math.rad(-12),
				math.rad(-12)
			)
		for _, v in view.pieces do
			local p = v.part
			p.LocalTransparencyModifier = if fp then 0 else 1
			p.CFrame = cf
				* v.offset
				* (
					if p:GetAttribute("Mechanism")
						then CFrame.new(
							0,
							(p:GetAttribute("Stroke") or 0.06) * active * profile.stroke,
							0
						)
						else CFrame.identity
				)
			if p:GetAttribute("Coil") or p.Name:lower():find("inlay") then
				p.Color = v.color:Lerp(profile.color, active * 0.8)
				p.Material = if active > 0.25 then Enum.Material.Neon else v.material
			end
		end
		if view.light then
			view.light.Brightness = if fp then active * 1.5 else 0
		end
		if
			targetSource
			and targetSource.Parent
			and targetStatus ~= "UNAVAILABLE"
			and not player:GetAttribute("V2ForgeOpen")
		then
			if not acquisition then
				local p = cosmetic("Acquisition pole", Vector3.one * 0.02, white)
				p.Transparency = 1
				local a, b = Instance.new("Attachment"), Instance.new("Attachment")
				a.Parent, b.Parent = p, p
				acquisition =
					{ part = p, a = a, b = b, line = filament(a, b, profile.color, 0.012) }
			end
			local e = emitter(player)
			local pos = targetSource.Position
			local direction = if e and (e.Position - pos).Magnitude > 0.01
				then (e.Position - pos).Unit
				else Vector3.yAxis
			acquisition.part.Position = pos
			acquisition.a.Position, acquisition.b.Position = direction * 0.65, direction * 0.18
			acquisition.line.Color =
				ColorSequence.new(if targetStatus == "READY" then profile.color else amber)
			acquisition.line.Enabled = targetStatus == "READY"
		else
			if acquisition then
				acquisition.line.Enabled = false
			end
		end
		for metal, data in tracked do
			local c = data.actor.Character
			local root = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
			local h = c and c:FindFirstChildOfClass("Humanoid")
			if not metal.Parent or not root or c ~= data.character or not h or h.Health <= 0 then
				disconnect(data)
				-- Retain the final trail samples briefly, without keeping a metal ghost.
				data.proxy.Transparency = 1
				for _, v in data.proxy:GetChildren() do
					if v:IsA("BasePart") then
						v.Transparency = 1
					end
				end
				for _, p in data.motes do
					p.Transparency = 1
				end
				for _, b in data.bands do
					b.Enabled = false
				end
				data.trail.Enabled, data.coreTrail.Enabled = false, false
				Debris:AddItem(data.proxy, data.profile.trailLife)
				tracked[metal] = nil
			else
				Body.hide(metal, 1)
				local slot = (metal:GetAttribute("RailSlot") :: number?) or 1
				local extent = math.max(data.proxy.Size.X, data.proxy.Size.Y, data.proxy.Size.Z) / 2
				local destination = root.CFrame * Motion.rail(data.tier, slot, t, data.proxy.Size)
				if fp and data.actor == player then
					local row = math.floor((slot - 1) / 2)
					local depth = 7 + extent * 0.9 + row * 0.8
					local lanes = {
						Vector2.new(-0.39, -0.23),
						Vector2.new(-0.73, 0.08),
						Vector2.new(0.73, 0.08),
						Vector2.new(0.38, 0.35),
					}
					local lane = lanes[slot] or Vector2.new(0.8, 0.35)
					local aspect = cam.ViewportSize.X / math.max(cam.ViewportSize.Y, 1)
					local halfY = math.tan(math.rad(cam.FieldOfView / 2)) * depth
					destination = cam.CFrame
						* CFrame.new(
							lane.X * halfY * aspect,
							lane.Y * halfY + math.sin(t * 2 + slot) * 0.025,
							-depth
						)
						* CFrame.Angles(0.1, math.sin(t * 0.7) * 0.06, 0.08)
				end
				local ownCharge = charges[data.actor]
				local isCharging = ownCharge ~= nil and t < ownCharge.finish
				if isCharging then
					destination *= CFrame.new(math.sin(t * 70 + slot) * 0.018, 0, -0.18) * CFrame.Angles(
						0,
						0,
						math.sin(t * 55 + slot) * 0.018
					)
				end
				local pulling = t - data.start
					< ((metal:GetAttribute("PullDuration") :: number?) or Motion.pullTime)
				if data.state == "launch" then
					data.proxy.CFrame = Motion.flight(
						data.launchOrigin,
						data.destination,
						t - data.launchAt,
						data.duration,
						data.heavy,
						metal:GetAttribute("FlightReleaseDelay") :: number?
					)
				elseif pulling then
					local e = emitter(data.actor)
					data.proxy.CFrame = Motion.pull(
						data.origin,
						destination,
						if e then e.Position else root.Position,
						t - data.start,
						metal:GetAttribute("PullDuration") :: number?
					)
				else
					data.proxy.CFrame = data.proxy.CFrame:Lerp(destination, 1 - math.exp(-18 * dt))
				end
				Body.move(data.proxy, data.proxy.CFrame)
				if (pulling or isCharging) and data.state ~= "launch" then
					connect(data)
					local e = emitter(data.actor)
					local link = data.connection
					link.anchor.Position = if e then e.Position else root.Position
					local fade = if isCharging
						then 1
						else math.clamp(
							(
								((metal:GetAttribute("PullDuration") :: number?) or Motion.pullTime)
								- (t - data.start)
							) / 0.13,
							0,
							1
						)
					for i, b in link.beads do
						local u = (t * data.profile.pulseSpeed + i / #link.beads) % 1
						b.Position = cubic(link.lines[1], if isCharging then 1 - u else u)
						b.Transparency = 1 - fade * math.sin(u * math.pi) * 0.9
					end
					for _, line in link.lines do
						line.Transparency = NumberSequence.new(1 - fade * 0.5)
					end
				else
					disconnect(data)
				end
				for i, p in data.motes do
					local u = (t * 0.55 + i * 0.5) % 1
					p.Position = data.proxy.CFrame:PointToWorldSpace(
						Vector3.new(
							(if i == 1 then -1 else 1) * (data.proxy.Size.X / 2 + 0.07),
							(u - 0.5) * data.proxy.Size.Y * 0.7,
							data.proxy.Size.Z / 2 + 0.07
						)
					)
					p.Transparency = if data.state == "launch"
						then 1
						else 0.25 + 0.55 * math.abs(math.sin(t * 1.8 + i))
				end
				for _, b in data.bands do
					b.Enabled = data.state ~= "launch"
					b.Width0 = if isCharging then 0.035 else if slot == 1 then 0.018 else 0.012
				end
			end
		end
	end
)
return FX

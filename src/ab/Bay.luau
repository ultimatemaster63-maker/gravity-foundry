--!strict
local Cycle = require(script.Parent.Cycle)
local Bay = {}
local V = Vector3.new
local steel, copper, jade, cream =
	Color3.fromRGB(40, 54, 59),
	Color3.fromRGB(183, 115, 66),
	Color3.fromRGB(131, 231, 207),
	Color3.fromRGB(215, 211, 199)
local amber = Color3.fromRGB(255, 171, 52)
function Bay.build(world: Folder, s: Cycle.State)
	local function part(name: string, size: Vector3, cf: CFrame, color: Color3): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
		p.Anchored, p.Material, p.Parent = true, Enum.Material.Metal, world
		return p
	end
	local function node(p: Part, key: string)
		p:SetAttribute("NodeKey", key)
		p:SetAttribute("MetalClass", "Light")
		if key ~= "stock" then
			p:SetAttribute("Component", key)
		end
		return p
	end
	part("Deck", V(36, 1, 38), CFrame.new(0, -0.5, 4), Color3.fromRGB(94, 107, 108))
	part("Bulkhead", V(36, 16, 1), CFrame.new(0, 8, -15), steel)
	part("Rear wall", V(36, 16, 1), CFrame.new(0, 8, 23), steel)
	for _, d in { -1, 1 } do
		part("Side wall", V(1, 16, 38), CFrame.new(d * 18, 8, 4), steel)
		part("Lane stripe", V(0.16, 0.03, 23), CFrame.new(d * 5, 0.015, 5), amber).CanCollide =
			false
		part("Guide", V(0.65, 14, 0.8), CFrame.new(d * 5, 7, -6), cream)
		part("Hopper", V(3, 2.5, 2.5), CFrame.new(d * 7, 1.25, 0), steel)
		part("Feed lip", V(3.2, 0.25, 2.7), CFrame.new(d * 7, 2.625, 0), copper)
		node(part("Steel billet", V(2, 1, 1), CFrame.new(d * 7, 3.25, 0), cream), "stock")
	end
	part("Service sill", V(11, 1.6, 1), CFrame.new(0, 0.8, -2.5), steel)
	part("Hoist", V(11, 1, 2), CFrame.new(0, 14, -6), steel)
	local lamp = part("Work light", V(9, 0.2, 0.6), CFrame.new(0, 13.4, -5.2), cream)
	lamp.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Parent = 24, 2, lamp
	part("Recovery cradle", V(5, 2.4, 3), CFrame.new(0, 1.2, -9), steel)
	for _, d in { -1, 1 } do
		part("Cradle cheek", V(0.4, 1.4, 2), CFrame.new(d * 1.7, 3.1, -9), copper)
	end
	local core = node(part("Drive assembly", V(2.9, 2, 2), CFrame.new(0, 3.4, -9), jade), "core")
	core.Shape = Enum.PartType.Cylinder
	core:SetAttribute("ExtractionLocked", true)
	local moving: Model
	local release: Part
	local pad: Part
	local weight: Part? = nil
	local jaw: Part? = nil
	if s.mode == "A" then
		-- Inspection Sentry geometry from V2 Main, minus combat and status billboard.
		local enemyOrigin = V(0, 5, -6)
		local enemy = Instance.new("Model")
		enemy.Name = "Inspection Sentry"
		enemy.Parent = world
		local function enemyPart(
			name: string,
			size: Vector3,
			offset: Vector3,
			color: Color3,
			shape: Enum.PartType?
		): Part
			local p = part(name, size, CFrame.new(enemyOrigin + offset), color)
			p.CanCollide = false
			p.Shape = shape or Enum.PartType.Block
			p.Parent = enemy
			return p
		end
		local hull = enemyPart(
			"Sentry hull",
			Vector3.new(3.5, 2.5, 2.8),
			Vector3.zero,
			steel,
			Enum.PartType.Ball
		)
		enemy.PrimaryPart = hull
		local eye =
			enemyPart("Sentry optic", Vector3.new(1.8, 0.6, 0.2), Vector3.new(0, 0.2, 1.35), jade)
		eye.Material = Enum.Material.Neon
		for _, side in { -1, 1 } do
			enemyPart(
				"Laminated shoulder",
				Vector3.new(1, 2.5, 2),
				Vector3.new(side * 2.4, 0, 0),
				copper,
				Enum.PartType.Cylinder
			)
			enemyPart("Cast jaw", Vector3.new(0.6, 3, 1), Vector3.new(side * 2, -1, 1.5), cream)
			enemyPart("Lower strut", Vector3.new(0.4, 2, 0.4), Vector3.new(side * 1, -2, 0), steel)
		end
		-- Faceted protective castings, service cheeks and rear cooling stack.
		for _, side in { -1, 1 } do
			local hood = Instance.new("WedgePart")
			hood.Name = "Sentry sloped sensor armour"
			hood.Size = Vector3.new(1.6, 1.3, 2.8)
			hood.CFrame = CFrame.new(enemyOrigin + Vector3.new(side * 1.1, 0.95, -0.1))
				* CFrame.Angles(0, 0, side * 0.20)
			hood.Anchored, hood.CanCollide, hood.CanTouch = true, false, false
			hood.Color, hood.Material = steel, Enum.Material.Metal
			hood.Parent = enemy
			enemyPart(
				"Sentry ceramic service cheek",
				Vector3.new(0.45, 1.2, 0.8),
				Vector3.new(side * 1.65, -0.3, 1.1),
				cream
			)
			enemyPart(
				"Sentry bearing cap",
				Vector3.new(0.16, 1.25, 1.25),
				Vector3.new(side * 2.85, 0, 0),
				copper,
				Enum.PartType.Cylinder
			)
		end
		for i = 1, 4 do
			enemyPart(
				"Sentry rear cooling fin",
				Vector3.new(0.16, 1.5, 0.7),
				Vector3.new(-0.75 + i * 0.3, 0, -1.45),
				steel
			)
		end
		-- Industrial sensor crown and stabiliser arms articulate as part of the body.
		enemyPart("Sensor crown", Vector3.new(2.4, 0.45, 1.4), Vector3.new(0, 1.7, 0.2), steel)
		enemyPart(
			"Crown ceramic cap",
			Vector3.new(1.7, 0.18, 1.1),
			Vector3.new(0, 1.98, 0.2),
			cream
		)
		for _, side in { -1, 1 } do
			enemyPart(
				"Sensor side bearing",
				Vector3.new(0.4, 0.9, 0.9),
				Vector3.new(side * 1.65, 0.65, 1.15),
				copper,
				Enum.PartType.Cylinder
			)
			enemyPart(
				"Stabiliser outrigger",
				Vector3.new(1.8, 0.45, 0.7),
				Vector3.new(side * 3.3, -1.3, -0.1),
				steel
			)
			enemyPart(
				"Stabiliser shoe",
				Vector3.new(0.8, 0.35, 1.5),
				Vector3.new(side * 4, -1.6, 0),
				cream
			)
			enemyPart(
				"Field coil housing",
				Vector3.new(0.35, 1.4, 1.4),
				Vector3.new(side * 2.9, 0, 0),
				steel,
				Enum.PartType.Cylinder
			)
			enemyPart(
				"Field coil copper ring",
				Vector3.new(0.18, 1.05, 1.05),
				Vector3.new(side * 3.1, 0, 0),
				copper,
				Enum.PartType.Cylinder
			)
		end
		moving = enemy
		local bridge = enemyPart("Jaw bridge", V(4, 1.65, 0.5), V(0, -1.65, 1.5), steel)
		bridge.Parent = world
		jaw = bridge
		release =
			node(enemyPart("Jaw regulator", V(1.7, 1.1, 0.6), V(0, -1.65, 2), copper), "release")
		pad = eye
		pad.Size = V(2, 0.85, 0.35)
	else
		moving = Instance.new("Model")
		moving.Name, moving.Parent = "Counterbalanced shutter", world
		local panel = part("Shutter", V(9.4, 6, 0.5), CFrame.new(0, 4, -6), steel)
		panel.Parent, moving.PrimaryPart = moving, panel
		for i = 1, 6 do
			part(
				"Interlocking slat",
				V(9.2, 0.91, 0.2),
				CFrame.new(0, 0.5 + i, -5.65),
				if i == 1 then copper else Color3.fromRGB(82, 99, 105)
			).Parent =
				moving
		end
		part("Brake shoe", V(2, 2, 0.9), CFrame.new(-5, 4, -5.2), steel)
		release =
			node(part("Brake pin", V(1.5, 1.3, 0.8), CFrame.new(-5, 4, -4.4), copper), "release")
		part("Rocker axle", V(2, 2, 0.9), CFrame.new(5, 4, -5.2), steel)
		pad = part("Lift rocker", V(1.6, 1.6, 0.45), CFrame.new(5, 4, -4.4), amber)
		weight = part("Counterweight", V(1.4, 2, 1.4), CFrame.new(6.3, 11, -6), copper)
		part("Chain return", V(0.18, 13, 0.18), CFrame.new(6.3, 7, -6), steel)
		part("Pulley block", V(2, 1, 1), CFrame.new(6, 14, -6), copper)
	end
	for _, p in moving:GetChildren() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	local base = moving:GetPivot()
	local function update(t: number, dt: number)
		local ready = Cycle.step(s, t, dt)
		core:SetAttribute("ExtractionLocked", not ready)
		local up = Cycle.open(s, t)
		if jaw then
			release:SetAttribute("ExtractionLocked", s.lift > 0 or up)
		end
		local lift = s.lift ^ 2 * (3 - 2 * s.lift)
		local scan = if s.mode == "A" then 0.55 * math.sin(t * 1.6) * (1 - lift) else 0
		local rise = if jaw and s.released then 1.5 else 6
		moving:PivotTo(base + V(scan, rise * lift, 0))
		if jaw then
			jaw.Position = V(scan, 3.35 + (if s.released then -2.45 else 6) * lift, -4.5)
		end
		if weight then
			weight.Position = V(6.3, 11 - 6 * lift, -6)
			pad.CFrame = CFrame.new(5, 4, -4.4) * CFrame.Angles((0.5 - lift) * 0.8, 0, 0)
		end
		pad.Color = if s.released then steel elseif up then jade else amber
	end
	return { update = update, pad = pad, release = release, core = core }
end
return Bay

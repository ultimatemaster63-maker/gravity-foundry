--!strict
local World = {}
function World.build(): any
	local world = Instance.new("Folder")
	world.Name = "GravityFoundryV2Runtime"
	world.Parent = workspace
	local steel, copper = Color3.fromRGB(40, 54, 59), Color3.fromRGB(151, 112, 78)
	local function part(
		name: string,
		size: Vector3,
		cf: CFrame,
		color: Color3,
		material: Enum.Material?
	): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
		p.Material = material or Enum.Material.Metal
		p.Anchored = true
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = world
		return p
	end
	part(
		"Quay",
		Vector3.new(72, 3, 80),
		CFrame.new(0, -2, -18),
		Color3.fromRGB(96, 99, 93),
		Enum.Material.Concrete
	)
	part(
		"Coastal water",
		Vector3.new(500, 1, 500),
		CFrame.new(0, -5, 0),
		Color3.fromRGB(54, 91, 99),
		Enum.Material.Glass
	)
	for _, x in { -34, 34 } do
		part("Dock edge", Vector3.new(1, 1, 80), CFrame.new(x, 0, -18), steel)
		for z = -50, 10, 12 do
			part("Bollard", Vector3.new(1.5, 2, 1.5), CFrame.new(x, 0.5, z), copper).Shape =
				Enum.PartType.Cylinder
		end
	end
	for _, x in { -25, 25 } do
		part("Crane leg", Vector3.new(2, 25, 3), CFrame.new(x, 12, -28), steel)
	end
	part(
		"Lifting gantry",
		Vector3.new(54, 3, 4),
		CFrame.new(0, 25, -28),
		Color3.fromRGB(186, 96, 60)
	)
	part("Hoist cable", Vector3.new(0.2, 10, 0.2), CFrame.new(-12, 18, -28), steel)
	for i = 0, 9 do
		local angle = math.rad(45 + i * 27)
		part(
			"Open lifting jaw",
			Vector3.new(1, 2, 1),
			CFrame.new(-12 + math.cos(angle) * 3, 10 + math.sin(angle) * 3, -28)
				* CFrame.Angles(0, 0, angle),
			copper
		)
	end
	for z = -46, 12, 8 do
		part(
			"Maintenance route",
			Vector3.new(0.5, 0.05, 3),
			CFrame.new(0, -0.45, z),
			Color3.fromRGB(186, 96, 60)
		)
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Maintenance bay"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = CFrame.new(0, 0, 14)
	spawn.Anchored, spawn.Neutral = true, true
	spawn.Transparency = 1
	spawn.Parent = world
	local deposits = {}
	for i, pos in ipairs({
		Vector3.new(-7, 1.3, 5),
		Vector3.new(7, 1.3, 5),
		Vector3.new(-12, 1.3, -8),
	}) do
		if i == 1 then
			-- A damaged quay winch with one exposed drive coupling still fitted.
			part("Winch gearbox", Vector3.new(5, 3, 3), CFrame.new(pos.X, 1.5, pos.Z), steel)
			part(
				"Winch mounting feet",
				Vector3.new(6, 0.5, 4),
				CFrame.new(pos.X, 0.25, pos.Z),
				copper
			)
			part(
				"Broken winch pipe",
				Vector3.new(0.5, 3, 0.5),
				CFrame.new(pos.X - 2.4, 2.7, pos.Z),
				copper
			)
			part(
				"Open coupling socket",
				Vector3.new(1.8, 0.4, 1.8),
				CFrame.new(pos.X, 3.2, pos.Z),
				Color3.fromRGB(18, 24, 26),
				Enum.Material.Slate
			)
			local component = part(
				"Exposed drive coupling",
				Vector3.new(1.2, 1.4, 1.2),
				CFrame.new(pos.X, 4.05, pos.Z),
				copper,
				Enum.Material.CorrodedMetal
			)
			component.Shape = Enum.PartType.Cylinder
			component:SetAttribute("OneShotSource", true)
			component:SetAttribute("Deposit", true)
			table.insert(deposits, component)
		else
			part(
				"Industrial stock rack",
				Vector3.new(7, 2, 5),
				CFrame.new(pos - Vector3.new(0, 1, 0)),
				steel,
				Enum.Material.Slate
			)
			local p = part(
				(if i == 2 then "Spare steel panel " else "Broken pipe section ") .. i,
				Vector3.new(3, 1.2, 2),
				CFrame.new(pos) * CFrame.Angles(0.2, i * 0.6, 0.15),
				copper,
				Enum.Material.CorrodedMetal
			)
			p.Shape = if i == 3 then Enum.PartType.Cylinder else Enum.PartType.Block
			p:SetAttribute("Deposit", true)
			table.insert(deposits, p)
		end
	end
	-- A compact stock outlet beside the existing separator supplies combat
	-- ammunition independently of upgrade currency and unique components.
	part("Recycling stock tray", Vector3.new(3, 0.4, 3.6), CFrame.new(7, 0.15, -14), steel)
	for z = -15, -13, 1 do
		local roller =
			part("Stock feed roller", Vector3.new(2.7, 0.3, 0.3), CFrame.new(7, 0.5, z), copper)
		roller.Shape, roller.CanQuery, roller.CanCollide = Enum.PartType.Cylinder, false, false
	end
	local supply = part(
		"Recycling scrap outlet",
		Vector3.new(1.6, 0.65, 1.2),
		CFrame.new(7, 1, -14),
		copper,
		Enum.Material.CorrodedMetal
	)
	supply:SetAttribute("CombatSupply", true)
	supply:SetAttribute("RefillFrom", Vector3.new(7, 1.3, -15.5))
	supply.CanCollide = false
	local target = part("Impact target", Vector3.new(8, 7, 1), CFrame.new(0, 4, -23), steel)
	local targetCore = part(
		"Target core",
		Vector3.new(3, 3, 0.15),
		CFrame.new(0, 4, -22.4),
		Color3.fromRGB(215, 165, 75)
	)
	part("Target stand", Vector3.new(2, 3, 2), CFrame.new(0, 1, -23), steel)
	local light = game:GetService("Lighting")
	light.ClockTime, light.Brightness = 14, 2
	light.Ambient = Color3.fromRGB(115, 122, 124)

	require(script.Parent.Dressing).build(part)
	return {
		world = world,
		part = part,
		deposits = deposits,
		supply = supply,
		target = target,
		targetCore = targetCore,
		spawn = spawn,
	}
end
return World

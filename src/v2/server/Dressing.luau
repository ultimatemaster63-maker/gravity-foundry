--!strict
local Dressing = {}
function Dressing.build(part: any)
	local steel = Color3.fromRGB(40, 54, 59)
	local ceramic = Color3.fromRGB(176, 181, 174)
	local copper = Color3.fromRGB(151, 112, 78)
	local orange = Color3.fromRGB(186, 96, 60)
	local function decor(
		name: string,
		size: Vector3,
		cf: CFrame,
		color: Color3,
		material: Enum.Material?
	): Part
		local p = part(name, size, cf, color, material)
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p:SetAttribute("CameraFade", true)
		return p
	end
	for x = -28, 28, 8 do
		for z = -12, 18, 8 do
			decor(
				"Service slab",
				Vector3.new(7.8, 0.12, 7.8),
				CFrame.new(x, -0.39, z),
				ceramic,
				Enum.Material.Concrete
			)
		end
	end
	for x = -30, -10, 5 do
		part("Maintenance wall panel", Vector3.new(4.8, 9, 0.5), CFrame.new(x, 4, 20), ceramic)
		decor("Panel stiffener", Vector3.new(0.25, 8.5, 0.3), CFrame.new(x, 4, 19.65), steel)
	end
	for _, x in { -31, -9 } do
		part("Bay upright", Vector3.new(0.8, 12, 0.8), CFrame.new(x, 5.5, 20), steel)
	end
	part("Bay service header", Vector3.new(23, 1.4, 1.2), CFrame.new(-20, 11.3, 20), steel)
	for i = 0, 7 do
		decor(
			"Header copper conduit",
			Vector3.new(2.6, 0.15, 0.3),
			CFrame.new(-29 + i * 2.8, 11.4, 19.3),
			copper
		)
	end
	for z = 2, 17, 1.2 do
		decor("Drain grate", Vector3.new(4, 0.08, 0.18), CFrame.new(-25, -0.24, z), steel)
	end
	for _, x in { -27, -23 } do
		decor("Drain sill", Vector3.new(0.15, 0.1, 17), CFrame.new(x, -0.25, 9.5), steel)
	end
	for _, x in { -32, 32 } do
		local p = part(
			"Pressure reservoir",
			Vector3.new(6, 5, 4),
			CFrame.new(x, 3, -13) * CFrame.Angles(0, 0, math.pi / 2),
			steel
		)
		p.Shape = Enum.PartType.Cylinder
		for y = 1, 5, 2 do
			decor(
				"Reservoir reinforcing hoop",
				Vector3.new(0.3, 5.2, 5.2),
				CFrame.new(x, y, -13) * CFrame.Angles(0, 0, math.pi / 2),
				copper
			).Shape =
				Enum.PartType.Cylinder
		end
		decor("Service pipe", Vector3.new(0.4, 6, 0.4), CFrame.new(x - 3, 2, -13), copper)
	end
	for _, side in { -1, 1 } do
		part("Gantry heel", Vector3.new(5, 1, 6), CFrame.new(side * 25, 0, -28), steel)
		decor(
			"Crane diagonal brace",
			Vector3.new(0.5, 7, 0.5),
			CFrame.new(side * 23, 21, -28) * CFrame.Angles(0, 0, -side * 0.7),
			copper
		)
	end
	local pulley = decor("Hoist drive", Vector3.new(2, 4, 4), CFrame.new(-12, 25, -28), copper)
	pulley.Shape = Enum.PartType.Cylinder
	for i = 1, 5 do
		decor(
			"Counterweight stack",
			Vector3.new(6, 1.1, 4),
			CFrame.new(23, 18 + i * 1.15, -28),
			steel
		)
	end
	for _, x in { -23, -8, 29 } do
		local p = part(
			"Cast cover barrier",
			Vector3.new(7, 3.5, 2),
			CFrame.new(x, 1.25, -25),
			steel,
			Enum.Material.Concrete
		)
		decor(
			"Cover safety cap",
			Vector3.new(7.2, 0.25, 2.2),
			p.CFrame * CFrame.new(0, 1.9, 0),
			orange
		)
	end
	for x = 7, 25, 3 do
		decor(
			"Combat boundary dash",
			Vector3.new(1.4, 0.04, 0.5),
			CFrame.new(x, -0.43, -16),
			orange
		)
	end
	local sign =
		part("Bay identification", Vector3.new(10, 2, 0.3), CFrame.new(-19, 8.5, 19.5), steel)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(600, 120)
	gui.Parent = sign
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.BuilderSansBold
	text.TextSize = 50
	text.TextColor3 = Color3.fromRGB(215, 211, 199)
	text.Text = "BQ / 01   MAINTENANCE"
	text.Parent = gui
	-- A fabricated service canopy frames the Forge without closing its approach.
	for _, x in { -31, -9 } do
		part("Canopy front column", Vector3.new(0.7, 11, 0.7), CFrame.new(x, 5, 4), steel)
		for _, z in { 4, 20 } do
			local foot = decor(
				"Cast column shoe",
				Vector3.new(1.6, 0.5, 1.6),
				CFrame.new(x, -0.15, z),
				orange
			)
			foot.Material = Enum.Material.DiamondPlate
		end
	end
	for _, z in { 4, 12, 20 } do
		for _, side in { -1, 1 } do
			local pitch = side * math.rad(12)
			decor(
				"Pitched canopy rib",
				Vector3.new(11.7, 0.5, 0.65),
				CFrame.new(-20 + side * 5.7, 12, z) * CFrame.Angles(0, 0, -pitch),
				steel
			)
		end
	end
	for _, side in { -1, 1 } do
		decor(
			"Folded canopy skin",
			Vector3.new(11.8, 0.2, 17),
			CFrame.new(-20 + side * 5.7, 12.25, 12) * CFrame.Angles(0, 0, -side * math.rad(12)),
			ceramic
		)
	end
	decor("Copper ridge flashing", Vector3.new(0.8, 0.3, 17.4), CFrame.new(-20, 13.5, 12), copper)
	local function pipe(a: Vector3, b: Vector3)
		decor(
			"Insulated coolant run",
			Vector3.new((b - a).Magnitude, 0.55, 0.55),
			CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0),
			copper
		).Shape =
			Enum.PartType.Cylinder
		decor("Cast pipe elbow", Vector3.new(0.7, 0.7, 0.7), CFrame.new(b), steel).Shape =
			Enum.PartType.Ball
	end
	pipe(Vector3.new(-29, 1, 18.8), Vector3.new(-29, 7, 18.8))
	pipe(Vector3.new(-29, 7, 18.8), Vector3.new(-12, 7, 18.8))
	pipe(Vector3.new(-12, 7, 18.8), Vector3.new(-12, 2, 18.8))
	-- The damaged winch uses exposed bearings and a broken feed line to explain
	-- the removable coupling. Decorative pieces do not obstruct aiming.
	for _, side in { -1, 1 } do
		local bearing = decor(
			"Winch bearing",
			Vector3.new(0.4, 2, 2),
			CFrame.new(-7 + side * 1.35, 3.9, 5),
			steel
		)
		bearing.Shape = Enum.PartType.Cylinder
		decor(
			"Bearing collar",
			Vector3.new(0.2, 1.55, 1.55),
			CFrame.new(-7 + side * 1.58, 3.9, 5),
			copper
		).Shape =
			Enum.PartType.Cylinder
	end
	for _, z in { 4.2, 5.8 } do
		decor("Winch base rail", Vector3.new(5.4, 0.2, 0.25), CFrame.new(-7, 0.65, z), copper)
	end
	pipe(Vector3.new(-9.8, 2.6, 5), Vector3.new(-10.8, 2.6, 5))
	pipe(Vector3.new(-10.8, 2.6, 5), Vector3.new(-10.8, 1.3, 4.3))
	local face = decor(
		"Winch service plate",
		Vector3.new(2.2, 1.15, 0.12),
		CFrame.new(-7, 1.8, 6.57),
		ceramic
	)
	face.Material = Enum.Material.DiamondPlate
	for _, x in { -7.8, -6.2 } do
		decor(
			"Service plate latch",
			Vector3.new(0.25, 0.55, 0.18),
			CFrame.new(x, 1.8, 6.66),
			copper
		)
	end
	-- Arrival gateway sits behind spawn and leaves the centre of the yard open.
	for _, x in { -7, 7 } do
		decor("Arrival portal upright", Vector3.new(0.8, 13, 0.8), CFrame.new(x, 6, 20), steel)
		decor("Arrival portal foot", Vector3.new(2.2, 0.45, 2), CFrame.new(x, -0.2, 20), copper)
	end
	decor("Arrival portal header", Vector3.new(14.8, 1.1, 1.2), CFrame.new(0, 12.2, 20), steel)
	decor("Arrival portal crown", Vector3.new(9, 0.22, 1.35), CFrame.new(0, 12.85, 20), orange)
	for _, x in { -4, 4 } do
		local guide = decor(
			"Arrival guide light",
			Vector3.new(2, 0.12, 0.3),
			CFrame.new(x, 11.5, 19.3),
			ceramic,
			Enum.Material.Neon
		)
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness = Color3.fromRGB(203, 220, 204), 12, 0.5
		lamp.Parent = guide
	end
	-- The scrap bed sits within an open-sided damaged freight cradle.
	local cradle = CFrame.new(7, 0, 5)
	for _, x in { -4.8, 4.8 } do
		decor(
			"Freight cradle upright",
			Vector3.new(0.5, 8, 0.7),
			cradle * CFrame.new(x, 3.5, -3.2),
			steel
		)
		decor(
			"Freight cradle foot",
			Vector3.new(1.8, 0.4, 1.6),
			cradle * CFrame.new(x, -0.15, -3.2),
			copper
		)
	end
	decor(
		"Freight cradle beam",
		Vector3.new(10, 0.65, 0.8),
		cradle * CFrame.new(0, 7.6, -3.2),
		orange
	)
	for _, x in { -3.2, 3.2 } do
		decor(
			"Freight broken retaining arm",
			Vector3.new(0.4, 2.4, 0.4),
			cradle * CFrame.new(x, 3.5, -2.8) * CFrame.Angles(0, 0, math.rad(x * 4)),
			copper
		)
	end
	-- High pipe bridge marks the transition toward the combat gantry.
	for _, x in { -30, 30 } do
		decor("Transit bridge upright", Vector3.new(0.7, 12, 0.8), CFrame.new(x, 5.5, -17), steel)
		decor("Transit bridge base", Vector3.new(2, 0.45, 2), CFrame.new(x, -0.15, -17), copper)
	end
	decor("Transit bridge header", Vector3.new(60.7, 0.8, 1), CFrame.new(0, 11.2, -17), steel)
	pipe(Vector3.new(-30, 10.1, -17), Vector3.new(30, 10.1, -17))
	for _, x in { -12, 0, 12 } do
		decor("Transit pipe hanger", Vector3.new(0.25, 1.2, 0.4), CFrame.new(x, 10.6, -17), copper)
	end
	-- Ferrite is set into a processing station with an open front for targeting.
	for _, x in { 8, 16 } do
		decor("Ferrite separator post", Vector3.new(0.5, 5.8, 0.7), CFrame.new(x, 2.4, -8), steel)
	end
	decor("Ferrite separator beam", Vector3.new(8.5, 0.7, 0.8), CFrame.new(12, 5.1, -8), orange)
	for _, x in { 9, 12, 15 } do
		decor(
			"Separator feed tooth",
			Vector3.new(0.35, 1.2, 0.35),
			CFrame.new(x, 4.2, -7.8),
			copper
		)
	end
	-- Repair bay details are positioned relative to the existing forge bench.
	local bench = CFrame.new(-19, 1.4, 9)
	local function bay(
		name: string,
		size: Vector3,
		offset: CFrame,
		color: Color3,
		material: Enum.Material?
	): Part
		return decor(name, size, bench * offset, color, material)
	end
	-- A raised rear service deck and rail frame the bench while leaving its front open.
	bay(
		"Rear service platform",
		Vector3.new(16, 0.35, 2.5),
		CFrame.new(0, 5.8, 9),
		steel,
		Enum.Material.DiamondPlate
	)
	for _, x in { -7, 0, 7 } do
		bay("Platform rail post", Vector3.new(0.2, 2, 0.2), CFrame.new(x, 6.9, 7.8), copper)
	end
	bay("Platform handrail", Vector3.new(14.2, 0.2, 0.2), CFrame.new(0, 7.9, 7.8), steel)
	for _, x in { -7, 7 } do
		bay(
			"Platform diagonal bracket",
			Vector3.new(0.35, 4, 0.35),
			CFrame.new(x, 4.1, 8.5) * CFrame.Angles(math.rad(25), 0, 0),
			steel
		)
	end
	-- A broken compressor and open service panel suggest an interrupted repair.
	local compressor = bay(
		"Abandoned compressor",
		Vector3.new(2.4, 3, 2.4),
		CFrame.new(8, 0.4, 7),
		steel,
		Enum.Material.CorrodedMetal
	)
	compressor.Shape = Enum.PartType.Cylinder
	bay("Compressor base", Vector3.new(3, 0.3, 2.8), CFrame.new(8, -0.9, 7), copper)
	bay(
		"Open service panel",
		Vector3.new(2.1, 1.5, 0.15),
		CFrame.new(6.1, 0.5, 6.6) * CFrame.Angles(0, math.rad(35), math.rad(12)),
		orange,
		Enum.Material.CorrodedMetal
	)
	for _, y in { -0.1, 0.3, 0.7, 1.1 } do
		bay("Compressor cooling fin", Vector3.new(2.7, 0.12, 0.35), CFrame.new(8, y, 5.75), copper)
	end
	pipe(Vector3.new(-27, 7.8, 18.5), Vector3.new(-27, 9.5, 18.5))
	pipe(Vector3.new(-27, 9.5, 18.5), Vector3.new(-13, 9.5, 18.5))
	for _, x in { -25, -20, -15 } do
		decor("Overhead bus bracket", Vector3.new(0.25, 1, 1), CFrame.new(x, 9.6, 19), steel)
	end
	-- Compact separator behind the three existing Ferrite seams. The exposed
	-- stock remains the target; decorative machinery never intercepts a pull.
	decor(
		"Separator concrete plinth",
		Vector3.new(10, 0.3, 6),
		CFrame.new(12, -0.35, -7),
		ceramic,
		Enum.Material.Concrete
	)
	for _, x in { 7.5, 16.5 } do
		decor(
			"Separator bearing pedestal",
			Vector3.new(0.8, 5.5, 3.2),
			CFrame.new(x, 2.4, -8),
			steel
		)
		decor("Separator load foot", Vector3.new(1.7, 0.35, 4), CFrame.new(x, -0.05, -8), steel)
		for _, y in { 0.8, 2, 3.2 } do
			decor(
				"Pedestal service bolt",
				Vector3.new(0.22, 0.22, 0.14),
				CFrame.new(x, y, -6.3),
				copper
			)
		end
	end
	local drum =
		decor("Ferrite separator drum", Vector3.new(8, 3.8, 3.8), CFrame.new(12, 3.7, -8.2), steel)
	drum.Shape = Enum.PartType.Cylinder
	for _, x in { 8.5, 15.5 } do
		decor(
			"Separator drive collar",
			Vector3.new(0.35, 4.1, 4.1),
			CFrame.new(x, 3.7, -8.2),
			copper
		).Shape =
			Enum.PartType.Cylinder
	end
	decor("Separator hopper throat", Vector3.new(5, 1.4, 2.4), CFrame.new(12, 6.1, -8.2), orange)
	for _, side in { -1, 1 } do
		decor(
			"Hopper sloped cheek",
			Vector3.new(0.25, 2.1, 3.5),
			CFrame.new(12 + side * 2.9, 7, -8.2) * CFrame.Angles(0, 0, -side * 0.3),
			orange
		)
	end
	for _, x in { 10.2, 12, 13.8 } do
		decor(
			"Ferrite discharge chute",
			Vector3.new(1.3, 0.18, 2.5),
			CFrame.new(x, 2.1, -6.9) * CFrame.Angles(-0.35, 0, 0),
			copper
		)
		decor("Stock retaining jaw", Vector3.new(1.6, 0.25, 0.35), CFrame.new(x, 0.1, -3.45), steel)
	end
	for i = 1, 4 do
		decor(
			"Separator ventilation grille",
			Vector3.new(3.2, 0.12, 0.15),
			CFrame.new(12, 2.5 + i * 0.28, -6.25),
			ceramic
		)
	end
	local lamp = decor(
		"Separator inspection lamp",
		Vector3.new(3.5, 0.12, 0.45),
		CFrame.new(12, 5.55, -5.9),
		Color3.fromRGB(225, 210, 176),
		Enum.Material.Neon
	)
	local taskLight = Instance.new("PointLight")
	taskLight.Color, taskLight.Brightness, taskLight.Range = lamp.Color, 0.5, 10
	taskLight.Parent = lamp
	-- Ground-level guide strips remain non-queryable so magnetic targeting stays clear.
	for _, z in { 5, 10, 15 } do
		bay(
			"Forge approach stripe",
			Vector3.new(1.2, 0.04, 0.22),
			CFrame.new(9, -1.82, z - 9),
			orange
		)
	end
	for _, x in { -27, -13 } do
		local fixture =
			decor("Task light housing", Vector3.new(2.7, 0.3, 0.8), CFrame.new(x, 10.8, 9), steel)
		local lens = decor(
			"Task light diffuser",
			Vector3.new(2.4, 0.08, 0.65),
			fixture.CFrame * CFrame.new(0, -0.2, 0),
			Color3.fromRGB(230, 219, 194),
			Enum.Material.Neon
		)
		local light = Instance.new("PointLight")
		light.Color = lens.Color
		light.Range, light.Brightness = 13, 0.6
		light.Parent = lens
	end
end
return Dressing

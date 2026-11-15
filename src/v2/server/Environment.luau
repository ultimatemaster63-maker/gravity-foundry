--!strict
-- Authored facility composition. Gameplay sources, cover and gate coordinates remain authoritative.
local Environment = {}
local steel = Color3.fromRGB(39, 48, 59)
local edge = Color3.fromRGB(73, 88, 99)
local ceramic = Color3.fromRGB(166, 174, 179)
local copper = Color3.fromRGB(149, 100, 62)
local amber = Color3.fromRGB(226, 160, 67)
local blue = Color3.fromRGB(92, 177, 214)
function Environment.build(world: Instance, part: any)
	local root = Instance.new("Folder")
	root.Name, root.Parent = "FacilityArchitecture", world
	local templates = game.ReplicatedStorage:FindFirstChild("LihFolkEnvironmentAssets")
	local function piece(
		name: string,
		size: Vector3,
		cf: CFrame,
		color: Color3,
		variant: string?
	): Part
		local p = part(name, size, cf, color)
		p.Parent = root
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = math.max(size.X, size.Y, size.Z) > 3
		p:SetAttribute("CameraFade", true)
		if variant and game.MaterialService:FindFirstChild(variant) then
			p.Material = if variant == "LF_SteelPlates"
				then Enum.Material.DiamondPlate
				else Enum.Material.Metal
			p.MaterialVariant = variant
			p.Color = if variant == "LF_Gunmetal"
				then Color3.fromRGB(104, 113, 125)
				else if variant == "LF_SteelPlates"
					then Color3.fromRGB(164, 174, 183)
					else Color3.fromRGB(170, 184, 195)
		end
		return p
	end
	local function bar(name: string, a: Vector3, b: Vector3, width: number, color: Color3)
		return piece(
			name,
			Vector3.new(width, width, (a - b).Magnitude),
			CFrame.lookAt((a + b) / 2, b),
			color
		)
	end
	local function fixture(pos: Vector3, length: number, color: Color3, realLight: boolean)
		piece(
			"Recessed task-light housing",
			Vector3.new(length + 0.6, 0.35, 1),
			CFrame.new(pos),
			steel
		)
		local lens = piece(
			"Shielded task-light diffuser",
			Vector3.new(length, 0.08, 0.55),
			CFrame.new(pos - Vector3.yAxis * 0.2),
			color
		)
		lens.Material, lens.CastShadow = Enum.Material.Neon, false
		if realLight then
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent =
				color, 23, 1.2, false, lens
		end
	end
	local function sign(text: string, pos: Vector3, color: Color3, width: number)
		local plate = piece(
			"Facility direction / " .. text,
			Vector3.new(width, 2, 0.22),
			CFrame.new(pos),
			steel
		)
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.CanvasSize, gui.LightInfluence, gui.Parent =
			Enum.NormalId.Back, Vector2.new(900, 140), 0.25, plate
		local label = Instance.new("TextLabel")
		label.Size, label.BackgroundTransparency, label.Font, label.TextSize, label.TextColor3, label.Text, label.Parent =
			UDim2.fromScale(1, 1), 1, Enum.Font.BuilderSansBold, 48, color, text, gui
	end
	local function asset(name: string, cf: CFrame, scale: number)
		local source = templates and templates:FindFirstChild(name)
		if not source then
			return
		end
		local model = source:Clone()
		model.Name, model.Parent = name .. " / installed", root
		if model:IsA("Model") then
			model:ScaleTo(model:GetScale() * scale)
			model:PivotTo(cf)
		end
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
				p:SetAttribute("CameraFade", true)
			end
		end
	end
	-- One metal language across legacy machines; preserve interaction and danger colours.
	for _, p in world:GetDescendants() do
		if
			p:IsA("BasePart")
			and p.Parent ~= root
			and not p:GetAttribute("NodeKey")
			and p.Material ~= Enum.Material.Neon
		then
			if p.Name == "Facility perimeter" then
				p.Size = Vector3.new(1, 20, 105)
				p.Position = Vector3.new(p.Position.X, 9.5, p.Position.Z)
			end
			if p.Name == "Separator ceiling louver" then
				p.Position += Vector3.yAxis * 12
			end
			if p.Name == "Freight bridge rib" then
				p.Position += Vector3.yAxis * (if p.Position.Z < -103 then 13 else 6)
			end
			if p.Name == "Freight frame upright" then
				p.Size = Vector3.new(0.7, if p.Position.Z < -103 then 27 else 20, 0.8)
				p.Position = Vector3.new(p.Position.X, p.Size.Y / 2 - 0.5, p.Position.Z)
			end
			if p.Name == "Machine cover" or p.Name == "Recycler cast housing" then
				p.Color = steel
			end
			if p.Name == "Resonance annex end wall" or p.Name == "Annex insulated wall" then
				p.Color = Color3.fromRGB(34, 44, 63)
			end
		end
	end
	-- Maintenance quay: a weathered service hangar, open centre sightline and a warm repair bay.
	for _, side in { -1, 1 } do
		for z = 12, -48, -12 do
			local cf = CFrame.new(side * 34.5, 8, z)
			piece("Quay fabricated wall bay", Vector3.new(0.45, 17, 11.8), cf, steel, "LF_Gunmetal")
			piece(
				"Quay external buttress",
				Vector3.new(1.8, 18, 1.6),
				CFrame.new(side * 33.6, 8.5, z + 6),
				edge
			)
			bar(
				"Buttress diagonal load path",
				Vector3.new(side * 31.5, 0, z + 5),
				Vector3.new(side * 33.6, 14, z + 5),
				0.5,
				copper
			)
		end
		for _, z in { -20, -42 } do
			piece(
				"Inspection sawtooth roof",
				Vector3.new(30, 0.5, 20),
				CFrame.new(side * 18, 20, z) * CFrame.Angles(0, 0, side * math.rad(9)),
				steel,
				"LF_Gunmetal"
			)
			bar(
				"Inspection roof truss",
				Vector3.new(side * 33, 17, z),
				Vector3.new(side * 3, 21, z),
				0.5,
				edge
			)
		end
	end
	for _, z in { -23, -43 } do
		fixture(Vector3.new(0, 20, z), 6, Color3.fromRGB(204, 220, 226), true)
	end
	sign("01 / RECLAMATION + MAINTENANCE", Vector3.new(0, 12, 20), ceramic, 24)
	sign("PROCESSING / SECURITY INTERLOCK", Vector3.new(0, 11, -55.9), amber, 22)
	for _, x in { -27, -12 } do
		piece(
			"Forge enclosed service cabinet",
			Vector3.new(3.2, 5, 1),
			CFrame.new(x, 2, 18.4),
			ceramic,
			"LF_ResearchWhite"
		)
	end
	fixture(Vector3.new(-19, 10.4, 8), 5, Color3.fromRGB(243, 202, 144), true)
	asset("LF_Stairs01", CFrame.new(-29, -0.45, 14) * CFrame.Angles(0, math.pi / 2, 0), 0.55)
	-- Loading hall: freight-handling volume, connected utilities and readable lower work surfaces.
	for _, side in { -1, 1 } do
		for z = -64, -96, -8 do
			piece(
				"Loading wall service cassette",
				Vector3.new(0.4, 9, 7.5),
				CFrame.new(side * 27.25, 5, z),
				steel,
				"LF_Gunmetal"
			)
			piece(
				"Loading wall upper clerestory",
				Vector3.new(0.3, 3.5, 7.3),
				CFrame.new(side * 27, 13, z),
				Color3.fromRGB(86, 112, 128)
			).Material =
				Enum.Material.Glass
		end
		bar(
			"Loading pressure manifold",
			Vector3.new(side * 25, 10, -60),
			Vector3.new(side * 25, 10, -99),
			0.7,
			copper
		)
		for _, z in { -67, -91 } do
			asset(
				"LF_PipeRun05",
				CFrame.new(side * 24, 5, z) * CFrame.Angles(0, if side < 0 then 0 else math.pi, 0),
				1.35
			)
		end
		asset("LF_Valve01", CFrame.new(side * 24, 5, -79) * CFrame.Angles(0, math.pi / 2, 0), 1.25)
		local branch = piece(
			"Loading valve pressure branch",
			Vector3.new(24, 0.3, 0.3),
			CFrame.new(side * 24, 5.8, -79) * CFrame.Angles(0, math.pi / 2, 0),
			copper
		)
		branch.Shape = Enum.PartType.Cylinder
		local riser = piece(
			"Loading valve manifold riser",
			Vector3.new(4.2, 0.3, 0.3),
			CFrame.new(side * 24, 7.9, -79) * CFrame.Angles(0, 0, math.pi / 2),
			copper
		)
		riser.Shape = Enum.PartType.Cylinder
	end
	for _, z in { -66, -82, -98 } do
		piece(
			"Loading pitched roof wing",
			Vector3.new(54, 0.45, 13),
			CFrame.new(0, 19, z),
			steel,
			"LF_Gunmetal"
		)
		fixture(Vector3.new(0, 17.5, z), 7, Color3.fromRGB(226, 205, 172), z ~= -82)
	end
	sign("02 / FEED + SORT", Vector3.new(0, 12, -59), amber, 18)
	-- Separator: radial buttresses and a tall reactor nave frame the Warden, not another low box.
	for _, side in { -1, 1 } do
		for _, z in { -111, -131, -151 } do
			piece("Separator rib foot", Vector3.new(3, 1, 4), CFrame.new(side * 25, 0, z), steel)
			bar(
				"Separator swept buttress",
				Vector3.new(side * 25, 0.5, z),
				Vector3.new(side * 23, 18, z),
				1.4,
				edge
			)
			bar(
				"Separator arched roof rib",
				Vector3.new(side * 23, 18, z),
				Vector3.new(side * 7, 27, z),
				1.1,
				ceramic
			)
		end
		for z = -108, -154, -8 do
			piece(
				"Separator recessed wall panel",
				Vector3.new(0.35, 14, 7.4),
				CFrame.new(side * 27.3, 8, z),
				steel,
				"LF_Gunmetal"
			)
		end
		piece(
			"Separator roof shoulder",
			Vector3.new(19, 0.45, 52),
			CFrame.new(side * 16, 25, -132) * CFrame.Angles(0, 0, side * 0.3),
			steel,
			"LF_Gunmetal"
		)
		bar(
			"Warden supply bus",
			Vector3.new(side * 23, 11, -108),
			Vector3.new(side * 23, 11, -149),
			0.9,
			copper
		)
		asset(
			"LF_PipeRun05",
			CFrame.new(side * 21, 7, -143) * CFrame.Angles(0, side * math.pi / 2, 0),
			1.6
		)
	end
	for _, z in { -115, -139 } do
		fixture(Vector3.new(0, 26, z), 8, blue, true)
	end
	sign("03 / MAGNETIC SEPARATION", Vector3.new(0, 18, -105), blue, 24)
	piece(
		"Separator upper service bulkhead",
		Vector3.new(56, 14, 0.5),
		CFrame.new(0, 20, -158),
		steel,
		"LF_Gunmetal"
	)
	local glass = piece(
		"Separator clerestory glazing",
		Vector3.new(14, 0.15, 52),
		CFrame.new(0, 27, -132),
		Color3.fromRGB(107, 148, 169)
	)
	glass.Material, glass.Transparency = Enum.Material.Glass, 0.58
	local yardGlass = piece(
		"Inspection skylight glazing",
		Vector3.new(7, 0.15, 42),
		CFrame.new(0, 21.8, -32),
		Color3.fromRGB(126, 163, 176)
	)
	yardGlass.Material, yardGlass.Transparency = Enum.Material.Glass, 0.65
	-- Steel service plates form a consistent lower-value combat floor, with quiet route edges.
	for _, area in { { z = -78, length = 42 }, { z = -131, length = 54 } } do
		for x = -20, 20, 8 do
			for z = area.z - area.length / 2 + 4, area.z + area.length / 2 - 4, 8 do
				piece(
					"Riveted service deck",
					Vector3.new(7.92, 0.04, 7.92),
					CFrame.new(x, -0.475, z),
					edge,
					"LF_SteelPlates"
				)
			end
		end
	end
	for _, x in { -7, 7 } do
		for z = -64, -148, -12 do
			piece(
				"Inset guidance paint",
				Vector3.new(0.18, 0.02, 5),
				CFrame.new(x, -0.44, z),
				if z < -103 then blue else amber
			)
		end
	end
	-- Research: clean insulated cladding, a suspended analyser and the Atlas test-frame sightline.
	for _, side in { -1, 1 } do
		for z = -164, -188, -8 do
			piece(
				"Annex insulated wall cassette",
				Vector3.new(0.3, 9, 7.65),
				CFrame.new(side * 27.3, 5, z),
				ceramic,
				"LF_ResearchWhite"
			)
		end
		piece(
			"Research ceiling raft",
			Vector3.new(17, 0.35, 26),
			CFrame.new(side * 17, 12, -177),
			ceramic,
			"LF_ResearchWhite"
		)
	end
	fixture(Vector3.new(0, 13, -179), 7, Color3.fromRGB(158, 192, 224), true)
	local annexGlass = piece(
		"Annex central inspection glazing",
		Vector3.new(17, 0.2, 32),
		CFrame.new(0, 12, -175),
		Color3.fromRGB(87, 116, 138)
	)
	annexGlass.Material, annexGlass.Transparency = Enum.Material.Glass, 0.38
	sign("04 / ATLAS RESONANCE LAB", Vector3.new(0, 9, -160.3), blue, 20)
	for _, side in { -1, 1 } do
		piece(
			"Core analyser articulated arm",
			Vector3.new(0.35, 4.5, 0.35),
			CFrame.new(side * 3.4, 5, -184) * CFrame.Angles(0, 0, side * 0.4),
			edge
		)
		bar(
			"Analyser scan bridge",
			Vector3.new(side * 3.2, 7, -184),
			Vector3.new(0, 7.4, -184),
			0.3,
			copper
		)
	end
	local display = workspace:FindFirstChild("Tidemark Atlas - Experimental Display")
	local atlas = display and display:FindFirstChild("Atlas V4")
	if atlas and atlas:IsA("Model") then
		for _, p in world:GetChildren() do
			if
				p:IsA("BasePart")
				and p.Position.X > 10
				and p.Position.Z < -170
				and (
					p.Name == "Resonance research column"
					or p.Name == "Resonance coil light"
					or p.Name == "Resonance coil lamination"
				)
			then
				p.Transparency = 1
				p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
				for _, v in p:GetChildren() do
					if v:IsA("Light") then
						v.Enabled = false
					end
				end
			end
		end
		local model = atlas:Clone()
		model.Name, model.Parent = "Atlas research demonstrator", root
		model.PrimaryPart = nil
		local cf, size = model:GetBoundingBox()
		model.WorldPivot = CFrame.new(cf.Position - Vector3.yAxis * size.Y / 2)
		model:PivotTo(CFrame.new(16, 0.45, -180) * CFrame.Angles(0, -0.25, 0))
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			end
		end
		piece(
			"Atlas diagnostic test plinth",
			Vector3.new(12, 0.8, 6),
			CFrame.new(16, 0, -180),
			steel,
			"LF_Gunmetal"
		)
		sign("ATLAS / LOAD-FRAME PROTOTYPE", Vector3.new(16, 8, -183), blue, 13)
		fixture(Vector3.new(16, 10, -180), 5, blue, true)
	end
	piece(
		"Forge service inspection landing",
		Vector3.new(4.5, 0.3, 5),
		CFrame.new(-29, 2.2, 8),
		edge,
		"LF_SteelPlates"
	)
	-- Portal frames carry the route at player height; their upper pocket houses the raised security gate.
	for _, entry in { { z = -57, color = amber }, { z = -103, color = blue } } do
		for _, side in { -1, 1 } do
			piece(
				"Portal reinforced jamb",
				Vector3.new(1.1, 13, 1.4),
				CFrame.new(side * 6.8, 6, entry.z + 0.8),
				edge
			)
			local strip = piece(
				"Portal recessed guidance strip",
				Vector3.new(0.12, 7, 0.08),
				CFrame.new(side * 6.2, 5.5, entry.z + 1.55),
				entry.color
			)
			strip.Material = Enum.Material.Neon
		end
		piece(
			"Portal structural lintel",
			Vector3.new(15, 1.1, 1.5),
			CFrame.new(0, 12.5, entry.z + 0.8),
			edge
		)
	end
	piece(
		"Separator raised-gate motor pocket",
		Vector3.new(14, 14, 1.5),
		CFrame.new(0, 21.5, -101.7),
		steel,
		"LF_Gunmetal"
	)
	-- Recessed cooling grilles explain the machinery used as combat cover.
	for _, cover in world:GetChildren() do
		if cover:IsA("BasePart") and cover.Name == "Machine cover" then
			local origin = cover.Position + Vector3.new(0, 0.15, 1.53)
			piece(
				"Cooling cabinet recessed grille",
				Vector3.new(4.4, 1.9, 0.05),
				CFrame.new(origin),
				Color3.fromRGB(15, 23, 30)
			)
			for i = -2, 2 do
				piece(
					"Cooling cabinet louver",
					Vector3.new(4, 0.08, 0.12),
					CFrame.new(origin + Vector3.new(0, i * 0.3, 0.05)),
					edge
				)
			end
		end
	end

	-- Clear the opening sightline. Keep purposeful equipment against side walls.
	local winchNames = {
		["Exposed drive coupling"] = true,
		["Open coupling socket"] = true,
		["Broken winch pipe"] = true,
		["Bearing collar"] = true,
		["Service plate latch"] = true,
	}
	local freightNames = {
		["Freight cradle upright"] = true,
		["Freight cradle foot"] = true,
		["Freight cradle beam"] = true,
		["Freight broken retaining arm"] = true,
		["Spare steel panel 2"] = true,
	}
	for _, p in world:GetChildren() do
		if p:IsA("BasePart") then
			if p.Name:find("Winch") or p.Name:find("winch") or winchNames[p.Name] then
				p.Position += Vector3.new(-16, 0, -9)
			end
			if freightNames[p.Name] or (p.Name == "Industrial stock rack" and p.Position.X > 0) then
				p.Position += Vector3.new(18, 0, 0)
			end
			if
				p.Name == "Ferrite mineral rib"
				or p.Name == "Ferrite separator post"
				or p.Name == "Ferrite separator beam"
				or p.Name == "Separator feed tooth"
				or p.Name == "Separator concrete plinth"
				or p.Name == "Separator bearing pedestal"
				or p.Name == "Separator load foot"
				or p.Name == "Pedestal service bolt"
				or p.Name == "Ferrite separator drum"
				or p.Name == "Separator drive collar"
				or p.Name == "Separator hopper throat"
				or p.Name == "Hopper sloped cheek"
				or p.Name == "Ferrite discharge chute"
				or p.Name == "Stock retaining jaw"
				or p.Name == "Separator ventilation grille"
				or p.Name == "Separator inspection lamp"
			then
				p:Destroy()
			end
			if p.Name == "Hoist cable" or p.Name == "Open lifting jaw" then
				p:Destroy()
			end
		end
	end
	local originalAtlas = workspace:FindFirstChild("Tidemark Atlas - Experimental Display")
	if originalAtlas and originalAtlas:IsA("Model") then
		originalAtlas:PivotTo(CFrame.new(-300, 0, 0))
	end
	sign("FERRITE / UPGRADE CURRENCY / NO AMMO", Vector3.new(27, 5, 10), amber, 15)
	piece(
		"Ferrite assay cabinet",
		Vector3.new(7, 3, 3),
		CFrame.new(28, 0.7, 13),
		steel,
		"LF_Gunmetal"
	)
	-- Paint a bypass around the boss's maintenance plinth to the research door.
	for z = -134, -155, -7 do
		piece("Research bypass marking", Vector3.new(2, 0.02, 0.25), CFrame.new(-8, -0.44, z), blue)
	end

	-- Bolt-on mechanical silhouettes; these remain part of the rigid procedural rig/wreck.
	for _, model in world:GetChildren() do
		if model:IsA("Model") and model:GetAttribute("ContractEnemy") and model.PrimaryPart then
			local hull = model.PrimaryPart
			local wide = if model.Name == "Separator Warden" then 4.3 else 1.6
			for _, side in { -1, 1 } do
				local guard = piece(
					"Articulated shoulder guard",
					Vector3.new(0.35, 1.6, 2.4),
					hull.CFrame * CFrame.new(side * wide, 0.8, 0) * CFrame.Angles(0, 0, side * 0.25),
					steel,
					"LF_Gunmetal"
				)
				guard.Parent = model
				for j = 1, 3 do
					local vent = piece(
						"Chassis cooling fin",
						Vector3.new(0.2, 0.12, 1.6),
						hull.CFrame * CFrame.new(side * (wide + 0.25), 0.2 + j * 0.3, 0),
						copper
					)
					vent.Parent = model
				end
			end
		end
	end
	-- Keep legacy objective billboards nearby; architectural signs supply long-range orientation.
	for _, v in world:GetDescendants() do
		if v:IsA("BillboardGui") then
			v.MaxDistance = math.min(v.MaxDistance, 18)
		end
	end
	world:SetAttribute("VisualPass", "IndustrialSciFi-Vault25")
end
return Environment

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
			p.Color = Color3.new(1, 1, 1)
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
	-- Keep legacy objective billboards nearby; architectural signs supply long-range orientation.
	for _, v in world:GetDescendants() do
		if v:IsA("BillboardGui") then
			v.MaxDistance = math.min(v.MaxDistance, 32)
		end
	end
	world:SetAttribute("VisualPass", "IndustrialSciFi-Vault25")
end
return Environment

--!strict
-- Prototype V2 equipment shared by the character and the honest Forge preview.
local Gear = {}
local function fitted(tier: number): Model?
	local art = game.ReplicatedStorage:FindFirstChild("GravityFoundryArt")
	local source = art and art:FindFirstChild("RusthandV2")
	if not source or not source:IsA("Model") then
		return nil
	end
	local m = source:Clone()
	m.Name = "GravityGauntlet"
	m:SetAttribute("ArtSource", "Preserved 32-mesh R15 cuff fit")
	m:SetAttribute("Tier", tier)
	-- The imported cuff was baked along a diagonal test-pose axis. Straighten
	-- mesh coordinates while keeping AssemblyRoot at the attachment origin.
	local fit = CFrame.Angles(0, 0, math.rad(-33)) * CFrame.new(-0.065, 0.06, 0.05)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p ~= m.PrimaryPart then
			p.CFrame = fit * p.CFrame
		end
	end
	local function piece(
		name: string,
		size: Vector3,
		cf: CFrame,
		color: Color3,
		shape: Enum.PartType?
	): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
		p.Shape = shape or Enum.PartType.Block
		p.Material = Enum.Material.Metal
		p.Anchored, p.Massless, p.CanCollide, p.CanQuery, p.CanTouch =
			true, true, false, false, false
		p.Parent = m
		return p
	end
	local steel = Color3.fromRGB(49, 65, 69)
	local copper = Color3.fromRGB(169, 105, 61)
	local ceramic = Color3.fromRGB(205, 201, 183)
	if tier == 2 then
		-- Opposed imported pole-shoe assembly, elbow yoke and moving twin piston pack.
		for _, p in m:GetChildren() do
			if p:IsA("MeshPart") and p.Name:lower():find("jaw") then
				local copy = p:Clone()
				copy.Name = "Induction opposed " .. p.Name
				copy.CFrame = CFrame.new(0, 0, 0.38) * p.CFrame
				copy:SetAttribute("Mechanism", true)
				copy:SetAttribute("Stroke", 0.10)
				copy.Parent = m
			end
		end
		for _, side in { -1, 1 } do
			piece(
				"Induction elbow yoke",
				Vector3.new(0.14, 1.2, 0.20),
				CFrame.new(side * 0.47, 0.15, 0.30),
				steel
			)
			local piston = piece(
				"Tension carriage",
				Vector3.new(0.16, 0.8, 0.16),
				CFrame.new(side * 0.47, 0.35, 0.30),
				ceramic,
				Enum.PartType.Cylinder
			)
			piston.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
			piston:SetAttribute("Mechanism", true)
			piston:SetAttribute("Stroke", 0.16)
			for i = 1, 5 do
				local coil = piece(
					"Induction exposed winding",
					Vector3.new(0.16, 0.07, 0.4),
					CFrame.new(side * 0.47, -0.40 + i * 0.14, 0.38),
					copper
				)
				coil:SetAttribute("Coil", true)
			end
		end
		piece(
			"Induction ceramic bridge",
			Vector3.new(1.05, 0.14, 0.40),
			CFrame.new(0, 0.75, 0.30),
			ceramic
		)
	end
	local emitter = piece(
		"FieldEmitter",
		Vector3.one * 0.14,
		CFrame.new(0.15, -0.44, -0.52),
		Color3.fromRGB(131, 191, 178)
	)
	emitter:SetAttribute("Coil", true)
	local a = Instance.new("Attachment")
	a.Parent = emitter
	local light = Instance.new("PointLight")
	light.Name, light.Color, light.Brightness, light.Range = "FieldLight", emitter.Color, 0, 4
	light.Parent = emitter
	-- Contact inserts move a few millimetres; the fitted cuff itself stays rigid.
	for _, p in m:GetChildren() do
		if p:IsA("MeshPart") and p.Name:lower():find("inlay") then
			p:SetAttribute("Mechanism", true)
			p:SetAttribute("Stroke", 0.065)
		end
	end
	return m
end
function Gear.build(tier: number): Model
	local art = fitted(tier)
	if art then
		return art
	end
	local m = Instance.new("Model")
	m.Name = "GravityGauntlet"
	local steel = Color3.fromRGB(66, 79, 84)
	local copper = Color3.fromRGB(151, 92, 51)
	local cream = Color3.fromRGB(215, 211, 199)
	local function p(
		name: string,
		size: Vector3,
		cf: CFrame,
		color: Color3,
		shape: Enum.PartType?
	): Part
		local a = Instance.new("Part")
		a.Name = name
		a.Size = size
		a.CFrame = cf
		a.Color = color
		a.Material = Enum.Material.Metal
		a.Anchored = true
		a.Massless = true
		a.CanCollide = false
		a.CanQuery = false
		a.CanTouch = false
		a.Shape = shape or Enum.PartType.Block
		a.Parent = m
		return a
	end
	for i = 0, 9 do
		local a = math.rad(30 + i * 30)
		p(
			"Split cuff",
			Vector3.new(0.3, 1.05, 0.36),
			CFrame.new(math.cos(a) * 0.56, 0.25, math.sin(a) * 0.56) * CFrame.Angles(0, -a, 0),
			steel
		)
	end
	local count = if tier == 2 then 2 else 1
	for side = 1, count do
		local z = if side == 1 then -0.75 else 0.75
		for i = 0, 8 do
			local a = math.rad(45 + i * 32)
			p(
				"Open magnetic jaw",
				Vector3.new(0.3, 0.4, 0.3),
				CFrame.new(math.cos(a) * 0.78, -0.25 + math.sin(a) * 0.78, z)
					* CFrame.Angles(0, 0, a),
				if tier == 2 then cream else steel
			)
		end
	end
	for i = 1, (if tier == 2 then 7 else 4) do
		p(
			"Copper lamination",
			Vector3.new(1.25, 0.08, 0.2),
			CFrame.new(0, 0.1 + i * 0.11, -0.65),
			copper
		)
	end
	if tier == 2 then
		p("Elbow brace", Vector3.new(0.3, 1.9, 0.4), CFrame.new(0.7, 0.65, 0.2), steel)
		p("Tension carriage", Vector3.new(0.55, 0.3, 0.7), CFrame.new(0.7, 1.4, 0.2), cream)
		local contact = p(
			"Active field contact",
			Vector3.new(0.25, 0.15, 0.35),
			CFrame.new(0.7, 1.55, 0.2),
			Color3.fromRGB(131, 191, 178)
		)
		contact.Material = Enum.Material.Neon
	end

	local root = p("AssemblyRoot", Vector3.one * 0.1, CFrame.identity, steel)
	root.Transparency = 1
	m.PrimaryPart = root
	local emitter = p(
		"FieldEmitter",
		Vector3.new(0.25, 0.2, 0.25),
		CFrame.new(0, -0.35, -0.78),
		Color3.fromRGB(131, 191, 178)
	)
	emitter:SetAttribute("Coil", true)
	local attachment = Instance.new("Attachment")
	attachment.Parent = emitter
	local light = Instance.new("PointLight")
	light.Name, light.Color, light.Brightness, light.Range = "FieldLight", emitter.Color, 0, 4
	light.Parent = emitter
	for _, piece in m:GetChildren() do
		if piece:IsA("BasePart") then
			if piece.Name == "Tension carriage" or piece.Name == "Open magnetic jaw" then
				piece:SetAttribute("Mechanism", true)
				piece:SetAttribute("Stroke", if tier == 2 then 0.13 else 0.08)
			end
		end
	end
	return m
end
function Gear.mount(model: Model, hand: BasePart, forearm: BasePart?)
	local root = model.PrimaryPart
	assert(root, "Equipment requires AssemblyRoot")
	local anchor = if model:GetAttribute("MountJoint") == "RightLowerArm" and forearm
		then forearm
		else hand
	if anchor == forearm then
		model:ScaleTo(math.clamp(anchor.Size.Y / 1.2, 0.75, 1.15))
	end
	model:PivotTo(
		if anchor == hand
			then hand.CFrame * CFrame.new(0, 0.55, 0)
			else anchor.CFrame * CFrame.new(0.06, 0, 0)
	)
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.Anchored, piece.Massless = false, true
			piece.CanCollide, piece.CanQuery, piece.CanTouch = false, false, false
			if piece ~= root then
				if piece:GetAttribute("Mechanism") then
					local joint = Instance.new("Motor6D")
					joint.Name = "Magnetic actuator"
					joint.Part0, joint.Part1 = root, piece
					joint.C0 = root.CFrame:ToObjectSpace(piece.CFrame)
					joint:SetAttribute("Mechanism", true)
					joint:SetAttribute("Stroke", piece:GetAttribute("Stroke"))
					joint.Parent = root
				else
					local weld = Instance.new("WeldConstraint")
					weld.Part0, weld.Part1 = root, piece
					weld.Parent = piece
				end
			end
		end
	end
	local mount = Instance.new("WeldConstraint")
	mount.Name = "GauntletMount"
	mount.Part0, mount.Part1 = anchor, root
	mount.Parent = root
end
return Gear

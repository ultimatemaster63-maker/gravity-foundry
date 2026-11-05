--!strict
-- Prototype V2 equipment shared by the character and the honest Forge preview.
local Gear = {}
function Gear.build(tier: number): Model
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
	return m
end
return Gear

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
	for _, x in { -30, 29 } do
		local p = part(
			"Pressure reservoir",
			Vector3.new(8, 5, 5),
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
	for _, x in { -17, 6, 25 } do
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
end
return Dressing

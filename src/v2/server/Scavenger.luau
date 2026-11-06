--!strict
-- One small, server-owned companion per player. No contact or combat physics.
local Scavenger = {}
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
function Scavenger.create(parent: Instance, owner: number, cf: CFrame): any
	local model = Instance.new("Model")
	model.Name = "Scavenger Drone"
	model:SetAttribute("RewardType", "Salvage currency")
	model:SetAttribute("Owner", owner)
	local function piece(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color = name, size, cf * offset, color
		p.Material = Enum.Material.Metal
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Parent = model
		return p
	end
	local steel, copper = Color3.fromRGB(40, 54, 59), Color3.fromRGB(163, 105, 66)
	local body =
		piece("Split induction chassis", Vector3.new(1.25, 0.55, 1.6), CFrame.identity, steel)
	model.PrimaryPart = body
	piece(
		"Ceramic dorsal plate",
		Vector3.new(0.85, 0.12, 1),
		CFrame.new(0, 0.34, 0.1),
		Color3.fromRGB(198, 197, 172)
	)
	for _, side in { -1, 1 } do
		piece(
			"Magnetic jaw",
			Vector3.new(0.22, 0.5, 1.4),
			CFrame.new(side * 0.88, -0.1, -0.45) * CFrame.Angles(0, side * 0.12, 0),
			copper
		)
		piece("Jaw standoff", Vector3.new(0.7, 0.17, 0.22), CFrame.new(side * 0.65, 0, 0.1), steel)
		for i = 1, 3 do
			piece(
				"Induction lamination",
				Vector3.new(0.15, 0.65, 0.12),
				CFrame.new(side * 0.67, 0, i * 0.23),
				copper
			)
		end
	end
	local eye = piece(
		"Survey slit",
		Vector3.new(0.75, 0.16, 0.12),
		CFrame.new(0, 0.05, -0.84),
		Color3.fromRGB(95, 173, 156)
	)
	eye.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = eye.Color, 4, 0.2
	light.Parent = eye
	local emitter = Instance.new("Attachment")
	emitter.Parent = eye
	model.Parent = parent
	local label = Instance.new("BillboardGui")
	label.Name, label.Size, label.StudsOffset, label.MaxDistance =
		"DeliveryStatus", UDim2.fromOffset(220, 44), Vector3.new(0, 1.1, 0), 24
	label.Parent = body
	local text = Instance.new("TextLabel")
	text.Size, text.BackgroundTransparency, text.Font, text.TextSize =
		UDim2.fromScale(1, 1), 1, Enum.Font.BuilderSansBold, 14
	text.TextColor3, text.TextStrokeTransparency = Color3.fromRGB(160, 230, 205), 0.3
	text.Parent = label
	return {
		model = model,
		eye = eye,
		light = light,
		emitter = emitter,
		activeUntil = 0,
		elapsed = 0,
		status = text,
	}
end
function Scavenger.step(drone: any, root: BasePart, dt: number, now: number, paused: boolean?)
	drone.elapsed += dt
	if drone.elapsed < 0.05 then
		return
	end
	local stepTime = drone.elapsed
	drone.elapsed = 0
	local desired = root.CFrame * CFrame.new(-3.5, 1.6 + math.sin(now * 2.4) * 0.12, -1.2)
	local current = drone.model:GetPivot()
	drone.model:PivotTo(
		if (desired.Position - current.Position).Magnitude > 40
			then desired
			else current:Lerp(desired, 1 - math.exp(-8 * stepTime))
	)
	local active = now < drone.activeUntil
	drone.eye.Color = if active then Color3.fromRGB(244, 190, 87) else Color3.fromRGB(95, 173, 156)
	drone.light.Color, drone.light.Brightness = drone.eye.Color, if active then 1 else 0.2
	drone.model:SetAttribute("Collecting", active)
	drone.status.Text = if active
		then "+5 SALVAGE DELIVERED"
		elseif paused then "SCAVENGER / RECOVERY PAUSED"
		else "SCAVENGER / SALVAGE ONLY"
end
function Scavenger.collect(drone: any, source: BasePart, now: number)
	drone.activeUntil = now + 0.65
	local contact = Instance.new("Attachment")
	contact.Parent = source
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = drone.emitter, contact
	beam.FaceCamera, beam.Width0, beam.Width1 = true, 0.06, 0.025
	beam.Color = ColorSequence.new(Color3.fromRGB(244, 190, 87))
	beam.Parent = drone.eye
	Debris:AddItem(beam, 0.65)
	Debris:AddItem(contact, 0.65)
	local chip = Instance.new("Part")
	chip.Name = "Scavenged fragment"
	chip.Size, chip.CFrame, chip.Color = Vector3.new(0.4, 0.2, 0.5), source.CFrame, source.Color
	chip.Material = source.Material
	chip.Anchored, chip.CanCollide, chip.CanQuery, chip.CanTouch = true, false, false, false
	chip.Parent = drone.model.Parent
	TweenService:Create(
		chip,
		TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Position = drone.eye.Position, Transparency = 1 }
	):Play()
	Debris:AddItem(chip, 0.55)
end
function Scavenger.destroy(drone: any)
	if drone then
		drone.model:Destroy()
	end
end
return Scavenger

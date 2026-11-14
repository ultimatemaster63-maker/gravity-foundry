--!strict
-- One mechanical objective in the existing quay: shear the pin, defeat security,
-- then energise the lift. No new currency or region.
local Processing = {}
local TweenService = game:GetService("TweenService")
function Processing.build(part: any): any
	local steel = Color3.fromRGB(40, 54, 59)
	local copper = Color3.fromRGB(169, 105, 61)
	local orange = Color3.fromRGB(186, 96, 60)
	local gate = Instance.new("Model")
	gate.Name = "Jammed processing shutter"
	for _, x in { -6, 6 } do
		part("Shutter guide", Vector3.new(0.5, 14, 1), CFrame.new(x, 6.5, -57), steel)
	end
	part("Processing lift header", Vector3.new(13, 0.7, 1.5), CFrame.new(0, 13.5, -57), steel)
	for i = 1, 5 do
		local slat = part(
			"Reinforced shutter slat",
			Vector3.new(11.5, 2.4, 0.8),
			CFrame.new(0, i * 2.4 - 1.7, -57),
			steel
		)
		slat.Parent = gate
	end
	gate.Parent = workspace.GravityFoundryV2Runtime
	for _, x in { -21, 21 } do
		part("Loading security bulkhead", Vector3.new(30, 14, 1.2), CFrame.new(x, 6.5, -57), steel)
	end
	local pin =
		part("Shutter shear pin", Vector3.new(0.7, 1.4, 0.9), CFrame.new(-5, 3, -56.3), orange)
	local source = part("Heavy flywheel", Vector3.new(1, 2, 2), CFrame.new(20, 2, -9), copper)
	source.Shape = Enum.PartType.Cylinder
	source:SetAttribute("MetalClass", "Heavy")
	part("Spare flywheel stock cradle", Vector3.new(3, 0.5, 3), CFrame.new(20, 0.2, -9), steel)
	part("Flywheel recovery spindle", Vector3.new(2.2, 0.35, 0.35), CFrame.new(20, 2, -9), steel).CanQuery =
		false
	local console =
		part("Processing lift console", Vector3.new(1.3, 2.6, 1), CFrame.new(5, 1, -52), steel)
	local lamp = part(
		"Processing status lamp",
		Vector3.new(0.9, 0.3, 0.12),
		console.CFrame * CFrame.new(0, 0.8, 0.55),
		orange
	)
	lamp.Material = Enum.Material.Neon
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.KeyboardKeyCode =
		"Open processing shutter", "Heavy pin OR Sentry releases latch", Enum.KeyCode.F
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 9, false
	prompt.Parent = console
	local label = Instance.new("BillboardGui")
	label.Size, label.StudsOffset, label.MaxDistance =
		UDim2.fromOffset(240, 55), Vector3.new(0, 1.7, 0), 40
	label.Parent = pin
	local text = Instance.new("TextLabel")
	text.Size, text.BackgroundTransparency, text.TextSize, text.Font =
		UDim2.fromScale(1, 1), 1, 15, Enum.Font.BuilderSansBold
	text.Text, text.TextColor3, text.TextStrokeTransparency =
		"SECURITY LATCH\nHEAVY HIT BYPASSES SENTRY", Color3.fromRGB(235, 190, 100), 0.4
	text.Parent = label
	local machine = {
		gate = gate,
		pin = pin,
		source = source,
		console = console,
		lamp = lamp,
		prompt = prompt,
		released = false,
		active = false,
	}
	function machine.hit(heavy: boolean): boolean
		if machine.released then
			return false
		end
		if not heavy then
			TweenService:Create(
				pin,
				TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 1, true),
				{ Position = pin.Position + Vector3.new(0.12, 0, 0) }
			):Play()
			return false
		end
		machine.released = true
		pin.CanQuery, pin.CanCollide = false, false
		TweenService:Create(
			pin,
			TweenInfo.new(0.35),
			{ CFrame = pin.CFrame * CFrame.new(-1.2, -2, 1.5) * CFrame.Angles(0, 0, 1.4) }
		):Play()
		label.Parent, label.StudsOffset = console, Vector3.new(0, 3, 0)
		text.Text = "LATCH RELEASED\nF AT CONSOLE OPENS SHUTTER"
		prompt.ObjectText = "Latch released • security bypassed"
		return true
	end
	function machine.start()
		machine.active = true
		prompt.Enabled = false
		lamp.Color = Color3.fromRGB(131, 191, 178)
		text.Text = "PROCESSING ACCESS RESTORED"
		for _, p in gate:GetChildren() do
			if p:IsA("BasePart") then
				TweenService:Create(
					p,
					TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ Position = p.Position + Vector3.new(0, 14, 0) }
				):Play()
			end
		end
	end
	return machine
end
return Processing

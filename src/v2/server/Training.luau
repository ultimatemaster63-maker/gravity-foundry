--!strict
local Training = {}
function Training.build(part: any, deposits: { any }): any
	local steel, copper = Color3.fromRGB(40, 54, 59), Color3.fromRGB(151, 112, 78)
	local terminal =
		part("Training terminal", Vector3.new(2, 2.5, 1), CFrame.new(5, 1.2, 13), steel)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.KeyboardKeyCode =
		"Replay training", "Magnetic calibration / equipment retained", Enum.KeyCode.F
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = 10, false, terminal
	part("Training rig", Vector3.new(3, 2, 2), CFrame.new(-5, 1, 10), steel)
	local rotor =
		part("Training machine rotor", Vector3.new(0.5, 2, 2), CFrame.new(-5, 2.6, 10), copper)
	rotor.Shape = Enum.PartType.Cylinder
	local regulator =
		part("Training regulator", Vector3.new(1, 1, 1), CFrame.new(-5, 2.7, 11.3), copper)
	regulator:SetAttribute("Component", "Training regulator")
	regulator:SetAttribute("OneShotSource", true)
	regulator:SetAttribute("NodeKey", "training:regulator")
	regulator:SetAttribute("Resource", "Ammunition")
	table.insert(
		deposits,
		{ part = regulator, key = "training:regulator", kind = "ammo", amount = 0, regrow = 0 }
	)
	local scrap = part(
		"Training steel bracket",
		Vector3.new(1.8, 0.5, 1.2),
		CFrame.new(2, 1.1, 9),
		copper,
		Enum.Material.CorrodedMetal
	)
	part("Training stock cradle", Vector3.new(3, 0.4, 2), CFrame.new(2, 0.6, 9), steel)
	scrap:SetAttribute("NodeKey", "training:scrap")
	scrap:SetAttribute("Resource", "Ammunition")
	table.insert(
		deposits,
		{ part = scrap, key = "training:scrap", kind = "ammo", amount = 0, regrow = 0 }
	)
	local lamp = part(
		"Training status lamp",
		Vector3.new(0.4, 0.4, 0.4),
		CFrame.new(-5, 3.4, 10),
		Color3.fromRGB(235, 163, 65),
		Enum.Material.Neon
	)
	local stopped = false
	local self = { terminal = terminal, prompt = prompt }
	function self.reset()
		for _, p in { scrap, regulator } do
			p:SetAttribute("Depleted", false)
			p.Transparency = 0
			p.CanQuery = true
		end
		stopped = false
		lamp.Color = Color3.fromRGB(235, 163, 65)
	end
	function self.prepareDismantle()
		regulator:SetAttribute("Depleted", false)
		regulator.Transparency, regulator.CanQuery = 0, true
		stopped = false
		lamp.Color = Color3.fromRGB(235, 163, 65)
	end
	function self.extracted(p: BasePart)
		if p == regulator then
			stopped = true
			lamp.Color = Color3.fromRGB(131, 191, 178)
		end
	end
	function self.step(dt: number)
		if not stopped then
			rotor.CFrame *= CFrame.Angles(dt * 3, 0, 0)
		end
	end
	return self
end
return Training

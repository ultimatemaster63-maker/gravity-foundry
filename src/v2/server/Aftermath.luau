--!strict
local TweenService = game:GetService("TweenService")
local Aftermath = {}
function Aftermath.build(part: any, _world: Instance, reward: any): any
	local steel = Color3.fromRGB(34, 42, 58)
	local violet = Color3.fromRGB(135, 132, 221)
	local function make(name: string, size: Vector3, pos: Vector3, color: Color3): Part
		return part(name, size, CFrame.new(pos), color)
	end
	make("Resonance annex foundation", Vector3.new(56, 3, 32), Vector3.new(0, -2, -175), steel).Material =
		Enum.Material.Concrete
	for _, x in { -28, 28 } do
		make("Annex insulated wall", Vector3.new(1, 12, 32), Vector3.new(x, 5, -175), steel)
	end
	make("Resonance annex end wall", Vector3.new(56, 12, 1), Vector3.new(0, 5, -191), steel)
	local door = make(
		"Resonance annex sealed passage",
		Vector3.new(12, 12, 1),
		Vector3.new(0, 5, -159),
		steel
	)
	local lights = {}
	for _, x in { -17, 17 } do
		make("Resonance research column", Vector3.new(3, 10, 3), Vector3.new(x, 4, -177), steel)
		local p =
			make("Resonance coil light", Vector3.new(0.3, 6, 0.3), Vector3.new(x, 5, -175), violet)
		p.Material = Enum.Material.Neon
		local l = Instance.new("PointLight")
		l.Color, l.Brightness, l.Range, l.Parent = violet, 0, 18, p
		table.insert(lights, l)
	end
	local brake = make(
		"Annex gantry transport lock",
		Vector3.new(1, 2, 2),
		Vector3.new(-7, 2, -164),
		Color3.fromRGB(174, 109, 64)
	)
	brake:SetAttribute("NodeKey", "mission:annex-lock")
	brake:SetAttribute("Resource", "Ammunition")
	brake:SetAttribute("Component", "Gantry transport lock")
	brake:SetAttribute("MetalClass", "Heavy")
	brake:SetAttribute("ExtractionLocked", true)
	local bridge = make(
		"Resonance gantry carriage",
		Vector3.new(9, 0.5, 6),
		Vector3.new(-14, 0, -173),
		Color3.fromRGB(150, 156, 168)
	)
	make("Annex raised research dais", Vector3.new(14, 2, 7), Vector3.new(0, 0, -185), steel)
	for _, x in { -5, 5 } do
		make("Gantry guide rail", Vector3.new(0.3, 0.2, 19), Vector3.new(x, -0.2, -175), violet)
	end
	local console =
		make("Resonance research cradle", Vector3.new(3, 2, 2), Vector3.new(0, 2, -184), steel)
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.StudsOffset, gui.MaxDistance, gui.Parent =
		UDim2.fromOffset(330, 70), Vector3.new(0, 3, 0), 40, console
	local text = Instance.new("TextLabel")
	text.Size, text.BackgroundTransparency, text.TextSize, text.TextColor3, text.Font, text.Text, text.Parent =
		UDim2.fromScale(1, 1),
		1,
		16,
		violet,
		Enum.Font.BuilderSansBold,
		"04 / RESONANCE ANNEX\nCORE AUTHENTICATION REQUIRED",
		gui
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Enabled, prompt.Parent =
		"Analyse Warden core", "Tier 3 research cradle", Enum.KeyCode.F, 9, false, false, console
	local self: any = { brake = brake, opened = false, released = false, complete = false }
	function self.unlock()
		self.opened = true
		brake:SetAttribute("ExtractionLocked", false)
		TweenService:Create(door, TweenInfo.new(1.6), { Position = Vector3.new(0, 18, -159) })
			:Play()
		for _, l in lights do
			l.Brightness = 1.4
		end
		text.Text = "RESONANCE ANNEX\nEXTRACT THE GANTRY TRANSPORT LOCK"
	end
	function self.extract()
		if not self.opened or self.released then
			return false
		end
		self.released = true
		TweenService:Create(bridge, TweenInfo.new(1.5), { Position = Vector3.new(0, 0, -175) })
			:Play()
		prompt.Enabled = true
		text.Text = "GANTRY ALIGNED\nF / ANALYSE THE UNIQUE CORE"
		return true
	end
	prompt.Triggered:Connect(function(player: Player)
		local r = player.Character
			and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if
			self.complete
			or not self.released
			or not r
			or not h
			or h.Health <= 0
			or (r.Position - console.Position).Magnitude > 9
		then
			return
		end
		self.complete = true
		prompt.Enabled = false
		text.Text = "TIER 3 / RESONANCE SCHEMATIC RECORDED\nCORE SECURED • ASSEMBLY SECTOR AHEAD"
		for _, p in game:GetService("Players"):GetPlayers() do
			reward(p, "research", 50, 0)
		end
	end)
	return self
end
return Aftermath

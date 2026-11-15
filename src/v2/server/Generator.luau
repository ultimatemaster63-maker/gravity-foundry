--!strict
local Generator = {}
function Generator.build(part: any): any
	local steel, copper = Color3.fromRGB(36, 49, 54), Color3.fromRGB(174, 109, 64)
	local mint, dark = Color3.fromRGB(126, 224, 194), Color3.fromRGB(35, 65, 63)
	local origin = Vector3.new(-18, 2, -54)
	local function piece(name: string, size: Vector3, offset: Vector3, color: Color3): Part
		return part(name, size, CFrame.new(origin + offset), color)
	end
	piece("Generator concrete plinth", Vector3.new(9, 0.6, 6), Vector3.new(0, -2, 0), steel).Material =
		Enum.Material.Concrete
	piece("Induction generator stator", Vector3.new(5, 3, 3.5), Vector3.zero, steel)
	for _, x in { -3, 3 } do
		piece("Generator bearing pedestal", Vector3.new(0.8, 4, 4), Vector3.new(x, 0, 0), copper)
	end
	local wheel =
		piece("Generator flywheel", Vector3.new(0.7, 3.3, 3.3), Vector3.new(3.5, 0, 0), copper)
	wheel.Shape, wheel.CanCollide, wheel.CanQuery = Enum.PartType.Cylinder, false, false
	local blades = {}
	for i = 1, 6 do
		local p = piece("Generator rotor spoke", Vector3.new(0.8, 0.22, 2.8), Vector3.zero, steel)
		p.CanCollide, p.CanQuery = false, false
		table.insert(blades, { part = p, offset = CFrame.Angles(i * math.pi / 3, 0, 0) })
	end
	for i = 1, 7 do
		piece(
			"Generator cooling lamination",
			Vector3.new(3.4, 0.12, 3.8),
			Vector3.new(0, -1.3 + i * 0.37, 0),
			copper
		)
	end
	local lamp = piece(
		"Generator power indicator",
		Vector3.new(1.8, 0.3, 0.15),
		Vector3.new(0, 1.7, 1.9),
		dark
	)
	lamp.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Parent = mint, 12, 0, lamp
	local lines = {}
	for z = -58, -130, -4 do
		local p = part(
			"Power conduit segment",
			Vector3.new(0.16, 0.16, 3.7),
			CFrame.new(-21, 0.15, z),
			dark,
			Enum.Material.Neon
		)
		p.CanCollide, p.CanQuery = false, false
		table.insert(lines, p)
	end
	local audio = Instance.new("Sound")
	audio.SoundId, audio.Volume, audio.PlaybackSpeed, audio.Looped, audio.RollOffMaxDistance, audio.Parent =
		"rbxasset://sounds/electronicpingshort.wav", 0.09, 0.45, false, 25, wheel
	local self: any = { active = false, started = 0 }
	function self.start()
		if self.active then
			return
		end
		self.active, self.started = true, os.clock()
		audio:Play()
	end
	function self.stop()
		self.active = false
		audio:Stop()
	end
	function self.step(now: number, dt: number)
		local ramp = if self.active then math.clamp((now - self.started) / 1.5, 0, 1) else 0
		wheel.CFrame *= CFrame.Angles(dt * 7 * ramp, 0, 0)
		for _, v in blades do
			v.part.CFrame = wheel.CFrame * v.offset
		end
		lamp.Color = if self.active then mint else dark
		light.Brightness = ramp * 1.2
		for i, p in lines do
			p.Color = if self.active and now - self.started > i * 0.07
				then dark:Lerp(mint, 0.3 + 0.7 * math.max(0, math.sin(now * 5 - i * 0.5)))
				else dark
		end
	end
	return self
end
return Generator

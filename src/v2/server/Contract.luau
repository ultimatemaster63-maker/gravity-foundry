--!strict
-- One authored, session-only contract. All component claims and damage stay here.
local Contract = {}
local Combat = require(script.Parent.Combat)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local steel, ceramic, copper =
	Color3.fromRGB(36, 49, 54), Color3.fromRGB(200, 197, 178), Color3.fromRGB(174, 109, 64)
local mint, amber = Color3.fromRGB(126, 224, 194), Color3.fromRGB(235, 163, 65)
local function cue(model: Model, name: string)
	local now = workspace:GetServerTimeNow()
	model:SetAttribute("AnimationCue", name)
	model:SetAttribute("AnimationCueAt", now)
	local event = model:FindFirstChild("AnimationCueRequested")
	if event and event:IsA("BindableEvent") then
		event:Fire(name, now)
	end
end
function Contract.build(
	part: any,
	world: Instance,
	motion: RemoteEvent,
	reward: (Player, string, number, number) -> (),
	wrecks: any
): any
	local self: any = {
		stage = 0,
		feedRestored = false,
		baffleRemoved = false,
		relaysCleared = false,
		securityCleared = false,
		routeOpen = false,
		cycle = 1,
		laneCleared = false,
		complete = false,
		started = false,
		coreSecured = false,
		sources = {},
		enemies = {},
		lastOccupied = 0,
	}
	local checkpoint = Instance.new("SpawnLocation")
	checkpoint.Name, checkpoint.Size, checkpoint.CFrame =
		"Contract checkpoint", Vector3.new(7, 1, 7), CFrame.new(0, 0, -55)
	checkpoint.Anchored, checkpoint.Transparency, checkpoint.CanCollide, checkpoint.Neutral, checkpoint.Enabled =
		true, 1, false, true, false
	checkpoint.Duration = 0
	checkpoint.Parent = world
	self.checkpoint = checkpoint
	local function shape(
		name: string,
		size: Vector3,
		position: Vector3,
		color: Color3,
		model: Model?
	): Part
		local p = part(name, size, CFrame.new(position), color)
		if model then
			p.Parent = model
		end
		return p
	end
	local function label(p: BasePart, text: string, range: number): TextLabel
		local gui = Instance.new("BillboardGui")
		gui.Size, gui.StudsOffset, gui.MaxDistance =
			UDim2.fromOffset(290, 58), Vector3.new(0, 3, 0), range
		gui.Parent = p
		local l = Instance.new("TextLabel")
		l.Size, l.BackgroundTransparency, l.TextColor3, l.TextStrokeTransparency =
			UDim2.fromScale(1, 1), 1, ceramic, 0.4
		l.Font, l.TextSize, l.Text = Enum.Font.BuilderSansBold, 16, text
		l.Parent = gui
		return l
	end
	local function source(name: string, key: string, pos: Vector3, heavy: boolean): BasePart
		local p = shape(
			name,
			if heavy then Vector3.new(0.8, 2.5, 2.5) else Vector3.new(1.8, 0.6, 1.1),
			pos,
			copper
		)
		p.Shape = if heavy then Enum.PartType.Cylinder else Enum.PartType.Block
		p.CanCollide = false
		p:SetAttribute("NodeKey", key)
		p:SetAttribute("Resource", "Ammunition")
		p:SetAttribute("CombatSupply", true)
		p:SetAttribute("RefillFrom", pos + Vector3.new(0, 0, -1.5))
		if heavy then
			p:SetAttribute("MetalClass", "Heavy")
		end
		if key ~= "mission:warden-core" then
			shape("Reclaimer feed tray", Vector3.new(3, 0.4, 3), pos - Vector3.yAxis * 0.65, steel)
			for z = -1, 1 do
				local roller = shape(
					"Powered feed roller",
					Vector3.new(2.7, 0.22, 0.22),
					pos + Vector3.new(0, -0.35, z),
					copper
				)
				roller.Shape = Enum.PartType.Cylinder
				roller.CanCollide = false
				roller.CanQuery = false
			end
		end
		table.insert(
			self.sources,
			{ part = p, key = key, kind = "ammo", amount = 0, regrow = if heavy then 3 else 0.2 }
		)
		return p
	end
	-- Connected floor, with clear centre lanes and cover only at their edges.
	shape(
		"Loading Lane deck",
		Vector3.new(56, 3, 47),
		Vector3.new(0, -2, -79),
		Color3.fromRGB(103, 102, 91)
	).Material =
		Enum.Material.Concrete
	shape(
		"Separator Chamber deck",
		Vector3.new(56, 3, 58),
		Vector3.new(0, -2, -131),
		Color3.fromRGB(67, 77, 79)
	).Material =
		Enum.Material.Concrete
	for _, x in { -28, 28 } do
		shape("Facility perimeter", Vector3.new(1, 8, 105), Vector3.new(x, 3.5, -107), steel)
		for z = -60, -150, -18 do
			shape(
				"Copper service riser",
				Vector3.new(0.45, 10, 0.6),
				Vector3.new(x * 0.97, 4, z),
				copper
			)
		end
	end
	for _, z in { -57, -103, -158 } do
		shape("Facility lintel", Vector3.new(56, 1.2, 2), Vector3.new(0, 11, z), steel)
	end
	for _, x in { -17, 17 } do
		shape("Chamber rear wall", Vector3.new(22, 12, 1), Vector3.new(x, 5, -159), steel)
	end
	for _, z in { -64, -88, -111, -132 } do
		for _, x in { -1, 1 } do
			shape(
				"Recessed route stripe",
				Vector3.new(0.18, 0.04, 8),
				Vector3.new(x * 7, -0.46, z),
				if z < -103 then mint else copper
			).Material =
				Enum.Material.Neon
		end
	end
	local sign =
		shape("Loading Lane landmark", Vector3.new(12, 1.6, 0.4), Vector3.new(0, 8, -58), steel)
	label(sign, "02 / INDUSTRIAL LOADING LANE\nREMOVE FEED JAM • RESTORE THE LOADING LINE", 55)
	local chamberSign = shape(
		"Separator Chamber landmark",
		Vector3.new(14, 1.8, 0.4),
		Vector3.new(0, 9, -103),
		steel
	)
	label(chamberSign, "03 / SEPARATOR CHAMBER\nRESTART THE FACILITY", 65)
	-- Raised freight ribs frame a clear firing lane; chamber louvers change its silhouette.
	for _, z in { -69, -88, -112, -135 } do
		for _, x in { -23, 23 } do
			shape("Freight frame upright", Vector3.new(0.7, 13, 0.8), Vector3.new(x, 6, z), steel)
		end
		shape(
			"Freight bridge rib",
			Vector3.new(47, 0.7, 1),
			Vector3.new(0, 12.4, z),
			if z < -103 then ceramic else copper
		)
	end
	for z = -61, -98, -8 do
		for _, x in { -24, 24 } do
			shape(
				"Stacked freight cassette",
				Vector3.new(5, 4.5, 6),
				Vector3.new(x, 1.7, z),
				if x < 0 then copper else steel
			)
			for k = -1, 1 do
				local rib = shape(
					"Freight cassette rib",
					Vector3.new(0.14, 4.7, 6.1),
					Vector3.new(x + k * 1.6, 1.7, z),
					steel
				)
				rib.CanQuery = false
			end
		end
	end
	for z = -108, -155, -5 do
		shape("Separator ceiling louver", Vector3.new(55, 0.18, 1), Vector3.new(0, 14, z), steel)
	end
	for z = -60, -155, -5 do
		local seam = shape(
			"Industrial deck joint",
			Vector3.new(52, 0.02, 0.035),
			Vector3.new(0, -0.48, z),
			steel
		)
		seam.CanCollide, seam.CanQuery = false, false
	end
	for _, pos in
		{
			Vector3.new(-10, 1.2, -72),
			Vector3.new(11, 1.2, -87),
			Vector3.new(-12, 1.2, -118),
			Vector3.new(12, 1.2, -129),
		}
	do
		shape("Machine cover", Vector3.new(6, 3.3, 3), pos, steel)
		shape("Cover ceramic cap", Vector3.new(6.2, 0.25, 3.2), pos + Vector3.yAxis * 1.75, ceramic)
	end
	source("Lane scrap outlet A", "ammo:lane:a", Vector3.new(-17, 1, -65), false)
	source("Lane scrap outlet B", "ammo:lane:b", Vector3.new(17, 1, -84), false)
	source("Chamber scrap outlet A", "ammo:chamber:a", Vector3.new(-18, 1, -111), false)
	source("Chamber scrap outlet B", "ammo:chamber:b", Vector3.new(18, 1, -130), false)
	source("Chamber heavy flywheel", "ammo:chamber:heavy", Vector3.new(17, 1.5, -114), true)
	local coupling =
		source("Jammed feed coupling", "mission:feed", Vector3.new(-14.3, 2, -54), false)
	coupling:SetAttribute("OneShotSource", true)
	coupling:SetAttribute("Component", "Generator shaft obstruction")
	coupling:SetAttribute("CombatSupply", nil)
	local feedLabel = label(coupling, "HOLD E / REMOVE FEED JAM", 40)
	local drive =
		shape("Loading feed drive", Vector3.new(1, 4, 4), Vector3.new(-19, 3, -62), copper)
	drive.Shape, drive.CanCollide, drive.CanQuery = Enum.PartType.Cylinder, false, false
	local generator = require(script.Parent.Generator).build(part)
	for _, d in self.sources do
		if d.part:GetAttribute("CombatSupply") then
			d.part:SetAttribute("ExtractionLocked", true)
		end
	end
	local kit =
		shape("Induction kit locker", Vector3.new(2.5, 2, 2), Vector3.new(-18, 2, -90), ceramic)

	kit.Size = Vector3.new(4.8, 2.3, 2.6)
	kit.Color = steel
	local function casePiece(name, size, offset, color)
		local p = shape(name, size, kit.Position + offset, color)
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		return p
	end
	casePiece(
		"Induction case recessed lid",
		Vector3.new(4.5, 0.18, 2.3),
		Vector3.new(0, 1.2, 0),
		ceramic
	)
	for _, side in { -1, 1 } do
		casePiece(
			"Induction case reinforced end",
			Vector3.new(0.3, 2.6, 2.9),
			Vector3.new(side * 2.3, 0, 0),
			steel
		)
		casePiece(
			"Induction case locking latch",
			Vector3.new(0.35, 0.7, 0.18),
			Vector3.new(side * 1.5, 0.7, 1.4),
			copper
		)
	end
	casePiece(
		"Induction case carry handle",
		Vector3.new(1.5, 0.2, 0.25),
		Vector3.new(0, 1.5, 0),
		copper
	)
	local caseLamp = casePiece(
		"Induction case security lamp",
		Vector3.new(0.8, 0.12, 0.1),
		Vector3.new(0, 0.7, 1.4),
		amber
	)
	caseLamp.Material = Enum.Material.Neon
	local kitPrompt = Instance.new("ProximityPrompt")
	kitPrompt.KeyboardKeyCode, kitPrompt.MaxActivationDistance, kitPrompt.RequiresLineOfSight =
		Enum.KeyCode.F, 9, false
	kitPrompt.ActionText, kitPrompt.ObjectText, kitPrompt.Enabled =
		"Recover Induction kit", "Loading line reward / includes 180 Salvage fitting grant", false
	kitPrompt.Parent = kit
	local kitLabel = label(kit, "INDUCTION KIT / SECURITY LOCKED", 35)
	self.forge =
		shape("Lane maintenance Forge", Vector3.new(5, 2.5, 3), Vector3.new(-18, 1, -93), steel)
	shape(
		"Lane Forge ceramic top",
		Vector3.new(5.4, 0.25, 3.4),
		Vector3.new(-18, 2.4, -93),
		ceramic
	)
	label(self.forge, "MAINTENANCE FORGE / B\nFIT INDUCTION HERE", 30)
	local gate =
		shape("Separator access gate", Vector3.new(12, 14, 1.2), Vector3.new(0, 6.5, -103), steel)
	for _, x in { -17.25, 17.25 } do
		shape(
			"Separator security bulkhead",
			Vector3.new(22.5, 14, 1.2),
			Vector3.new(x, 6.5, -103),
			steel
		)
	end
	local gateText = label(gate, "SECURITY LOCKED\nCLEAR CONTRACT + FORGE INDUCTION", 55)
	local function makeEnemy(name: string, pos: Vector3, hp: number, kind: string): any
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = world
		local hull = shape(
			name .. " hull",
			if kind == "warden" then Vector3.new(8, 6, 4) else Vector3.new(3, 2.5, 2.7),
			pos,
			steel,
			m
		)
		hull.CanCollide = false
		m.PrimaryPart = hull
		local eye = shape(
			"Strip optic",
			Vector3.new(if kind == "warden" then 5 else 1.8, 0.32, 0.2),
			pos + Vector3.new(0, 0.4, if kind == "warden" then 2.1 else 1.4),
			amber,
			m
		)
		eye.Material = Enum.Material.Neon
		for _, side in { -1, 1 } do
			shape(
				"Ceramic machine cheek",
				Vector3.new(0.5, if kind == "warden" then 5 else 2.8, 2.8),
				pos + Vector3.new(side * (if kind == "warden" then 4.4 else 1.8), 0, 0),
				ceramic,
				m
			).CanCollide =
				false
			local bearing = shape(
				"Exposed copper bearing",
				Vector3.new(0.3, 2, 2),
				pos + Vector3.new(side * (if kind == "warden" then 4.8 else 2.2), 0, 0),
				copper,
				m
			)
			bearing.Shape, bearing.CanCollide = Enum.PartType.Cylinder, false
		end
		local e = {
			model = m,
			hull = hull,
			eye = eye,
			base = CFrame.new(pos),
			home = CFrame.new(pos),
			hp = hp,
			max = hp,
			kind = kind,
			nextAttack = 0,
			windup = 0,
			recovery = 0,
			stagger = 0,
			staggerReady = 0,
			hitAt = -10,
			deadAt = 0,
			components = {},
			shots = 0,
		}
		if kind == "carrier" then
			for _, side in { -1, 1 } do
				shape(
					"Carrier tracked chassis",
					Vector3.new(0.8, 1, 4),
					pos + Vector3.new(side * 1.9, -1.4, 0),
					steel,
					m
				).CanCollide =
					false
				for z = -1, 1 do
					local wheel = shape(
						"Carrier drive wheel",
						Vector3.new(0.22, 0.75, 0.75),
						pos + Vector3.new(side * 2.35, -1.4, z),
						copper,
						m
					)
					wheel.Shape, wheel.CanCollide = Enum.PartType.Cylinder, false
				end
			end
		elseif kind == "gunner" then
			shape(
				"Gunner twin barrel",
				Vector3.new(0.6, 0.6, 2.5),
				pos + Vector3.new(0.8, -0.4, 2.1),
				copper,
				m
			).CanCollide =
				false
			shape(
				"Gunner twin barrel",
				Vector3.new(0.6, 0.6, 2.5),
				pos + Vector3.new(-0.8, -0.4, 2.1),
				copper,
				m
			).CanCollide =
				false
		elseif kind == "warden" then
			for _, side in { -1, 1 } do
				shape(
					"Warden split press jaw",
					Vector3.new(1.2, 7, 2.2),
					pos + Vector3.new(side * 3.8, -2, 2.4),
					copper,
					m
				).CanCollide =
					false
				shape(
					"Warden press foot",
					Vector3.new(2.2, 0.7, 3.1),
					pos + Vector3.new(side * 3.8, -5, 2.4),
					ceramic,
					m
				).CanCollide =
					false
			end
			for j = 1, 5 do
				shape(
					"Warden vent blade",
					Vector3.new(5, 0.14, 0.5),
					pos + Vector3.new(0, j * 0.48 - 1.6, 2.2),
					ceramic,
					m
				).CanCollide =
					false
			end
		end
		e.label = label(hull, name, 65)
		m:SetAttribute("ContractEnemy", true)
		m:SetAttribute("RigVersion", "ProceduralMechanicalV2")
		local hook = Instance.new("BindableEvent")
		hook.Name = "AnimationCueRequested"
		hook.Parent = m

		table.insert(self.enemies, e)
		return e
	end
	local relays = {}
	for i = 1, 3 do
		local e =
			makeEnemy("Interlock Sentry " .. i, Vector3.new((i - 2) * 5, 3.2, -120), 36, "gunner")
		table.insert(relays, e)
	end
	local carrier = makeEnemy("Shield Carrier", Vector3.new(3, 3.2, -78), 144, "carrier")
	local gunner = makeEnemy("Loading Sentry", Vector3.new(-12, 4, -90), 108, "gunner")
	local boss = makeEnemy("Separator Warden", Vector3.new(10, 6, -142), 432, "warden")
	self.boss = boss
	boss.phase, boss.integrity = 1, 144
	boss.model:SetAttribute("BossPhase", 1)
	cue(boss.model, "Warden_Idle")
	local shutters = {}
	for _, side in { -1, 1 } do
		local plate = shape(
			"Warden central armour shutter",
			Vector3.new(2.5, 3.5, 0.5),
			boss.base.Position + Vector3.new(side * 1.3, -0.4, 3.5),
			ceramic,
			boss.model
		)
		plate.CanCollide = false
		table.insert(shutters, { part = plate, side = side })
	end
	local assembly = shape(
		"Warden central assembly",
		Vector3.new(3.6, 2.8, 0.6),
		boss.base.Position + Vector3.new(0, -0.4, 3.1),
		steel
	)
	assembly.CanCollide, assembly.CanQuery, assembly.Transparency = false, false, 1
	local core = source(
		"Warden magnetic core",
		"mission:warden-core",
		boss.base.Position + Vector3.new(0, -0.4, 3.55),
		true
	)
	core.Shape, core.Size, core.Material =
		Enum.PartType.Ball, Vector3.new(1.5, 1.5, 1.5), Enum.Material.Neon
	core.Color = mint
	core:SetAttribute("CombatSupply", nil)
	core:SetAttribute("QuestComponent", true)
	core:SetAttribute("Component", "Unique Warden core")
	core:SetAttribute("ExtractionLocked", true)
	core.CanQuery, core.Transparency = false, 1
	local coreLight = Instance.new("PointLight")
	coreLight.Color, coreLight.Range, coreLight.Brightness, coreLight.Parent = mint, 10, 0, core
	local annex = require(script.Parent.Aftermath).build(
		part,
		world,
		function(p: Player, key: string, a: number, b: number)
			reward(p, "contract:story:" .. key, a, b)
		end
	)
	self.annex = annex
	table.insert(
		self.sources,
		{ part = annex.brake, key = "mission:annex-lock", kind = "ammo", amount = 0, regrow = 0 }
	)
	local baffle = source("Heavy separator baffle", "mission:baffle", Vector3.new(0, 3, -100), true)
	baffle.Shape, baffle.Size, baffle.CanCollide =
		Enum.PartType.Block, Vector3.new(11, 6, 0.8), true
	baffle:SetAttribute("OneShotSource", true)
	baffle:SetAttribute("Component", "Separator transport baffle")
	baffle:SetAttribute("CombatSupply", nil)
	label(baffle, "HEAVY BAFFLE / INDUCTION REQUIRED\nREMOVE TO OPEN SEPARATOR", 45)
	function self.volleyTarget(aim: Vector3, index: number): Vector3
		if not self.baffleRemoved or self.relaysCleared then
			return aim
		end
		local live = {}
		for _, e in relays do
			if e.hp > 0 and (aim - e.hull.Position).Magnitude < 16 then
				table.insert(live, e.hull.Position)
			end
		end
		return if #live > 0 then live[(index - 1) % #live + 1] else aim
	end
	-- Two independent regulator functions, a fixed industrial assembly, no ragdoll.
	for _, side in { -1, 1 } do
		shape(
			"Separator support tower",
			Vector3.new(3, 13, 5),
			Vector3.new(side * 9, 5.5, -149),
			steel
		)
		for j = 1, 4 do
			shape(
				"Separator copper lamination",
				Vector3.new(3.4, 0.22, 5.4),
				Vector3.new(side * 9, 3 + j, -149),
				copper
			)
		end
	end
	shape("Separator overhead drive", Vector3.new(23, 2, 5), Vector3.new(0, 12, -149), ceramic)
	local rotor =
		shape("Separator rotor", Vector3.new(1.2, 7, 7), Vector3.new(-20, 6, -146), copper)
	rotor.Shape = Enum.PartType.Cylinder
	rotor.CFrame *= CFrame.Angles(0, math.pi / 2, 0)
	local rotorFins = {}
	for i = 1, 8 do
		local offset = CFrame.Angles(i * math.pi / 4, 0, 0) * CFrame.new(0.7, 2.3, 0)
		local fin =
			shape("Rotor mechanical index", Vector3.new(0.2, 1.1, 0.55), Vector3.zero, ceramic)
		fin.CFrame = rotor.CFrame * offset
		fin.CanCollide = false
		fin.CanQuery = false
		table.insert(rotorFins, { part = fin, offset = offset })
	end
	local function component(e: any, name: string, key: string, offset: Vector3, heavy: boolean)
		local p = shape(
			name,
			if heavy then Vector3.new(0.8, 2.6, 2.6) else Vector3.new(3.9, 3.6, 0.45),
			e.base.Position + offset,
			copper
		)
		p.Shape = if heavy then Enum.PartType.Cylinder else Enum.PartType.Block
		p.CanCollide = false
		p:SetAttribute("NodeKey", key)
		p:SetAttribute("Resource", "Ammunition")
		p:SetAttribute("OneShotSource", true)
		p:SetAttribute("Component", name)
		p:SetAttribute("ExtractionLocked", true)
		if heavy then
			p:SetAttribute("MetalClass", "Heavy")
		end
		table.insert(e.components, { part = p, offset = CFrame.new(offset), key = key })
		table.insert(self.sources, { part = p, key = key, kind = "ammo", amount = 0, regrow = 0 })
	end
	component(carrier, "Carrier shield plate", "component:shield", Vector3.new(0, 0, 1.8), false)
	component(boss, "Warden sweep regulator", "component:sweep", Vector3.new(-6, 0, 2), true)
	component(boss, "Warden press regulator", "component:press", Vector3.new(6, 0, 2), true)
	local terminal =
		shape("Separator restart terminal", Vector3.new(2, 3, 1.5), Vector3.new(0, 1, -136), steel)
	local prompt = Instance.new("ProximityPrompt")
	prompt.KeyboardKeyCode, prompt.MaxActivationDistance, prompt.RequiresLineOfSight =
		Enum.KeyCode.F, 9, false
	prompt.ActionText, prompt.ObjectText, prompt.Enabled =
		"Restart separator", "Disable the Warden", false
	prompt.Parent = terminal
	self.terminal = terminal
	local terminalText = label(terminal, "SEPARATOR OFFLINE", 35)
	local lamps = {}
	for z = -108, -150, -14 do
		for _, x in { -25, 25 } do
			local lamp = shape(
				"Facility status strip",
				Vector3.new(0.3, 4, 0.3),
				Vector3.new(x, 5, z),
				amber
			)
			lamp.Material = Enum.Material.Neon
			table.insert(lamps, lamp)
		end
	end
	local function alive(p: Player): BasePart?
		local c = p.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		return if h and h.Health > 0 then c:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	end
	local function resetEnemy(e: any)
		e.hp, e.windup, e.recovery, e.stagger, e.nextAttack = e.max, 0, 0, 0, os.clock() + 2
		e.base = e.home
		e.staggerReady = 0
		if e.warning then
			e.warning:Destroy()
			e.warning = nil
		end
		for _, v in e.model:GetDescendants() do
			if v:IsA("BasePart") then
				v.Transparency = 0
				v.CanQuery = not v:GetAttribute("CameraFade")
			end
		end
		for _, c in e.components do
			c.part:SetAttribute("Depleted", false)
			c.part:SetAttribute("ExtractionLocked", true)
			c.part.Transparency = 0
			c.part.CanQuery = true
		end
		e.model:SetAttribute("Health", e.hp)
	end
	local function rewardCrew(key: string, salvage: number, ferrite: number)
		for _, p in Players:GetPlayers() do
			reward(p, "contract:" .. self.cycle .. ":" .. key, salvage, ferrite)
		end
	end
	function self.begin()
		if self.started then
			return
		end
		self.started, self.stage = true, 1
		checkpoint.Enabled = true
		for _, p in Players:GetPlayers() do
			p.RespawnLocation = checkpoint
		end
		self.lastOccupied = os.clock()
	end
	kitPrompt.Triggered:Connect(function(player)
		local r = alive(player)
		if
			not self.securityCleared
			or self.laneCleared
			or not r
			or (r.Position - kit.Position).Magnitude > 9
		then
			return
		end
		self.laneCleared, self.stage = true, 2
		checkpoint.CFrame = CFrame.new(-18, 0, -96)
		kitPrompt.Enabled = false
		kitLabel.Text = "KIT SECURED / B AT MAINTENANCE FORGE"
		rewardCrew("lane", 180, 0)
	end)
	function self.extract(p: BasePart): boolean
		if p == annex.brake then
			return annex.extract()
		end
		if p == core then
			if boss.phase ~= 3 or core:GetAttribute("Depleted") then
				return false
			end
			boss.phase, boss.hp, boss.deadAt, boss.windup = 4, 0, os.clock(), 0
			boss.model:SetAttribute("BossPhase", 4)
			cue(boss.model, "Warden_Shutdown")
			if boss.warning then
				boss.warning:Destroy()
				boss.warning = nil
			end
			core:SetAttribute("Depleted", true)
			coreLight.Brightness = 0
			motion:FireAllClients({ kind = "mechanical", position = core.Position, shutdown = true })
			self.coreSecured, self.stage = true, 3
			prompt.Enabled = true
			prompt.ObjectText = "Unique core secured / restart the facility"
			terminalText.Text = "WARDEN SHUT DOWN\nF / POWER THE RESONANCE ANNEX"
			rewardCrew("core", 0, 0)
			motion:FireAllClients({
				kind = "impact",
				position = core.Position,
				normal = Vector3.zAxis,
				hit = true,
				heavy = true,
				disabled = true,
			})
			return true
		end
		if p == baffle then
			if not self.routeOpen or self.baffleRemoved then
				return false
			end
			self.baffleRemoved = true
			return true
		end
		if p == coupling then
			if not self.started or self.feedRestored then
				return false
			end
			self.feedRestored = true
			world:SetAttribute("FeedPowered", true)
			generator.start()
			feedLabel.Text = "LOADING LINE ONLINE / SCRAP FEEDS READY"
			for _, d in self.sources do
				if d.part:GetAttribute("CombatSupply") then
					d.part:SetAttribute("ExtractionLocked", false)
				end
			end
			TweenService:Create(
				drive,
				TweenInfo.new(1.2),
				{ CFrame = drive.CFrame * CFrame.Angles(math.pi, 0, 0) }
			):Play()
			return true
		end
		for _, e in self.enemies do
			for _, c in e.components do
				if p == c.part then
					if
						e.hp <= 0
						or p:GetAttribute("Depleted")
						or p:GetAttribute("ExtractionLocked")
					then
						return false
					end
					if e == boss then
						if boss.phase ~= 1 then
							return false
						end
						p:SetAttribute("Depleted", true)
						cue(
							boss.model,
							if c.key == "component:sweep"
								then "Warden_RegulatorLeft"
								else "Warden_RegulatorRight"
						)
						if
							boss.components[1].part:GetAttribute("Depleted")
							and boss.components[2].part:GetAttribute("Depleted")
						then
							boss.phase, boss.exposedAt = 2, os.clock()
							boss.model:SetAttribute("BossPhase", 2)
							cue(boss.model, "Warden_CompartmentOpen")
							assembly.CanQuery, assembly.Transparency = true, 0
						end
					end
					e.stagger = os.clock() + 2.8
					e.windup = 0
					if e.warning then
						e.warning:Destroy()
						e.warning = nil
					end
					e.model:SetAttribute("ComponentRemoved", p.Name)
					return true
				end
			end
		end
		return true
	end
	function self.hit(
		hit: RaycastResult,
		heavy: boolean,
		isWreck: boolean?
	): (boolean, number, string?)
		if
			hit.Instance == core
			or hit.Instance == assembly
			or hit.Instance:IsDescendantOf(boss.model)
		then
			if not self.relaysCleared or boss.phase == 4 then
				return true, 0, "WARDEN INTERLOCK"
			end
			if boss.phase == 1 then
				if heavy and os.clock() >= boss.staggerReady then
					boss.stagger, boss.staggerReady, boss.windup =
						os.clock() + 2.8, os.clock() + 6, 0
					if boss.warning then
						boss.warning:Destroy()
						boss.warning = nil
					end
				end
				return true, 0, "EXTRACT BOTH SIDE REGULATORS / RECOVERY WINDOW"
			elseif boss.phase == 2 then
				if hit.Instance ~= assembly then
					return true, 0, "AIM AT THE EXPOSED CENTRAL ASSEMBLY"
				end
				local damage =
					math.min(boss.integrity, if isWreck then 108 else if heavy then 72 else 36)
				boss.integrity -= damage
				assembly.Material = Enum.Material.CorrodedMetal
				assembly.Color = Color3.fromRGB(111, 132, 141)
				boss.model:SetAttribute("CompartmentIntegrity", boss.integrity)
				boss.hitAt = os.clock()
				if boss.integrity == 0 then
					boss.phase = 3
					boss.model:SetAttribute("BossPhase", 3)
					cue(boss.model, "Warden_CoreExposed")
					assembly.CanQuery, assembly.Transparency = false, 1
					core.Transparency, core.CanQuery = 0, true
					core:SetAttribute("ExtractionLocked", false)
					coreLight.Brightness = 1.5
				end
				return true,
					damage,
					if boss.phase == 3
						then "EXTRACT THE MAGNETIC CORE / HOLD E"
						else "CENTRAL ASSEMBLY FRACTURED"
			else
				return true, 0, "EXTRACT THE CORE / PROJECTILES CANNOT SHUT IT DOWN"
			end
		end
		for _, e in self.enemies do
			local belongs = hit.Instance:IsDescendantOf(e.model)
			for _, c in e.components do
				if hit.Instance == c.part then
					belongs = true
				end
			end
			if belongs and e == boss then
				return true, 0, "EXTRACT THE REGULATORS"
			end
			if belongs then
				if
					e.hp <= 0
					or not self.started
					or not self.feedRestored
					or (e == boss and (not self.routeOpen or not self.relaysCleared))
					or (e ~= boss and e ~= carrier and e ~= gunner and not self.baffleRemoved)
				then
					return true, 0, "SECURITY LOCKED"
				end
				local now = os.clock()
				local protected = false
				if e == carrier then
					protected = not e.components[1].part:GetAttribute("Depleted")
						and hit.Instance == e.components[1].part
				elseif e == gunner then
					protected = carrier.hp > 0
						and not carrier.components[1].part:GetAttribute("Depleted")
						and (carrier.hull.Position - e.hull.Position).Magnitude < 18
				elseif e == boss then
					protected = now > e.recovery
						and now > e.stagger
						and not e.components[1].part:GetAttribute("Depleted")
				end
				local damage = if isWreck
					then 108
					else if protected and not heavy then 6 else if heavy then 72 else 36
				local interrupted = heavy and now >= e.staggerReady
				if interrupted then
					e.stagger = now + 2.8
					e.staggerReady = now + 6
					e.windup = 0
					if e.warning then
						e.warning:Destroy()
						e.warning = nil
					end
				end
				damage = math.min(e.hp, damage)
				e.hp -= damage
				e.hitAt = now
				e.model:SetAttribute("Health", e.hp)
				if e.hp == 0 then
					if e.warning then
						e.warning:Destroy()
						e.warning = nil
					end
					local allDown = true
					for _, relay in relays do
						if relay.hp > 0 then
							allDown = false
						end
					end
					self.relaysCleared = allDown
					if e ~= boss then
						wrecks.spawn(e.model, e.hull)
					end
					e.deadAt = now
					e.windup = 0
					for _, c in e.components do
						c.part:SetAttribute("Depleted", true)
						c.part.Transparency = 1
						c.part.CanQuery = false
					end
					if e == boss then
						self.stage = 3
						prompt.ObjectText = "Warden disabled • claim facility reward"
						prompt.Enabled = true
						terminalText.Text = "WARDEN DISABLED\nF / RESTART THE SEPARATOR"
					elseif (e == carrier or e == gunner) and carrier.hp == 0 and gunner.hp == 0 then
						self.securityCleared = true
						kitPrompt.Enabled = true
						caseLamp.Color = mint
						kitLabel.Text = "SECURITY DISABLED / F TO RECOVER KIT"
					end
				end
				return true,
					damage,
					if e.hp == 0
						then e.model.Name .. " DISABLED"
						elseif interrupted then "HEAVY INTERRUPTION"
						elseif heavy then "HEAVY IMPACT"
						elseif protected then "ARMOURED • FLANK OR EXTRACT"
						else "CONFIRMED HIT"
			end
		end
		return false, 0, nil
	end
	prompt.Triggered:Connect(function(p)
		local r = alive(p)
		if not r or (r.Position - terminal.Position).Magnitude > 9 then
			return
		end
		if self.complete then
			-- Shared encounter reset requires the whole living crew at the terminal.
			for _, other in Players:GetPlayers() do
				local rr = alive(other)
				if not rr or (rr.Position - terminal.Position).Magnitude > 12 then
					terminalText.Text = "REPLAY / BRING THE CREW TO THIS TERMINAL"
					return
				end
			end
			self.cycle += 1
			for _, other in Players:GetPlayers() do
				other:SetAttribute("V2InductionOwned", false)
			end
			for _, item in world:GetChildren() do
				if item:IsA("BasePart") and item.Name == "Loaded metal" then
					item:Destroy()
				end
			end
			generator.stop()
			world:SetAttribute("FeedPowered", false)
			boss.phase, boss.integrity = 1, 144
			boss.model:SetAttribute("BossPhase", 1)
			assembly.CanQuery, assembly.Transparency = false, 1
			core.Transparency, core.CanQuery = 1, false
			core:SetAttribute("Depleted", false)
			core:SetAttribute("ExtractionLocked", true)
			self.routeOpen, self.feedRestored, self.securityCleared = false, false, false
			self.baffleRemoved, self.relaysCleared = false, false
			baffle:SetAttribute("Depleted", false)
			baffle.Transparency, baffle.CanQuery, baffle.CanCollide = 0, true, true
			coupling:SetAttribute("Depleted", false)
			coupling.Transparency, coupling.CanQuery = 0, true
			feedLabel.Text = "HOLD E / REMOVE FEED JAM"
			kitPrompt.Enabled = false
			caseLamp.Color = amber
			kitLabel.Text = "INDUCTION KIT / SECURITY LOCKED"
			for _, d in self.sources do
				if d.part:GetAttribute("CombatSupply") then
					d.part:SetAttribute("ExtractionLocked", true)
				end
			end
			gateText.Text = "SECURITY LOCKED\nCLEAR CONTRACT + FORGE INDUCTION"
			checkpoint.CFrame = CFrame.new(0, 0, -55)
			self.complete = false
			self.laneCleared = false
			self.stage = 1
			for _, e in self.enemies do
				resetEnemy(e)
			end
			gate.Position = Vector3.new(0, 6.5, -103)
			gate.Color = steel
			for _, other in Players:GetPlayers() do
				if other.Character then
					other.Character:PivotTo(CFrame.new(0, 4, -61))
				end
			end
			prompt.Enabled = false
			prompt.ActionText = "Restart separator"
			for _, l in lamps do
				l.Color = amber
			end
			terminalText.Text = "SEPARATOR OFFLINE"
		elseif boss.hp <= 0 then
			self.complete = true
			self.stage = 4
			annex.unlock()
			for _, l in lamps do
				l.Color = mint
			end
			rewardCrew("restart", 90, 0)
			terminalText.Text =
				"ANNEX OPEN / EXPLORE BEYOND THE WARDEN\nF / OPTIONAL REPLAY • CORE RETAINED / REPLAY RESETS GEAR"
			prompt.ActionText, prompt.ObjectText =
				"Replay contract", "Whole crew required • Rusthand restart"
		end
	end)
	local function attack(e: any, target: Vector3, now: number)
		e.shots += 1
		cue(
			e.model,
			if e == boss
				then (if boss.phase == 2
					then (if e.shots % 2 == 0 then "Warden_CrossSweep" else "Warden_InductionLance")
					else if e.shots % 2 == 0 then "Warden_Press" else "Warden_Sweep")
				else "Robot_Attack"
		)
		e.windup = now
			+ (
				if e == boss
					then (if boss.phase == 2 then 1.1 else 1.35)
					else if e == carrier then 1.0 else 0.85
			)
		e.target = target
		e.attackCycle = self.cycle
		local warning = shape(
			"Committed machine attack",
			Vector3.new(
				if e == boss and boss.phase >= 2
					then (if e.shots % 2 == 0 then 24 else 5)
					elseif e == carrier then 8
					elseif e == boss and e.shots % 2 == 0 and not e.components[1].part:GetAttribute(
						"Depleted"
					) then 19
					else 8,
				0.06,
				if e == boss and boss.phase == 2
					then (if e.shots % 2 == 0 then 5 else 24)
					elseif e == gunner then 18
					else if e == boss
							and not e.components[2].part:GetAttribute("Depleted")
						then 15
						else 7
			),
			Vector3.new(target.X, -0.42, target.Z),
			amber
		)
		warning.Material, warning.Transparency, warning.CanCollide, warning.CanQuery =
			Enum.Material.Neon, 0.62, false, false
		motion:FireAllClients({ kind = "mechanical", position = e.eye.Position, attack = true })
		e.warning = warning
		e.model:SetAttribute(
			"AttackPattern",
			if e == boss
				then (if boss.phase == 2
					then (if e.shots % 2 == 0 then "Cross sweep" else "Induction lane")
					else (if e.shots % 2 == 0 then "Press" else "Sweep"))
				else "Shot"
		)
		local edge = Instance.new("SelectionBox")
		edge.Adornee, edge.LineThickness, edge.Color3, edge.SurfaceTransparency, edge.Parent =
			warning, 0.04, amber, 1, warning
		local at = Instance.new("Attachment")
		at.Parent = e.eye
		local b = Instance.new("Attachment")
		b.Parent = warning
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = at, b
		beam.Width0, beam.Width1, beam.Color, beam.FaceCamera =
			0.05, 0.05, ColorSequence.new(amber), true
		beam.Parent = warning
		Debris:AddItem(at, 2.5)
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/electronicpingshort.wav"
		s.Volume = 0.2
		s.PlaybackSpeed = if e == boss then 0.7 else 1.2
		s.Parent = warning
		s:Play()
		Debris:AddItem(warning, 2.5)
	end
	function self.step(now: number, dt: number)
		generator.step(now, dt)
		for _, v in shutters do
			local open = if boss.phase >= 2
				then math.clamp((now - (boss.exposedAt or now)) / 1.2, 0, 1)
				else 0
			v.part.CFrame = boss.hull.CFrame
				* CFrame.new(v.side * (1.3 + open * 2.3), -0.4, 3.5)
				* CFrame.Angles(0, v.side * open * 0.8, 0)
		end
		assembly.CFrame = boss.hull.CFrame * CFrame.new(0, -0.4, 3.1)
		if not core:GetAttribute("Depleted") then
			core.CFrame = boss.hull.CFrame * CFrame.new(0, -0.4, 3.55) * CFrame.Angles(0, now, 0)
		end
		-- The encounter boundary also covers routes around the dock walls.
		-- A local physics/camera shortcut cannot activate the next room early.
		local authorizedCrew = false
		for _, p in Players:GetPlayers() do
			local owns = p:GetAttribute("V2InductionOwned") == true
			authorizedCrew = authorizedCrew or owns
			local boundary = if not self.started
				then -57
				elseif not self.laneCleared or not owns then -103
				elseif not self.baffleRemoved then -104
				else nil
			local r = alive(p)
			if boundary and r and r.Position.Z < boundary then
				p.Character:PivotTo(CFrame.new(0, 4, boundary + 4))
				r.AssemblyLinearVelocity = Vector3.zero
			end
		end
		if self.laneCleared and authorizedCrew and not self.routeOpen then
			self.routeOpen = true
			gateText.Text = "ACCESS GRANTED / INDUCTION VERIFIED"
			gate.Color = mint
			TweenService:Create(gate, TweenInfo.new(1.3), { Position = Vector3.new(0, 21.5, -103) })
				:Play()
			local sound = Instance.new("Sound")
			sound.SoundId, sound.Volume, sound.Parent =
				"rbxasset://sounds/electronicpingshort.wav", 0.3, gate
			sound:Play()
			Debris:AddItem(sound, 2)
		end
		if not self.started then
			return
		end
		local occupied = false
		for _, p in Players:GetPlayers() do
			local r = alive(p)
			if r and r.Position.Z < (if self.laneCleared then -105 else -57) then
				occupied = true
			end
		end
		if occupied then
			self.lastOccupied = now
		elseif now - self.lastOccupied > 8 and not self.complete then
			for _, e in self.enemies do
				e.windup = 0
				if e.warning then
					e.warning:Destroy()
					e.warning = nil
				end
			end
			self.lastOccupied = now
		end

		if self.complete then
			rotor.CFrame *= CFrame.Angles(dt * 0.8, 0, 0)
			for _, f in rotorFins do
				f.part.CFrame = rotor.CFrame * f.offset
			end
			return
		end
		for _, e in self.enemies do
			local enabled = if e == boss
				then self.routeOpen and self.baffleRemoved and self.relaysCleared
				elseif e == carrier or e == gunner then self.feedRestored
					and not self.securityCleared
				else self.routeOpen and self.baffleRemoved and not self.relaysCleared
			local target: BasePart? = nil
			for _, p in Players:GetPlayers() do
				local r = alive(p)
				if
					r
					and r.Position.Z < (if e == boss or (e ~= carrier and e ~= gunner)
						then -105
						else -57)
					and r.Position.Z > (if e == boss or (e ~= carrier and e ~= gunner)
						then -158
						else -103)
					and Combat.clear(e.eye.Position, r.Position, { e.model, p.Character :: Model })
				then
					if
						not target
						or (r.Position - e.hull.Position).Magnitude
							< (target.Position - e.hull.Position).Magnitude
					then
						target = r
					end
				end
			end
			if e == carrier and target and e.hp > 0 and now > e.stagger and e.windup == 0 then
				local speed = if e.components[1].part:GetAttribute("Depleted") then 4.5 else 3.2
				local dz =
					math.clamp(target.Position.Z - e.base.Position.Z, -dt * speed, dt * speed)
				local dx =
					math.clamp(target.Position.X - e.base.Position.X, -dt * speed, dt * speed)
				e.base = CFrame.new(
					math.clamp(e.base.X + dx, -17, 14),
					e.base.Y,
					math.clamp(e.base.Z + dz, -87, -69)
				) * e.base.Rotation
			end
			if target and e.hp > 0 and e.windup == 0 and now > e.stagger then
				local flat = Vector3.new(target.Position.X, e.base.Y, target.Position.Z)
				if (flat - e.base.Position).Magnitude > 0.1 then
					e.base = e.base:Lerp(
						CFrame.lookAt(e.base.Position, flat) * CFrame.Angles(0, math.pi, 0),
						1 - math.exp(-4 * dt)
					)
				end
			end
			local fall = if e.hp <= 0 then math.clamp((now - e.deadAt) / 0.7, 0, 1) else 0
			local kick = math.exp(-math.max(0, now - e.hitAt) * 12)
				* math.sin((now - e.hitAt) * 28)
				* 0.15
			if e.hp > 0 or e == boss then
				e.model:PivotTo(
					e.base
						* CFrame.new(
							0,
							-fall * 1.8
								+ (
									if e.windup > now
										then math.sin((e.windup - now) * 2) * 0.3
										else 0
								),
							0
						)
						* CFrame.Angles(fall * 0.6, 0, kick + fall * 0.3)
				)
			end
			if fall >= 1 then
				for _, v in e.model:GetDescendants() do
					if v:IsA("BasePart") then
						v.CanQuery = false
					end
				end
			end
			for _, c in e.components do
				if not c.part:GetAttribute("Depleted") then
					c.part.CFrame = e.hull.CFrame * c.offset
				end
				if e == boss then
					c.part.Material = Enum.Material.Metal
					c.part.Color = if now < e.recovery or now < e.stagger
						then Color3.fromRGB(103, 187, 220)
						else copper
				end
				c.part:SetAttribute(
					"ExtractionLocked",
					not enabled
						or e.hp <= 0
						or (e == boss and boss.phase ~= 1)
						or (now > e.recovery and now > e.stagger)
				)
			end
			(e.label.Parent :: BillboardGui).Enabled = enabled and e.hp > 0
			e.label.Text = if e == boss and boss.phase == 3
				then "CORE EXPOSED / HOLD E TO EXTRACT"
				elseif e == boss and boss.phase == 2 then "CENTRAL ASSEMBLY / "
					.. boss.integrity
					.. " INTEGRITY"
				elseif
					e == boss and boss.phase == 1
				then "SIDE REGULATORS / EXTRACT DURING RECOVERY"
				elseif e.hp <= 0 then e.model.Name .. " / DISABLED"
				elseif not enabled then e.model.Name .. " / STANDBY"
				elseif now < e.stagger then e.model.Name .. " / INTERRUPTED"
				elseif e.windup > 0 then "ATTACK LOCKED / MOVE OFF AMBER"
				elseif now < e.recovery then "MOUNTS EXPOSED / PULL OR LAUNCH"
				else e.model.Name .. " / " .. e.hp .. " HP"
			e.eye.Color = if e.hp <= 0
				then steel
				elseif now < e.stagger or now < e.recovery then mint
				else amber
			e.model:SetAttribute("Health", e.hp)
			e.model:SetAttribute(
				"MotionState",
				if e.hp <= 0
					then "defeated"
					elseif now < e.stagger then "staggered"
					elseif e.windup > 0 then "windup"
					elseif now < e.recovery then "recovery"
					else "tracking"
			)
			if e.windup > 0 and (now < e.stagger or not enabled or e.hp <= 0) then
				e.windup = 0
				if e.warning then
					e.warning:Destroy()
				end
			end
			if e.windup > 0 and now >= e.windup then
				e.windup = 0
				e.recovery = now
					+ (if e == boss then (if boss.phase == 2 then 1.4 else 1.8) else 1.45)
				e.nextAttack = now
					+ (
						if e == boss
							then (if boss.phase == 2 then 1.8 else 2.5)
							else if e == carrier then 2.4 else 1.8
					)
				local warning = e.warning
				if warning and warning.Parent then
					for _, p in Players:GetPlayers() do
						local r = alive(p)
						if r then
							local delta = r.Position - warning.Position
							if
								math.abs(delta.X) < warning.Size.X / 2
								and math.abs(delta.Z) < warning.Size.Z / 2
								and math.abs(delta.Y) < 6
							then
								if
									Combat.clear(
										e.eye.Position,
										r.Position,
										{ e.model, p.Character :: Model }
									)
								then
									(p.Character:FindFirstChildOfClass("Humanoid") :: Humanoid):TakeDamage(
										if e == boss
											then (if boss.phase == 3 then 12 else 24)
											else 14
									)
								end
							end
						end
					end
					motion:FireAllClients({
						kind = "impact",
						position = warning.Position,
						normal = Vector3.yAxis,
						hit = true,
						heavy = e == boss,
					})
					warning:Destroy()
				end
			end
			if
				enabled
				and e.hp > 0
				and target
				and e.windup == 0
				and now >= e.nextAttack
				and now >= e.stagger
			then
				attack(e, target.Position, now)
				-- Each committed warning stays readable; pressure comes from supply positions.
			end
		end
	end
	return self
end
return Contract

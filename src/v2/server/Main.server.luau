--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Combat = require(script.Parent.Combat)
local Body = require(game.ReplicatedStorage.GravityFoundryShared.MetalBody)
local Economy = require(script.Parent.Economy)
local Scavenger = require(script.Parent.Scavenger)
local Gear = require(game.ReplicatedStorage.GravityFoundryShared.Gear)
local Profiles = require(game.ReplicatedStorage.GravityFoundryShared.MagneticProfiles)
local Motion = require(game.ReplicatedStorage.GravityFoundryShared.Motion)
local Targeting = require(game.ReplicatedStorage.GravityFoundryShared.Targeting)
local motion = Instance.new("RemoteEvent")
motion.Name = "V2Motion"
motion.Parent = game.ReplicatedStorage.GravityFoundryShared
local function animate(p: Player, kind: string, target: Vector3?, metal: BasePart?, tier: number)
	motion:FireAllClients({
		actor = p,
		kind = kind,
		target = target,
		metal = metal,
		tier = tier,
		time = workspace:GetServerTimeNow(),
	})
end
local arena = require(script.Parent.World).build()
local part, world = arena.part, arena.world
local processing = require(script.Parent.Processing).build(part)
local remote = Instance.new("RemoteEvent")
remote.Name = "V2Action"
remote.Parent = game.ReplicatedStorage.GravityFoundryShared
local steel, copper, jade, cream =
	Color3.fromRGB(40, 54, 59),
	Color3.fromRGB(151, 112, 78),
	Color3.fromRGB(131, 191, 178),
	Color3.fromRGB(215, 211, 199)
local forge = part("Forge bench", Vector3.new(7, 3, 4), CFrame.new(-19, 1.4, 9), steel)
part("Ceramic work surface", Vector3.new(8, 0.3, 5), CFrame.new(-19, 3.1, 9), cream)
for _, x in { -1, 1 } do
	part("Forge clamp jaw", Vector3.new(0.8, 2, 2), CFrame.new(-19 + x * 2, 4.2, 9), copper)
	part("Bench foot", Vector3.new(1, 1, 5), CFrame.new(-19 + x * 2.5, -0.1, 9), steel)
end
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Open Forge"
prompt.ObjectText = "Maintenance Forge"
prompt.KeyboardKeyCode = Enum.KeyCode.B
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = forge
local deposits: { any } = {}
table.insert(
	deposits,
	{ part = arena.supply, key = "ammo:recycler", kind = "ammo", amount = 0, regrow = 12 }
)
table.insert(
	deposits,
	{ part = processing.source, key = "heavy:flywheel", kind = "salvage", amount = 5, regrow = 12 }
)
for i, p in arena.deposits do
	table.insert(
		deposits,
		{ part = p, key = "scrap:" .. i, kind = "salvage", amount = 5, regrow = 20 }
	)
end
for i = 1, 3 do
	local pos = Vector3.new(28 + (i - 2) * 1.8, 3.05, 13)
	local p = part(
		"Ferrite seam " .. i,
		Vector3.new(0.8, 1.6, 0.8),
		CFrame.new(pos) * CFrame.Angles(0, 0, -0.25),
		Color3.fromRGB(108, 47, 39),
		Enum.Material.Slate
	)
	p.Shape, p.Material = Enum.PartType.Cylinder, Enum.Material.Metal
	p:SetAttribute("Resource", "Ferrite")
	p:SetAttribute("CurrencyOnly", true)
	p:SetAttribute("NodeKey", "ferrite:" .. i)
	for j = 1, 3 do
		local rib = part(
			"Ferrite mineral rib",
			Vector3.new(0.2, 0.15, 3.1),
			p.CFrame * CFrame.new(0, j * 0.5 - 0.9, 0),
			copper
		)
		rib.CanCollide = false
		rib.CanQuery = false
	end
	table.insert(
		deposits,
		{ part = p, key = "ferrite:" .. i, kind = "ferrite", amount = 2, regrow = 30 }
	)
end
for _, d in deposits do
	d.part:SetAttribute("NodeKey", d.key)
	d.part:SetAttribute(
		"Resource",
		if d.kind == "ferrite"
			then "Ferrite"
			elseif d.kind == "ammo" then "Ammunition"
			else "Salvage"
	)
end
local enemy = Instance.new("Model")
enemy.Name = "Inspection Sentry"
enemy.Parent = world
local enemyOrigin = Vector3.new(15, 4, -36)
local function enemyPart(
	name: string,
	size: Vector3,
	offset: Vector3,
	color: Color3,
	shape: Enum.PartType?
): Part
	local p = part(name, size, CFrame.new(enemyOrigin + offset), color)
	p.CanCollide = false
	p.Shape = shape or Enum.PartType.Block
	p.Parent = enemy
	return p
end
local hull =
	enemyPart("Sentry hull", Vector3.new(3.5, 2.5, 2.8), Vector3.zero, steel, Enum.PartType.Ball)
enemy.PrimaryPart = hull
local eye = enemyPart("Sentry optic", Vector3.new(1.8, 0.6, 0.2), Vector3.new(0, 0.2, 1.35), jade)
eye.Material = Enum.Material.Neon
local attackLight = Instance.new("PointLight")
attackLight.Color, attackLight.Range, attackLight.Brightness = Color3.fromRGB(240, 174, 73), 9, 0
attackLight.Parent = eye
local statusGui = Instance.new("BillboardGui")
statusGui.Name, statusGui.Size, statusGui.StudsOffset =
	"SentryStatus", UDim2.fromOffset(220, 44), Vector3.new(0, 3.3, 0)
statusGui.MaxDistance, statusGui.AlwaysOnTop = 44, false
statusGui.Parent = hull
local statusText = Instance.new("TextLabel")
statusText.Size, statusText.BackgroundTransparency = UDim2.fromScale(1, 1), 1
statusText.Font, statusText.TextSize = Enum.Font.BuilderSansBold, 16
statusText.TextColor3, statusText.TextStrokeTransparency = cream, 0.4
statusText.Parent = statusGui
for _, side in { -1, 1 } do
	enemyPart(
		"Laminated shoulder",
		Vector3.new(1, 2.5, 2),
		Vector3.new(side * 2.4, 0, 0),
		copper,
		Enum.PartType.Cylinder
	)
	enemyPart("Cast jaw", Vector3.new(0.6, 3, 1), Vector3.new(side * 2, -1, 1.5), cream)
	enemyPart("Lower strut", Vector3.new(0.4, 2, 0.4), Vector3.new(side * 1, -2, 0), steel)
end
-- Faceted protective castings, service cheeks and rear cooling stack.
for _, side in { -1, 1 } do
	local hood = Instance.new("WedgePart")
	hood.Name = "Sentry sloped sensor armour"
	hood.Size = Vector3.new(1.6, 1.3, 2.8)
	hood.CFrame = CFrame.new(enemyOrigin + Vector3.new(side * 1.1, 0.95, -0.1))
		* CFrame.Angles(0, 0, side * 0.20)
	hood.Anchored, hood.CanCollide, hood.CanTouch = true, false, false
	hood.Color, hood.Material = steel, Enum.Material.Metal
	hood.Parent = enemy
	enemyPart(
		"Sentry ceramic service cheek",
		Vector3.new(0.45, 1.2, 0.8),
		Vector3.new(side * 1.65, -0.3, 1.1),
		cream
	)
	enemyPart(
		"Sentry bearing cap",
		Vector3.new(0.16, 1.25, 1.25),
		Vector3.new(side * 2.85, 0, 0),
		copper,
		Enum.PartType.Cylinder
	)
end
for i = 1, 4 do
	enemyPart(
		"Sentry rear cooling fin",
		Vector3.new(0.16, 1.5, 0.7),
		Vector3.new(-0.75 + i * 0.3, 0, -1.45),
		steel
	)
end
-- Industrial sensor crown and stabiliser arms articulate as part of the body.
enemyPart("Sensor crown", Vector3.new(2.4, 0.45, 1.4), Vector3.new(0, 1.7, 0.2), steel)
enemyPart("Crown ceramic cap", Vector3.new(1.7, 0.18, 1.1), Vector3.new(0, 1.98, 0.2), cream)
for _, side in { -1, 1 } do
	enemyPart(
		"Sensor side bearing",
		Vector3.new(0.4, 0.9, 0.9),
		Vector3.new(side * 1.65, 0.65, 1.15),
		copper,
		Enum.PartType.Cylinder
	)
	enemyPart(
		"Stabiliser outrigger",
		Vector3.new(1.8, 0.45, 0.7),
		Vector3.new(side * 3.3, -1.3, -0.1),
		steel
	)
	enemyPart("Stabiliser shoe", Vector3.new(0.8, 0.35, 1.5), Vector3.new(side * 4, -1.6, 0), cream)
	enemyPart(
		"Field coil housing",
		Vector3.new(0.35, 1.4, 1.4),
		Vector3.new(side * 2.9, 0, 0),
		steel,
		Enum.PartType.Cylinder
	)
	enemyPart(
		"Field coil copper ring",
		Vector3.new(0.18, 1.05, 1.05),
		Vector3.new(side * 3.1, 0, 0),
		copper,
		Enum.PartType.Cylinder
	)
end
local enemyHP, enemyGeneration, respawnAt = 108, 1, 0
local enemyHitAt, defeatedAt, aimUntil = -10, -10, 0
local enemyAim: Vector3? = nil
local sentryYaw, sentryFiredAt, sentryOffset = 0, -10, 0
local staggerUntil = 0
local participants: { [Player]: boolean } = {}
local states: { [Player]: any } = {}
local contract: any = nil
local lastAttack, lastBroadcast = 0, 0
local function root(p: Player): BasePart?
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return if h and h.Health > 0 and r and r:IsA("BasePart") then r else nil
end
local function stats(s: any): (number, number)
	return if s.equipped == 2 then 4 else 2, if s.equipped == 2 then 24 else 18
end
local function storedSlots(s: any): number
	for _, metal in s.held do
		if metal:GetAttribute("Wreck") then
			return (if s.equipped == 2 then 4 else 2)
		end
	end
	return #s.held
end
local function nearForge(p: Player): boolean
	local r = root(p)
	return r ~= nil
		and (
			(r.Position - forge.Position).Magnitude <= 12
			or (contract and (r.Position - contract.forge.Position).Magnitude <= 12)
		)
end
local function sync(p: Player, message: string?, reward: any?)
	local s = states[p]
	if not s then
		return
	end
	local capacity, reach = stats(s)
	p:SetAttribute("V2Salvage", s.ledger.salvage)
	p:SetAttribute("V2Ferrite", s.ledger.ferrite)
	p:SetAttribute("V2Stored", storedSlots(s))
	p:SetAttribute("V2Equipment", s.equipped)
	p:SetAttribute("V2InductionOwned", s.ledger.induction)
	p:SetAttribute("V2DroneUnlocked", s.droneUnlocked)
	p:SetAttribute("V2DroneActive", s.droneActive)
	local depleted = {}
	local heavyStored = 0
	for _, metal in s.held do
		if metal:GetAttribute("MetalClass") == "Heavy" then
			heavyStored += 1
		end
	end
	for key, ready in s.cooldowns do
		if ready > os.clock() then
			depleted[key] = ready - os.clock()
		end
	end
	remote:FireClient(p, {
		reward = reward,
		salvage = s.ledger.salvage,
		ferrite = s.ledger.ferrite,
		volleyReadyAt = s.volleyReadyAt,
		volleyCharging = s.volley ~= nil,
		stored = storedSlots(s),
		pieces = #s.held,
		wreckLoaded = s.held[1] ~= nil and s.held[1]:GetAttribute("Wreck") == true,
		learnedExtraction = s.learnedExtraction,
		learnedLaunch = s.learnedLaunch,
		tutorialStage = s.tutorialStage,
		capacity = capacity,
		reach = reach,
		hits = s.hits,
		kills = s.kills,
		owned = s.ledger.induction,
		inductionKit = s.ledger.inductionKit,
		inductionCost = Economy.inductionCost,
		feedRestored = if contract then contract.feedRestored else false,
		securityCleared = if contract then contract.securityCleared else false,
		routeOpen = if contract then contract.routeOpen else false,
		baffleRemoved = if contract then contract.baffleRemoved else false,
		relaysCleared = if contract then contract.relaysCleared else false,
		equipped = s.equipped,
		forge = s.forge,
		nearForge = nearForge(p),
		enemyHP = enemyHP,
		depleted = depleted,
		message = message,
		droneUnlocked = s.droneUnlocked,
		droneActive = s.droneActive,
		droneCollections = s.droneCollections,
		droneReach = if s.droneCollections >= 3 then 10 else 8,
		processingReleased = processing.released,
		processingActive = processing.active,
		heavyStored = heavyStored,
		nextMetal = if s.held[1] and s.held[1]:GetAttribute("Wreck")
			then "ROBOT WRECK"
			elseif s.held[1] and s.held[1]:GetAttribute("MetalClass") == "Heavy" then "HEAVY"
			else "LIGHT",
		introRecovered = arena.deposits[1]:GetAttribute("Depleted") == true,
		sweepRemoved = if contract
			then contract.boss.components[1].part:GetAttribute("Depleted")
			else false,
		bossPhase = if contract then contract.boss.phase else 1,
		coreSecured = if contract then contract.coreSecured else false,
		annexReleased = if contract then contract.annex.released else false,
		researchComplete = if contract then contract.annex.complete else false,
		atlasCalibrated = if contract then contract.annex.atlasCalibrated else false,
		contractStage = if contract then contract.stage else 0,
		contractCycle = if contract then contract.cycle else 1,
	})
end
local wrecks = require(script.Parent.Wrecks).build(world, deposits, motion)
contract = require(script.Parent.Contract).build(
	part,
	world,
	motion,
	function(p: Player, key: string, salvage: number, ferrite: number)
		local s = states[p]
		if not s then
			return
		end
		if key:match(":atlas$") then
			s.ledger.atlasCalibrated = true
			p:SetAttribute("V2AtlasCalibrated", true)
		elseif key:match(":core$") then
			s.ledger.wardenCore = true
			p:SetAttribute("V2WardenCore", true)
		elseif key:match(":research$") then
			s.ledger.resonanceResearch = true
			p:SetAttribute("V2ResonanceResearch", true)
		end
		if key:match(":lane$") then
			s.ledger.inductionKit = true
		end
		Economy.claim(s.ledger, key .. ":salvage", "salvage", salvage)
		if ferrite > 0 then
			Economy.claim(s.ledger, key .. ":ferrite", "ferrite", ferrite)
		end
		sync(
			p,
			if key:match(":atlas$")
				then "ATLAS COUPLING CALIBRATED • core retained for future load-frame assembly"
				elseif key:match(":core$") then "WARDEN CORE SECURED • Resonance annex unlocked"
				elseif
					key:match(":research$")
				then "RESONANCE SCHEMATIC RECORDED • core retained for future Tier 3 assembly"
				elseif
					key:match(":lane$")
				then "LOADING LINE RESTORED • +180 Salvage • INDUCTION KIT SECURED"
				elseif
					key:find(":wave:", 1, true)
				then "SECURITY WAVE CLEARED • +40 Salvage • next crew incoming"
				else "SEPARATOR RESTARTED • +90 Salvage • facility online"
		)
	end,
	wrecks
)
for _, d in contract.sources do
	table.insert(deposits, d)
end
local supplies = require(script.Parent.Supplies).build(part, world, deposits)
local training = require(script.Parent.Training).build(part, deposits)
require(script.Parent.Environment).build(world, part)
local function equip(p: Player)
	local s = states[p]
	local c = p.Character
	if not c then
		return
	end
	local hand = c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm")
	if not hand or not hand:IsA("BasePart") then
		return
	end
	local old = c:FindFirstChild("GravityGauntlet")
	if old then
		old:Destroy()
	end
	local model = Gear.build(s.equipped)
	Gear.mount(model, hand, c:FindFirstChild("RightLowerArm") :: BasePart?)
	model.Parent = c
	animate(p, "equip", nil, nil, s.equipped)
end
local function clear(s: any)
	s.volley = nil
	for _, p in s.held do
		p:Destroy()
	end
	s.held = {}
	s.captures = {}
end
local function join(p: Player)
	local s = {
		ledger = Economy.new(),
		contractCycle = contract.cycle,
		held = {},
		captures = {},
		cooldowns = {},
		droneCooldowns = {},
		learnedExtraction = false,
		learnedLaunch = false,
		tutorialStage = if contract.started then 0 else 1,
		generations = {},
		lastPull = 0,
		lastLaunch = 0,
		volleyReadyAt = 0,
		volley = nil,
		lastRequest = 0,
		hits = 0,
		kills = 0,
		serial = 0,
		equipped = 1,
		droneUnlocked = false,
		droneActive = false,
		droneCollections = 0,
		droneNext = 0,
		lastDroneToggle = -1,
		drone = nil,
		forge = false,
	}
	if contract.laneCleared then
		s.ledger.inductionKit = true
		Economy.claim(s.ledger, "crew:completed-lane", "salvage", Economy.inductionCost)
	end
	if contract.coreSecured then
		s.ledger.wardenCore = true
		p:SetAttribute("V2WardenCore", true)
	end
	if contract.annex.atlasCalibrated then
		s.ledger.atlasCalibrated = true
		p:SetAttribute("V2AtlasCalibrated", true)
	end
	if contract.annex.complete then
		s.ledger.resonanceResearch = true
		p:SetAttribute("V2ResonanceResearch", true)
	end
	states[p] = s
	if contract.started then
		p.RespawnLocation = contract.checkpoint
	end
	local function character(c: Model)
		clear(s)
		Scavenger.destroy(s.drone)
		s.drone = nil
		s.forge = false
		c:WaitForChild("HumanoidRootPart")
		c:WaitForChild("RightHand", 15)
		equip(p)
		sync(p)
	end
	p.CharacterAdded:Connect(character)
	p.CharacterAppearanceLoaded:Connect(function(c)
		if p.Character == c and states[p] then
			equip(p)
			sync(p)
		end
	end)
	if p.Character then
		task.spawn(character, p.Character)
	end
end
Players.PlayerAdded:Connect(join)
for _, p in Players:GetPlayers() do
	join(p)
end
Players.PlayerRemoving:Connect(function(p)
	if states[p] then
		clear(states[p])
		Scavenger.destroy(states[p].drone)
	end
	states[p] = nil
	participants[p] = nil
end)
training.prompt.Triggered:Connect(function(p: Player)
	local s, rr = states[p], root(p)
	if s and rr and (rr.Position - training.terminal.Position).Magnitude <= 12 then
		training.reset()
		s.tutorialStage = 1
		sync(p, "MAGNETIC SYSTEM ONLINE • training restarted")
	end
end)
local function openForge(p: Player)
	if states[p] and states[p].volley then
		return
	end
	if states[p] and nearForge(p) then
		states[p].forge = true
		sync(p)
	elseif states[p] then
		sync(p, "Visit the maintenance Forge beside spawn")
	end
end
prompt.Triggered:Connect(openForge)
local laneForgePrompt = prompt:Clone()
laneForgePrompt.Parent = contract.forge
laneForgePrompt.Triggered:Connect(openForge)
processing.prompt.Triggered:Connect(function(p: Player)
	local s = states[p]
	local r = root(p)
	if not s or not r or (r.Position - processing.console.Position).Magnitude > 9 then
		return
	end
	if processing.active then
		return
	end
	if not processing.released then
		sync(p, "Release the latch: heavy flywheel on the pin OR defeat the Sentry")
		return
	end
	processing.start()
	contract.begin()
	Economy.claim(s.ledger, "processing:access", "salvage", 15)
	sync(p, "Processing access restored • +15 Salvage • lift online")
end)
local function sight(
	p: Player,
	origin: Vector3,
	direction: Vector3,
	skipDepleted: boolean?
): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { p.Character :: Model }
	for _, v in world:GetChildren() do
		if v:IsA("BasePart") and v.Name == "Loaded metal" then
			table.insert(ignore, v)
		end
	end
	if skipDepleted then
		local s = states[p]
		for _, d in deposits do
			if
				d.part:GetAttribute("Depleted") or (s and os.clock() < (s.cooldowns[d.key] or 0))
			then
				table.insert(ignore, d.part)
			end
		end
	end
	params.FilterDescendantsInstances = ignore
	return workspace:Raycast(origin, direction, params)
end
-- Both attacks consume real held instances and use the same collision/damage route.
local function launchMetal(
	p: Player,
	s: any,
	r: BasePart,
	metal: BasePart,
	aim: Vector3,
	volley: boolean
)
	local origin = r.Position + Vector3.new(0, 1, 0)
	local delta = aim - origin
	local aimedHit = sight(p, origin, delta.Unit * 90, true)
	local destination = if aimedHit then aimedHit.Position else origin + delta.Unit * 90
	local character = p.Character
	s.learnedLaunch = true
	if s.tutorialStage == 2 then
		s.tutorialStage = 3
		training.prepareDismantle()
	end
	local flightOrigin, flightAt = metal.CFrame, os.clock()
	local heavy = metal:GetAttribute("MetalClass") == "Heavy"
	local travel =
		math.max(0.10, (destination - metal.Position).Magnitude / (if heavy then 100 else 150))
	local releaseDelay = if volley then 0.02 else Motion.releaseDelay
	if volley then
		travel /= 1.6
	end
	metal:SetAttribute("FlightReleaseDelay", releaseDelay)
	local isWreck = metal:GetAttribute("Wreck") == true
	local damage = if isWreck then 108 else if heavy then 72 else 36
	s.captures[metal] = nil
	metal:SetAttribute("Launched", true)
	metal:SetAttribute("Volley", volley)
	metal:SetAttribute("FlightDuration", travel)
	metal:SetAttribute("FlightOrigin", flightOrigin)
	metal:SetAttribute("FlightTarget", destination)
	metal:SetAttribute("FlightAt", workspace:GetServerTimeNow())
	animate(p, "launch", destination, metal, s.equipped)
	local finished = false
	local connection: RBXScriptConnection? = nil
	local function finish(hit: RaycastResult?, position: Vector3)
		if finished then
			return
		end
		finished = true
		if connection then
			connection:Disconnect()
		end
		metal:Destroy()
		if states[p] ~= s or p.Character ~= character or not root(p) then
			return
		end
		destination = position
		local contractHit, contractDamage, contractMessage = false, 0, nil
		if hit and states[p] == s then
			contractHit, contractDamage, contractMessage = contract.hit(hit, heavy, isWreck)
		end
		motion:FireAllClients({
			kind = "impact",
			position = destination,
			normal = if hit then hit.Normal else Vector3.yAxis,
			disabled = contractMessage ~= nil and contractMessage:find("DISABLED", 1, true) ~= nil
				or (
					hit ~= nil
					and hit.Instance:IsDescendantOf(enemy)
					and enemyHP > 0
					and enemyHP <= damage
				),
			volley = volley,
			wreck = isWreck,
			heavy = heavy,
			damage = if contractHit
				then contractDamage
				elseif hit and hit.Instance:IsDescendantOf(enemy) and enemyHP > 0 then math.min(
					damage,
					enemyHP
				)
				else nil,
			hit = hit ~= nil,
		})
		if states[p] ~= s then
			return
		end
		if contractHit then
			sync(p, contractMessage)
		elseif hit and hit.Instance == processing.pin then
			local released = processing.hit(heavy)
			sync(
				p,
				if released
					then "Security bypassed • latch released • press F at the processing console"
					else "Pin resists light metal • extract the heavy flywheel with Induction"
			)
		elseif hit and (hit.Instance == arena.target or hit.Instance == arena.targetCore) then
			s.serial += 1
			local rewarded = Economy.claim(s.ledger, "training:launch", "salvage", 10)
			s.hits += 1
			arena.target.Color = jade
			task.delay(0.2, function()
				arena.target.Color = steel
			end)
			sync(
				p,
				if rewarded
					then "Launch calibrated • +10 Salvage • engage the Inspection Sentry"
					else "Practice hit • Salvage comes from security contracts"
			)
		elseif hit and hit.Instance:IsDescendantOf(enemy) and enemyHP > 0 then
			participants[p] = true
			enemyHP = math.max(0, enemyHP - damage)
			enemyHitAt = os.clock()
			if heavy then
				staggerUntil = os.clock() + 1.2
			end
			eye.Color = Color3.fromRGB(255, 225, 175)
			sync(p, "Sentry hit • " .. damage .. " damage")
			if enemyHP == 0 then
				wrecks.spawn(enemy, hull)
				processing.hit(true)
				defeatedAt = os.clock()
				respawnAt = os.clock() + 15
				task.delay(1.1, function()
					if enemyHP == 0 then
						for _, v in enemy:GetChildren() do
							if v:IsA("BasePart") then
								v.Transparency = 1
								v.CanQuery = false
							end
						end
					end
				end)
				for contributor in participants do
					local cs = states[contributor]
					if cs then
						Economy.claim(cs.ledger, "sentry:" .. enemyGeneration, "salvage", 20)
						cs.kills += 1
						local unlocked = not cs.droneUnlocked
						cs.droneUnlocked = true
						if unlocked then
							cs.droneActive = true
						end
						sync(
							contributor,
							if unlocked
								then "Sentry defeated • +20 Salvage • Scavenger unlocked / V to recall"
								else "Inspection Sentry defeated • +20 Salvage"
						)
					end
				end
				participants = {}
			end
		end
	end
	-- A rack behind cover must not originate a shot through that cover.
	local blocked = sight(p, origin, metal.Position - origin, true)
	if blocked then
		finish(blocked, blocked.Position)
		return
	end
	local previousTime = 0
	connection = RunService.Heartbeat:Connect(function()
		if not metal.Parent or states[p] ~= s or p.Character ~= character or not root(p) then
			finished = true
			if connection then
				connection:Disconnect()
			end
			metal:Destroy()
			return
		end
		local elapsed = math.min(os.clock() - flightAt, travel + releaseDelay)
		local steps = math.clamp(math.ceil((elapsed - previousTime) / 0.025), 1, 8)
		for i = 1, steps do
			local at = previousTime + (elapsed - previousTime) * i / steps
			local nextCF = Motion.flight(flightOrigin, destination, at, travel, heavy, releaseDelay)
			local movement = nextCF.Position - metal.Position
			local hit = if movement.Magnitude > 0.001
				then sight(p, metal.Position, movement, true)
				else nil
			if hit then
				finish(hit, hit.Position)
				return
			end
			Body.move(metal, nextCF)
		end
		previousTime = elapsed
		if elapsed >= travel + releaseDelay then
			-- Check the final contact with a small numerical tolerance.
			local direction = destination - flightOrigin.Position
			local contact = if direction.Magnitude > 0.01
				then sight(p, metal.Position - direction.Unit * 0.08, direction.Unit * 0.16, true)
				else nil
			finish(contact, if contact then contact.Position else destination)
		end
	end)
end
remote.OnServerEvent:Connect(function(p: Player, action: any, aim: any)
	local s = states[p]
	local r = root(p)
	if not s or not r then
		return
	end
	local now = os.clock()
	if action == "state" then
		if now - s.lastRequest > 0.2 then
			s.lastRequest = now
			sync(p)
		end
		return
	end
	if action == "tutorialSkip" then
		s.tutorialStage = 0
		sync(p, "Training skipped • replay at the training terminal")
		return
	end
	if action == "tutorialReplay" then
		if (r.Position - training.terminal.Position).Magnitude > 12 then
			return
		end
		training.reset()
		s.tutorialStage = 1
		sync(p, "MAGNETIC SYSTEM ONLINE • training restarted • equipment retained")
		return
	end
	if action == "close" then
		s.forge = false
		sync(p)
		return
	end
	if action == "drone" then
		if now - s.lastDroneToggle < 0.25 then
			return
		end
		s.lastDroneToggle = now
		if not s.droneUnlocked then
			sync(p, "Defeat the Inspection Sentry to recover a Scavenger Drone")
			return
		end
		s.droneActive = not s.droneActive
		if not s.droneActive then
			Scavenger.destroy(s.drone)
			s.drone = nil
		end
		sync(
			p,
			if s.droneActive
				then "Scavenger deployed • nearby scrap only • pauses in combat"
				else "Scavenger recalled"
		)
		return
	end
	if action == "forge" then
		openForge(p)
		return
	end
	if
		s.volley
		and (action == "buy" or action == "equip" or action == "pull" or action == "forge")
	then
		return
	end
	if action == "buy" or action == "equip" then
		if now - s.lastRequest < 0.25 then
			return
		end
		s.lastRequest = now
		if not nearForge(p) or not s.forge then
			sync(p, "Use the Forge bench to change equipment")
			return
		end
		if action == "buy" then
			if not Economy.forgeInduction(s.ledger) then
				sync(
					p,
					if s.ledger.induction
						then "Induction already owned"
						else "Induction requires "
							.. Economy.inductionCost
							.. " Salvage and the loading-lane contract kit"
				)
				return
			end
			s.equipped = 2
			equip(p)
			sync(p, "Induction forged • 4 slots • 24-stud reach")
		elseif aim == 1 or (aim == 2 and s.ledger.induction) then
			if aim == 1 then
				for _, m in s.held do
					if m:GetAttribute("MetalClass") == "Heavy" then
						sync(p, "Launch heavy metal before fitting Rusthand")
						return
					end
				end
			end
			if #s.held > (if aim == 2 then 4 else 2) then
				sync(p, "Launch excess metal before switching • stored ammunition retained")
				return
			end
			s.equipped = aim
			equip(p)
			sync(p, "Equipment fitted")
		end
		return
	end
	if s.forge then
		return
	end
	local exactPull = action == "pull" and type(aim) == "table" and type(aim.node) == "string"
	if
		not exactPull
		and (
			typeof(aim) ~= "Vector3"
			or aim.X ~= aim.X
			or aim.Y ~= aim.Y
			or aim.Z ~= aim.Z
			or aim.Magnitude > 100000
		)
	then
		return
	end
	local capacity, reach = stats(s)
	if action == "pull" then
		if now - s.lastPull < (if s.equipped == 2 then 0.6 else 0.8) then
			return
		end
		s.lastPull = now
		local chosen: any = nil
		local candidates = {}
		for _, d in deposits do
			table.insert(candidates, d.part)
		end
		local fieldOrigin = r.Position + Vector3.new(0, 1.5, 0)
		local selected: BasePart? = nil
		if exactPull then
			for _, source in candidates do
				if source:GetAttribute("NodeKey") == aim.node then
					selected = source
					break
				end
			end
		else
			selected = Targeting.pick(candidates, r.Position, aim, reach, function(source)
				return not source:GetAttribute("Depleted")
					and now >= (s.cooldowns[source:GetAttribute("NodeKey")] or 0)
			end, function(source)
				return Targeting.visible(source, fieldOrigin, p.Character, candidates)
			end)
		end
		for _, d in deposits do
			if d.part == selected then
				chosen = d
				break
			end
		end
		if not chosen then
			sync(p, "Aim at a ready seam within " .. reach .. " studs")
			return
		end
		local d = chosen
		if now < (s.cooldowns[d.key] or 0) then
			return
		end
		local status = Targeting.status(
			d.part,
			r.Position,
			reach,
			s.equipped,
			storedSlots(s),
			capacity,
			now < (s.cooldowns[d.key] or 0),
			Targeting.visible(d.part, fieldOrigin, p.Character, candidates)
		)
		if status ~= "READY" then
			sync(
				p,
				status
					.. (
						if status == "STORAGE FULL"
							then " • launch metal before extracting"
							else " • " .. d.part.Name
					)
			)
			return
		end
		if d.part:GetAttribute("Wreck") and #s.held > 0 then
			sync(p, "HEAVY WRECK • clear the entire field rail first")
			return
		end
		if not contract.extract(d.part) then
			sync(p, "Component unavailable")
			return
		end
		if d.part:GetAttribute("Component") and s.tutorialStage == 3 then
			s.tutorialStage = 4
		end
		training.extracted(d.part)
		if d.part:GetAttribute("QuestComponent") then
			d.part:SetAttribute("Depleted", true)
			d.part.Transparency, d.part.CanQuery = 1, false
			animate(p, "pull", d.part.Position, nil, s.equipped)
			sync(p, "UNIQUE WARDEN CORE SECURED • explore the Resonance annex")
			return
		end
		if d.kind ~= "ferrite" or d.part:GetAttribute("OneShotSource") then
			d.part:SetAttribute("Depleted", true)
			d.part.Transparency = 1
			d.part.CanQuery = false
			d.part.CanCollide = false
		end
		s.cooldowns[d.key] = now + (if d.kind == "ferrite" then d.regrow else 0)
		s.generations[d.key] = (s.generations[d.key] or 0) + 1
		if d.kind ~= "ammo" then
			Economy.claim(
				s.ledger,
				if d.kind == "ferrite" then d.key .. ":" .. s.generations[d.key] else d.key,
				d.kind,
				d.amount
			)
		end
		if d.kind ~= "ferrite" then
			supplies.extracted(d, p, s, capacity, now, storedSlots(s))
		end
		local captured: BasePart? = nil
		if storedSlots(s) < capacity and d.kind ~= "ferrite" then
			-- Clone the physical silhouette, never source logic or depletion state.
			local metal = d.part:Clone()
			Body.clean(metal)
			for name in metal:GetAttributes() do
				metal:SetAttribute(name, nil)
			end
			metal:SetAttribute("Wreck", d.part:GetAttribute("Wreck"))
			metal.Name = "Loaded metal"
			metal.Anchored = true
			metal.Transparency, metal.LocalTransparencyModifier = 0, 0
			metal:SetAttribute("SourceName", d.part.Name)
			metal:SetAttribute("PullOrigin", d.part.CFrame)
			local heavy = d.part:GetAttribute("MetalClass") == "Heavy"
			metal:SetAttribute("MetalClass", if heavy then "Heavy" else "Light")
			metal:SetAttribute(
				"PullDuration",
				if heavy
					then Profiles.get(s.equipped).pullHeavy
					else Profiles.get(s.equipped).pullLight
			)
			-- Preserve source proportions and material, including detachable plates.
			metal.Size = d.part.Size
				* math.min(
					1,
					(if heavy then 2.7 else 2.1)
						/ math.max(d.part.Size.X, d.part.Size.Y, d.part.Size.Z)
				)
			if metal:GetAttribute("Wreck") then
				metal.Size = d.part.Size
				Body.move(metal, metal.CFrame)
			end
			metal.CanCollide = false
			metal.CanQuery = false
			metal.CanTouch = false
			metal:SetAttribute("Owner", p.UserId)
			metal:SetAttribute("EquipmentTier", s.equipped)
			if s.equipped == 2 then
				local a = Instance.new("Attachment")
				a.Parent = metal
				local l = Instance.new("PointLight")
				l.Color = jade
				l.Brightness = 0.5
				l.Range = 3
				l.Parent = a
			end
			captured = metal
			metal:SetAttribute("SourceKey", d.key)
			metal:SetAttribute("CapturedAt", workspace:GetServerTimeNow())
			s.learnedExtraction = true
			if s.tutorialStage == 1 then
				s.tutorialStage = 2
			end
			s.captures[metal] = { time = now, origin = metal.CFrame }
			table.insert(s.held, metal)
			metal:SetAttribute("RailSlot", #s.held)
			metal.Parent = world
		end
		animate(p, "pull", d.part.Position, captured, s.equipped)
		sync(
			p,
			if d.part:GetAttribute("Wreck")
				then "ROBOT WRECK LOADED • whole field rail • launch for a heavy impact"
				elseif d.kind == "ammo" then if d.part:GetAttribute("Component")
					then d.part.Name .. (if storedSlots(s) >= capacity and not captured
						then " REMOVED • dropped nearby / recover after launching"
						else " REMOVED • MACHINE INTERRUPTED • component stored")
					else "Combat scrap loaded • ammunition only"
				else if d.kind == "ferrite"
					then "+" .. d.amount .. " FERRITE • CURRENCY ONLY / NO AMMUNITION"
					else "+" .. d.amount .. " " .. d.kind .. " • " .. (if #s.held
							== capacity
						then "field rail full"
						else "loaded")
		)
	elseif action == "launch" or action == "volley" then
		if s.volley or now - s.lastLaunch < 0.4 then
			return
		end
		local ability = Profiles.get(s.equipped).volley
		if action == "volley" then
			if not ability then
				sync(p, "Magnetic Volley requires Induction equipped")
				return
			end
			if workspace:GetServerTimeNow() < s.volleyReadyAt then
				sync(p, "Magnetic Volley cooling down")
				return
			end
		end
		if #s.held == 0 then
			sync(p, "Hold E at a seam to load metal")
			return
		end
		if (aim - (r.Position + Vector3.new(0, 1, 0))).Magnitude < 0.01 then
			return
		end
		for _, metal in s.held do
			if not metal.Parent or s.captures[metal] then
				sync(p, "Wait for magnetic capture to settle")
				return
			end
		end
		s.lastLaunch = now
		if action == "launch" then
			local metal = table.remove(s.held, 1)
			launchMetal(p, s, r, metal, aim, false)
			sync(p)
			return
		end
		local token, character, tier = {}, p.Character, s.equipped
		s.volley = token
		s.volleyReadyAt = workspace:GetServerTimeNow() + ability.cooldown
		motion:FireAllClients({
			actor = p,
			kind = "volley",
			tier = tier,
			target = aim,
			time = workspace:GetServerTimeNow(),
			duration = ability.charge,
		})
		sync(p, "MAGNETIC VOLLEY • charging " .. #s.held .. " pieces")
		task.delay(ability.charge, function()
			if states[p] ~= s or s.volley ~= token then
				return
			end
			s.volley = nil
			local currentRoot = root(p)
			if not currentRoot or p.Character ~= character or s.equipped ~= tier then
				sync(p)
				return
			end
			-- Atomically detach the batch before launching: no remote can reuse it.
			local batch = s.held
			s.held = {}
			s.lastLaunch = os.clock()
			for index, metal in batch do
				launchMetal(p, s, currentRoot, metal, contract.volleyTarget(aim, index), true)
			end
			sync(p, "MAGNETIC VOLLEY • " .. #batch .. " pieces released")
		end)
	end
end)
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	contract.step(now, dt)
	supplies.step(now, dt, states, contract.stage, contract.cycle, contract.feedRestored)
	wrecks.step(now)
	training.step(dt)
	for p, s in states do
		local r = root(p)
		if s.contractCycle ~= contract.cycle then
			s.contractCycle = contract.cycle
			clear(s)
			s.ledger.induction, s.ledger.inductionKit = false, false
			s.equipped, s.forge, s.volleyReadyAt = 1, false, 0
			equip(p)
			sync(p, "REPLAY / Rusthand fitted • recover the guarded Induction case again")
		end
		if r then
			if s.droneActive then
				if not s.drone then
					s.drone =
						Scavenger.create(world, p.UserId, r.CFrame * CFrame.new(-3.5, 1.6, -1.2))
				end
				Scavenger.step(s.drone, r, dt, now, r.Position.Z <= -16 or s.forge)
				if now >= s.droneNext and not s.forge and r.Position.Z > -16 then
					s.droneNext = now + 1
					for _, d in deposits do
						if
							d.kind == "salvage"
							and d.part:GetAttribute("MetalClass") ~= "Heavy"
							and not d.part:GetAttribute("OneShotSource")
							and now >= (s.droneCooldowns[d.key] or 0)
						then
							local delta = d.part.Position - r.Position
							local hit = if delta.Magnitude
									<= (if s.droneCollections >= 3 then 10 else 8)
								then sight(p, r.Position, delta)
								else nil
							if hit and hit.Instance == d.part then
								s.droneCooldowns[d.key] = now + d.regrow
								s.generations[d.key] = (s.generations[d.key] or 0) + 1
								if
									Economy.claim(
										s.ledger,
										d.key .. ":" .. s.generations[d.key],
										"salvage",
										d.amount
									)
								then
									s.droneCollections += 1
									Scavenger.collect(s.drone, d.part, now)
									s.droneNext = now + (if s.droneCollections >= 3 then 6 else 8)
									sync(
										p,
										if s.droneCollections == 3
											then "Scavenger +5 SALVAGE • calibrated • currency, not ammunition"
											else "Scavenger +5 SALVAGE • currency, not ammunition",
										{ source = "Scavenger", amount = d.amount }
									)
								end
								break
							end
						end
					end
				end
			end
			if s.forge and not nearForge(p) then
				s.forge = false
				sync(p)
			end
			for i, metal in s.held do
				metal:SetAttribute("RailSlot", i)
				-- Bounded inertial lag keeps the field rack readable during strafing.
				local velocity = r.CFrame:VectorToObjectSpace(r.AssemblyLinearVelocity)
				local lag = Vector3.new(
					math.clamp(-velocity.X * 0.018, -0.35, 0.35),
					math.clamp(-velocity.Y * 0.012, -0.2, 0.2),
					math.clamp(-velocity.Z * 0.018, -0.35, 0.35)
				)
				local desired = r.CFrame
					* CFrame.new(lag)
					* Motion.rail(s.equipped, i, now, metal.Size, #s.held)
				local capture = s.captures[metal]
				local pullDuration = metal:GetAttribute("PullDuration") or Motion.pullTime
				if capture and now - capture.time < pullDuration then
					local hand = p.Character
						and (
							p.Character:FindFirstChild("RightHand")
							or p.Character:FindFirstChild("Right Arm")
						)
					Body.move(
						metal,
						Motion.pull(
							capture.origin,
							desired,
							if hand and hand:IsA("BasePart") then hand.Position else r.Position,
							now - capture.time,
							pullDuration
						)
					)
				else
					if capture then
						animate(p, "stored", metal.Position, metal, s.equipped)
					end
					s.captures[metal] = nil
					Body.move(metal, metal.CFrame:Lerp(desired, 1 - math.exp(-14 * dt)))
				end
			end
		else
			if s.drone then
				Scavenger.destroy(s.drone)
				s.drone = nil
			end
			if #s.held > 0 then
				clear(s)
				sync(p)
			end
		end
	end
	if enemyHP == 0 and now >= respawnAt and not processing.released then
		enemyHP = 108
		enemyGeneration += 1
		for _, v in enemy:GetChildren() do
			if v:IsA("BasePart") then
				v.Transparency = 0
				v.CanQuery = true
			end
		end
	end
	if now >= aimUntil then
		sentryOffset += (math.sin(now * 0.6) * 2.5 - sentryOffset) * (1 - math.exp(-3 * dt))
	end
	local pos = enemyOrigin + Vector3.new(sentryOffset, math.sin(now * 1.8) * 0.12, 0)
	local angle = math.sin(now * 0.65) * 0.15
	local charge = 0
	if enemyAim and now < aimUntil then
		local delta = enemyAim - pos
		angle = math.atan2(delta.X, delta.Z)
		charge = math.clamp((now - (aimUntil - 1.7)) / 1, 0, 1)
	end
	local turn = math.atan2(math.sin(angle - sentryYaw), math.cos(angle - sentryYaw))
	sentryYaw += turn * (1 - math.exp(-7 * dt))
	local recoil = math.exp(-math.max(0, now - sentryFiredAt) * 12)
		* math.sin(math.max(0, now - sentryFiredAt) * 20)
	local kick = math.exp(-math.max(0, now - enemyHitAt) * 14)
		* math.sin((now - enemyHitAt) * 32)
		* 0.2
	local fall = if enemyHP == 0 then math.clamp((now - defeatedAt) / 0.9, 0, 1) else 0
	statusGui.Enabled = enemyHP > 0 or now - defeatedAt < 1.1
	statusText.Text = if enemyHP == 0
		then "DISABLED / +20 SALVAGE"
		elseif processing.released then "SECURITY BYPASSED / OPTIONAL TARGET"
		elseif now < aimUntil - 0.7 then "LOCKED / MOVE TO EVADE"
		else "INSPECTION SENTRY / " .. enemyHP .. " HP"
	statusText.TextColor3 = if now < aimUntil then Color3.fromRGB(240, 174, 73) else cream
	attackLight.Brightness = if enemyHP > 0 and now < aimUntil - 0.7 then charge * 2 else 0
	eye.Color = if enemyHP == 0
		then steel
		elseif now - enemyHitAt < 0.18 then Color3.fromRGB(255, 225, 175)
		elseif now < aimUntil - 0.7 then Color3.fromRGB(240, 174, 73)
		else jade
	enemy:PivotTo(
		CFrame.new(pos - Vector3.new(0, fall * 1.5, 0))
			* CFrame.Angles(
				fall * 0.7 - charge * 0.08 + recoil * 0.18,
				sentryYaw,
				kick + fall * 0.5
			)
	)
	enemy:SetAttribute(
		"MotionState",
		if enemyHP == 0 then "defeated" elseif now < aimUntil then "committed attack" else "scan"
	)
	enemy:SetAttribute("Health", enemyHP)
	if enemyHP > 0 and now >= staggerUntil and now - lastAttack > 2.6 then
		local victim: Player? = nil
		local distance = 46
		for p in states do
			local r = root(p)
			if
				r
				and not processing.released
				and r.Position.Z < -10
				and (r.Position - hull.Position).Magnitude < distance
			then
				if Combat.clear(eye.Position, r.Position, { enemy, p.Character :: Model }) then
					victim = p
					distance = (r.Position - hull.Position).Magnitude
				end
			end
		end
		if victim then
			lastAttack = now
			local r = root(victim)
			if not r then
				return
			end
			local locked = r.Position
			enemyAim, aimUntil = locked, now + 1.7
			local origin = eye.Position
			eye.Color = Color3.fromRGB(215, 165, 75)
			local line = part(
				"Sentry committed aim",
				Vector3.new(0.12, 0.12, (locked - origin).Magnitude),
				CFrame.lookAt((origin + locked) / 2, locked),
				Color3.fromRGB(215, 165, 75),
				Enum.Material.Neon
			)
			line.CanCollide = false
			line.CanQuery = false
			line.CanTouch = false
			local warning = part(
				"Sentry impact warning",
				Vector3.new(0.06, 9, 9),
				CFrame.new(locked.X, -0.38, locked.Z) * CFrame.Angles(0, 0, math.pi / 2),
				Color3.fromRGB(225, 160, 65),
				Enum.Material.Neon
			)
			warning.Shape, warning.Transparency = Enum.PartType.Cylinder, 0.65
			warning.CanCollide, warning.CanQuery, warning.CanTouch = false, false, false
			TweenService:Create(warning, TweenInfo.new(1), { Transparency = 0.9 }):Play()
			sync(victim, "Sentry aiming — step aside or use cover")
			task.delay(1, function()
				line:Destroy()
				warning:Destroy()
				if enemyHP <= 0 or processing.released or os.clock() < staggerUntil then
					return
				end
				sentryFiredAt = os.clock()
				local rr = root(victim :: Player)
				if
					rr
					and rr.Position.Z < -10
					and Vector2.new(rr.Position.X - locked.X, rr.Position.Z - locked.Z).Magnitude < 4.5
					and math.abs(rr.Position.Y - locked.Y) < 6
				then
					if
						victim
						and victim.Character
						and Combat.clear(origin, rr.Position, { enemy, victim.Character })
					then
						local hum = victim.Character:FindFirstChildOfClass("Humanoid")
						if hum then
							hum:TakeDamage(18)
						end
					end
				end
				eye.Color = jade
			end)
		end
	end
	if now - lastBroadcast > 1 then
		lastBroadcast = now
		for p in states do
			sync(p)
		end
	end
end)

--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Economy = require(script.Parent.Economy)
local Gear = require(game.ReplicatedStorage.GravityFoundryShared.Gear)
local Motion = require(game.ReplicatedStorage.GravityFoundryShared.Motion)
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
for i, p in arena.deposits do
	table.insert(
		deposits,
		{ part = p, key = "scrap:" .. i, kind = "salvage", amount = 5, regrow = 20 }
	)
end
for i = 1, 3 do
	local pos = Vector3.new(12 + (i - 2) * 1.8, 1.3, -5)
	local p = part(
		"Ferrite seam " .. i,
		Vector3.new(1.4, 2.2, 3),
		CFrame.new(pos) * CFrame.Angles(0, 0, -0.25),
		Color3.fromRGB(108, 47, 39),
		Enum.Material.Slate
	)
	p:SetAttribute("Resource", "Ferrite")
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
	d.part:SetAttribute("Resource", if d.kind == "ferrite" then "Ferrite" else "Salvage")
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
local enemyHP, enemyGeneration, respawnAt = 72, 1, 0
local enemyHitAt, defeatedAt, aimUntil = -10, -10, 0
local enemyAim: Vector3? = nil
local sentryYaw, sentryFiredAt = 0, -10
local participants: { [Player]: boolean } = {}
local states: { [Player]: any } = {}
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
local function nearForge(p: Player): boolean
	local r = root(p)
	return r ~= nil and (r.Position - forge.Position).Magnitude <= 12
end
local function sync(p: Player, message: string?)
	local s = states[p]
	if not s then
		return
	end
	local capacity, reach = stats(s)
	p:SetAttribute("V2Salvage", s.ledger.salvage)
	p:SetAttribute("V2Ferrite", s.ledger.ferrite)
	p:SetAttribute("V2Stored", #s.held)
	p:SetAttribute("V2Equipment", s.equipped)
	local depleted = {}
	for key, ready in s.cooldowns do
		if ready > os.clock() then
			depleted[key] = ready - os.clock()
		end
	end
	remote:FireClient(p, {
		salvage = s.ledger.salvage,
		ferrite = s.ledger.ferrite,
		stored = #s.held,
		capacity = capacity,
		reach = reach,
		hits = s.hits,
		kills = s.kills,
		owned = s.ledger.induction,
		equipped = s.equipped,
		forge = s.forge,
		nearForge = nearForge(p),
		enemyHP = enemyHP,
		depleted = depleted,
		message = message,
	})
end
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
	for _, p in s.held do
		p:Destroy()
	end
	s.held = {}
	s.captures = {}
end
local function join(p: Player)
	local s = {
		ledger = Economy.new(),
		held = {},
		captures = {},
		cooldowns = {},
		generations = {},
		lastPull = 0,
		lastLaunch = 0,
		lastRequest = 0,
		hits = 0,
		kills = 0,
		serial = 0,
		equipped = 1,
		forge = false,
	}
	states[p] = s
	local function character(c: Model)
		clear(s)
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
	end
	states[p] = nil
	participants[p] = nil
end)
local function openForge(p: Player)
	if states[p] and nearForge(p) then
		states[p].forge = true
		sync(p)
	elseif states[p] then
		sync(p, "Visit the maintenance Forge beside spawn")
	end
end
prompt.Triggered:Connect(openForge)
local function sight(p: Player, origin: Vector3, direction: Vector3): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { p.Character }
	return workspace:Raycast(origin, direction, params)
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
	if action == "close" then
		s.forge = false
		sync(p)
		return
	end
	if action == "forge" then
		openForge(p)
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
						else "Induction requires 50 Salvage and 6 Ferrite"
				)
				return
			end
			s.equipped = 2
			equip(p)
			sync(p, "Induction forged • 4 slots • 24-stud reach")
		elseif aim == 1 or (aim == 2 and s.ledger.induction) then
			s.equipped = aim
			local capacity = stats(s)
			while #s.held > capacity do
				table.remove(s.held):Destroy()
			end
			equip(p)
			sync(p, "Equipment fitted")
		end
		return
	end
	if s.forge then
		return
	end
	if
		typeof(aim) ~= "Vector3"
		or aim.X ~= aim.X
		or aim.Y ~= aim.Y
		or aim.Z ~= aim.Z
		or aim.Magnitude > 100000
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
		local best = 0.85
		local dir = aim - r.Position
		if dir.Magnitude < 0.01 then
			return
		end
		for _, d in deposits do
			if not d.part:GetAttribute("Depleted") then
				local delta = d.part.Position - r.Position
				local score = delta.Unit:Dot(dir.Unit)
				local hit = sight(p, r.Position, delta)
				if
					delta.Magnitude <= reach
					and score > best
					and now >= (s.cooldowns[d.key] or 0)
					and hit
					and hit.Instance == d.part
				then
					chosen = d
					best = score
				end
			end
		end
		if not chosen then
			sync(p, "Aim at a ready seam within " .. reach .. " studs")
			return
		end
		local d = chosen
		if d.part:GetAttribute("OneShotSource") and #s.held >= capacity then
			sync(p, "Launch stored metal first • coupling needs a free field slot")
			return
		end
		if d.part:GetAttribute("OneShotSource") then
			d.part:SetAttribute("Depleted", true)
			d.part.Transparency = 1
			d.part.CanQuery = false
			d.part.CanCollide = false
		end
		s.cooldowns[d.key] = now + d.regrow
		s.generations[d.key] = (s.generations[d.key] or 0) + 1
		Economy.claim(s.ledger, d.key .. ":" .. s.generations[d.key], d.kind, d.amount)
		local captured: BasePart? = nil
		if #s.held < capacity then
			local metal = part("Loaded metal", Vector3.new(1.2, 0.45, 1), d.part.CFrame, copper)
			if d.part:GetAttribute("OneShotSource") then
				metal.Size = d.part.Size
				metal.Shape = d.part.Shape
				metal.Material = d.part.Material
			end
			metal.CanCollide = false
			metal.CanQuery = false
			metal.CanTouch = false
			metal:SetAttribute("Owner", p.UserId)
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
			metal:SetAttribute("CapturedAt", workspace:GetServerTimeNow())
			s.captures[metal] = { time = now, origin = metal.CFrame }
			table.insert(s.held, metal)
		end
		animate(p, "pull", d.part.Position, captured, s.equipped)
		sync(
			p,
			"+"
				.. d.amount
				.. " "
				.. d.kind
				.. " • "
				.. (if #s.held == capacity then "field rail full" else "loaded")
		)
	elseif action == "launch" then
		if now - s.lastLaunch < 0.4 then
			return
		end
		s.lastLaunch = now
		if #s.held == 0 then
			sync(p, "Hold E at a seam to load metal")
			return
		end
		local origin = r.Position + Vector3.new(0, 1, 0)
		local delta = aim - origin
		if delta.Magnitude < 0.01 then
			return
		end
		local metal = table.remove(s.held, 1)
		local hit = sight(p, origin, delta.Unit * 90)
		local destination = if hit then hit.Position else origin + delta.Unit * 90
		s.captures[metal] = nil
		animate(p, "launch", destination, nil, s.equipped)
		metal:SetAttribute("Launched", true)
		local travel = math.max(0.10, (destination - metal.Position).Magnitude / 120)
		local damage = if s.equipped == 2 then 72 else 36
		TweenService:Create(
			metal,
			TweenInfo.new(
				travel,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In,
				0,
				false,
				Motion.releaseDelay
			),
			{ CFrame = CFrame.new(destination) }
		):Play()
		task.delay(travel + Motion.releaseDelay, function()
			metal:Destroy()
			motion:FireAllClients({
				kind = "impact",
				position = destination,
				hit = hit ~= nil
					and (
						hit.Instance == arena.target
						or hit.Instance == arena.targetCore
						or hit.Instance:IsDescendantOf(enemy)
					),
			})
			if states[p] ~= s then
				return
			end
			if hit and (hit.Instance == arena.target or hit.Instance == arena.targetCore) then
				s.serial += 1
				Economy.claim(s.ledger, "impact:" .. s.serial, "salvage", 10)
				s.hits += 1
				arena.target.Color = jade
				task.delay(0.2, function()
					arena.target.Color = steel
				end)
				sync(p, "Confirmed hit • +10 Salvage")
			elseif hit and hit.Instance:IsDescendantOf(enemy) and enemyHP > 0 then
				participants[p] = true
				enemyHP = math.max(0, enemyHP - damage)
				enemyHitAt = os.clock()
				eye.Color = Color3.fromRGB(255, 225, 175)
				sync(p, "Sentry hit • " .. damage .. " damage")
				if enemyHP == 0 then
					defeatedAt = os.clock()
					respawnAt = os.clock() + 15
					task.delay(0.42, function()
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
							sync(contributor, "Inspection Sentry defeated • +20 Salvage")
						end
					end
					participants = {}
				end
			end
		end)
		sync(p)
	end
end)
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	for p, s in states do
		local r = root(p)
		if r then
			if s.forge and not nearForge(p) then
				s.forge = false
				sync(p)
			end
			for i, metal in s.held do
				-- Bounded inertial lag keeps the field rack readable during strafing.
				local velocity = r.CFrame:VectorToObjectSpace(r.AssemblyLinearVelocity)
				local lag = Vector3.new(
					math.clamp(-velocity.X * 0.018, -0.35, 0.35),
					math.clamp(-velocity.Y * 0.012, -0.2, 0.2),
					math.clamp(-velocity.Z * 0.018, -0.35, 0.35)
				)
				local desired = r.CFrame * CFrame.new(lag) * Motion.rail(s.equipped, i, now)
				local capture = s.captures[metal]
				if capture and now - capture.time < Motion.pullTime then
					local hand = p.Character
						and (
							p.Character:FindFirstChild("RightHand")
							or p.Character:FindFirstChild("Right Arm")
						)
					metal.CFrame = Motion.pull(
						capture.origin,
						desired,
						if hand and hand:IsA("BasePart") then hand.Position else r.Position,
						now - capture.time
					)
				else
					if capture then
						animate(p, "stored", metal.Position, metal, s.equipped)
					end
					s.captures[metal] = nil
					metal.CFrame = metal.CFrame:Lerp(desired, 1 - math.exp(-14 * dt))
				end
			end
		elseif #s.held > 0 then
			clear(s)
			sync(p)
		end
	end
	if enemyHP == 0 and now >= respawnAt then
		enemyHP = 72
		enemyGeneration += 1
		for _, v in enemy:GetChildren() do
			if v:IsA("BasePart") then
				v.Transparency = 0
				v.CanQuery = true
			end
		end
	end
	local pos = enemyOrigin + Vector3.new(0, math.sin(now * 1.8) * 0.12, 0)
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
	local fall = if enemyHP == 0 then math.clamp((now - defeatedAt) / 0.42, 0, 1) else 0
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
	if enemyHP > 0 and now - lastAttack > 4 then
		local victim: Player? = nil
		local distance = 24
		for p in states do
			local r = root(p)
			if r and r.Position.Z < -10 and (r.Position - hull.Position).Magnitude < distance then
				local params = RaycastParams.new()
				params.FilterDescendantsInstances = { enemy }
				local h = workspace:Raycast(hull.Position, r.Position - hull.Position, params)
				if h and p.Character and h.Instance:IsDescendantOf(p.Character) then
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
			local origin = hull.Position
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
			sync(victim, "Sentry aiming — step aside or use cover")
			task.delay(1, function()
				line:Destroy()
				if enemyHP <= 0 then
					return
				end
				sentryFiredAt = os.clock()
				local rr = root(victim :: Player)
				if rr and rr.Position.Z < -10 and (rr.Position - locked).Magnitude < 3 then
					local params = RaycastParams.new()
					params.FilterDescendantsInstances = { enemy }
					local hit = workspace:Raycast(origin, rr.Position - origin, params)
					if
						hit
						and victim
						and victim.Character
						and hit.Instance:IsDescendantOf(victim.Character)
					then
						local hum = victim.Character:FindFirstChildOfClass("Humanoid")
						if hum then
							hum:TakeDamage(15)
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

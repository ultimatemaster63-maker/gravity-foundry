--!strict
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Shared = game.ReplicatedStorage.GravityFoundryShared
local Gear = require(Shared.Gear)
local Field = require(Shared.Field)
local Motion = require(Shared.Motion)
local Body = require(Shared.MetalBody)
local Profile = require(Shared.MagneticProfiles).get(1)
local Bay = require(script.Parent.Bay)
local Cycle = require(script.Parent.Cycle)
local motion = Instance.new("RemoteEvent")
motion.Name, motion.Parent = "V2Motion", Shared
local action = Instance.new("RemoteEvent")
action.Name, action.Parent = "V2Action", Shared
local world = Instance.new("Folder")
world.Name, world.Parent = "GravityFoundryV2Runtime", workspace
local spawnPoint = Instance.new("SpawnLocation")
spawnPoint.Size, spawnPoint.CFrame = Vector3.new(5, 1, 5), CFrame.new(0, -0.5, 7)
spawnPoint.Anchored, spawnPoint.Transparency, spawnPoint.Duration, spawnPoint.Parent =
	true, 1, 0, workspace
local owner: Player? = nil
local s = Cycle.new("A")
local bay = Bay.build(world, s)
local held: { Part } = {}
local generation = 0
local pullAt, launchAt, resetAt = 0, 0, 0
local function root(p: Player): BasePart?
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return if h and h.Health > 0 and r and r:IsA("BasePart") then r else nil
end
local function reset(p: Player, mode: string)
	generation += 1
	world:ClearAllChildren()
	table.clear(held)
	pullAt, launchAt = 0, 0
	s = Cycle.new(mode)
	bay = Bay.build(world, s)
	world:SetAttribute("Mode", mode)
	world:SetAttribute("Stored", 0)
	world:SetAttribute("Won", false)
	world:SetAttribute("ReadyAt", 0)
	world:SetAttribute("Round", generation)
	local r = root(p)
	if r then
		r.CFrame = CFrame.new(0, 3.5, 7)
		r.AssemblyLinearVelocity = Vector3.zero
	end
end
local function join(p: Player)
	if owner then
		return
	end
	owner = p
	p:SetAttribute("V2Equipment", 1)
	local function start(c: Model)
		local h = c:WaitForChild("Humanoid") :: Humanoid
		c:WaitForChild("HumanoidRootPart")
		if c ~= p.Character or p ~= (owner :: Player?) then
			return
		end
		reset(p, s.mode)
		h.Died:Once(function()
			if p == (owner :: Player?) and c == p.Character then
				reset(p, s.mode)
			end
		end)
		local hand = c:WaitForChild(
			if h.RigType == Enum.HumanoidRigType.R15 then "RightHand" else "Right Arm",
			5
		)
		if hand and hand:IsA("BasePart") and c == p.Character then
			local gear = Gear.build(1)
			Gear.mount(gear, hand, c:FindFirstChild("RightLowerArm") :: BasePart?)
			gear.Parent = c
		end
	end
	p.CharacterAdded:Connect(start)
	if p.Character then
		task.spawn(start, p.Character)
	end
end
Players.PlayerAdded:Connect(join)
for _, p in Players:GetPlayers() do
	join(p)
end
Players.PlayerRemoving:Connect(function(p)
	if owner == p then
		owner = nil
		reset(p, "A")
	end
end)
local function animate(p: Player, kind: string, target: Vector3?, metal: Part)
	motion:FireAllClients({
		actor = p,
		kind = kind,
		target = target,
		metal = metal,
		tier = 1,
		time = workspace:GetServerTimeNow(),
	})
end
local function pull(p: Player, source: Part, t: number)
	local key = source:GetAttribute("NodeKey")
	local metal = source:Clone()
	Body.clean(metal)
	for k in metal:GetAttributes() do
		metal:SetAttribute(k, nil)
	end
	metal.Name = "Loaded metal"
	metal.CanCollide, metal.CanQuery, metal.CanTouch = false, false, false
	metal:SetAttribute("Owner", p.UserId)
	metal:SetAttribute("EquipmentTier", 1)
	metal:SetAttribute("SourceName", source.Name)
	metal:SetAttribute("CapturedAt", t)
	metal:SetAttribute("PullDuration", Profile.pullLight)
	metal:SetAttribute("PullOrigin", source.CFrame)
	metal:SetAttribute("RailSlot", #held + 1)
	metal.Parent = world
	source:SetAttribute("Depleted", true)
	source.CanCollide = false
	source.Transparency, source.CanQuery = 1, false
	pullAt = t + 0.8
	world:SetAttribute("ReadyAt", pullAt)
	animate(p, "pull", metal.Position, metal)
	local cycle = s
	local store = key ~= "core" and #held < 2
	if store then
		table.insert(held, metal)
		world:SetAttribute("Stored", #held)
	end
	if key == "stock" then
		task.delay(Profile.recovery, function()
			if cycle ~= s then
				return
			end
			source.Transparency, source.CanQuery, source.CanCollide = 0, true, true
			source:SetAttribute("Depleted", false)
		end)
	elseif key == "release" then
		cycle.released = true
	end
	task.delay(Profile.pullLight, function()
		if cycle ~= s or not root(p) then
			return
		end
		if store then
			animate(p, "stored", nil, metal)
		else
			metal:Destroy()
		end
		if key == "core" then
			cycle.won = true
			world:SetAttribute("Won", true)
		end
	end)
end
local function launch(p: Player, r: BasePart, aim: Vector3, t: number)
	local metal = held[1]
	local origin = r.Position + Vector3.yAxis
	local delta = aim - origin
	if
		not metal
		or t - (metal:GetAttribute("CapturedAt") :: number) < Profile.pullLight
		or not (delta.Magnitude > 0.01 and delta.Magnitude < 200)
	then
		return
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { r.Parent :: Model }
	local hit = workspace:Raycast(origin, delta.Unit * 90, params)
	local target = if hit then hit.Position else origin + delta.Unit * 90
	table.remove(held, 1)
	world:SetAttribute("Stored", #held)
	launchAt = t + 0.4
	local flight = math.max(0.1, (target - metal.Position).Magnitude / 150)
	metal:SetAttribute("FlightAt", t)
	metal:SetAttribute("FlightDuration", flight)
	metal:SetAttribute("FlightTarget", target)
	metal:SetAttribute("FlightReleaseDelay", Motion.releaseDelay)
	metal:SetAttribute("Launched", true)
	animate(p, "launch", target, metal)
	local cycle = s
	task.delay(flight + Motion.releaseDelay, function()
		if cycle ~= s then
			return
		end
		metal:Destroy()
		if hit then
			motion:FireAllClients({
				kind = "impact",
				position = target,
				hit = true,
				normal = hit.Normal,
			})
			if hit.Instance == bay.pad and root(p) then
				Cycle.strike(s, workspace:GetServerTimeNow())
			end
		end
	end)
end
action.OnServerEvent:Connect(function(p: Player, round: any, verb: any, target: any)
	if p ~= owner or generation ~= round then
		return
	end
	local t = workspace:GetServerTimeNow()
	local r = root(p)
	if not r then
		return
	end
	if verb == "A" or verb == "B" or verb == "reset" then
		if t >= resetAt then
			resetAt = t + 0.2
			reset(p, if verb == "reset" then s.mode else verb)
		end
	elseif not s.won then
		if
			verb == "pull"
			and t >= pullAt
			and typeof(target) == "Instance"
			and target:IsA("Part")
			and target:IsDescendantOf(world)
			and Field.ready(target, r, #held)
		then
			pull(p, target, t)
		elseif verb == "launch" and t >= launchAt and typeof(target) == "Vector3" then
			launch(p, r, target, t)
		end
	end
end)
Run.Heartbeat:Connect(function(dt)
	local t = workspace:GetServerTimeNow()
	bay.update(t, dt)
	local r = owner and root(owner)
	if not r then
		return
	end
	for i, m in held do
		m:SetAttribute("RailSlot", i)
		local goal = r.CFrame * Motion.rail(1, i, t, m.Size, #held)
		Body.move(
			m,
			Motion.pull(
				m:GetAttribute("PullOrigin") :: CFrame,
				goal,
				r.Position,
				t - (m:GetAttribute("CapturedAt") :: number),
				Profile.pullLight
			)
		)
	end
end)

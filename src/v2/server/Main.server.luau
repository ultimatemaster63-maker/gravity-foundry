--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Economy = require(script.Parent.Economy)
local Gear = require(game.ReplicatedStorage.GravityFoundryShared.Gear)
local remote = Instance.new("RemoteEvent")
remote.Name = "V2Action"
remote.Parent = game.ReplicatedStorage.GravityFoundryShared
local world = Instance.new("Folder")
world.Name = "GravityFoundryV2Runtime"
world.Parent = workspace
local steel, copper, jade =
	Color3.fromRGB(40, 54, 59), Color3.fromRGB(151, 112, 78), Color3.fromRGB(131, 191, 178)
local function part(
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = name, size, cf, color
	p.Material = material or Enum.Material.Metal
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = world
	return p
end
part(
	"Quay",
	Vector3.new(72, 3, 80),
	CFrame.new(0, -2, -18),
	Color3.fromRGB(96, 99, 93),
	Enum.Material.Concrete
)
part(
	"Coastal water",
	Vector3.new(500, 1, 500),
	CFrame.new(0, -5, 0),
	Color3.fromRGB(54, 91, 99),
	Enum.Material.Glass
)
for _, x in { -34, 34 } do
	part("Dock edge", Vector3.new(1, 1, 80), CFrame.new(x, 0, -18), steel)
	for z = -50, 10, 12 do
		part("Bollard", Vector3.new(1.5, 2, 1.5), CFrame.new(x, 0.5, z), copper).Shape =
			Enum.PartType.Cylinder
	end
end
for _, x in { -25, 25 } do
	part("Crane leg", Vector3.new(2, 25, 3), CFrame.new(x, 12, -28), steel)
end
part("Lifting gantry", Vector3.new(54, 3, 4), CFrame.new(0, 25, -28), Color3.fromRGB(186, 96, 60))
part("Hoist cable", Vector3.new(0.2, 10, 0.2), CFrame.new(-12, 18, -28), steel)
for i = 0, 9 do
	local angle = math.rad(45 + i * 27)
	part(
		"Open lifting jaw",
		Vector3.new(1, 2, 1),
		CFrame.new(-12 + math.cos(angle) * 3, 10 + math.sin(angle) * 3, -28)
			* CFrame.Angles(0, 0, angle),
		copper
	)
end
for z = -46, 12, 8 do
	part(
		"Maintenance route",
		Vector3.new(0.5, 0.05, 3),
		CFrame.new(0, -0.45, z),
		Color3.fromRGB(186, 96, 60)
	)
end
local spawn = Instance.new("SpawnLocation")
spawn.Name = "Maintenance bay"
spawn.Size = Vector3.new(8, 1, 8)
spawn.CFrame = CFrame.new(0, 0, 14)
spawn.Anchored, spawn.Neutral = true, true
spawn.Transparency = 1
spawn.Parent = world
local deposits = {}
for i, pos in ipairs({ Vector3.new(-7, 1.3, 5), Vector3.new(7, 1.3, 5), Vector3.new(-12, 1.3, -8) }) do
	part(
		"Deposit bed",
		Vector3.new(7, 2, 5),
		CFrame.new(pos - Vector3.new(0, 1, 0)),
		steel,
		Enum.Material.Slate
	)
	local p = part(
		"Metal deposit " .. i,
		Vector3.new(3, 1.2, 2),
		CFrame.new(pos) * CFrame.Angles(0.2, i * 0.6, 0.15),
		copper,
		Enum.Material.CorrodedMetal
	)
	p:SetAttribute("Deposit", true)
	table.insert(deposits, p)
end
local target = part("Impact target", Vector3.new(8, 7, 1), CFrame.new(0, 4, -23), steel)
part("Target core", Vector3.new(3, 3, 0.15), CFrame.new(0, 4, -22.4), Color3.fromRGB(215, 165, 75))
part("Target stand", Vector3.new(2, 3, 2), CFrame.new(0, 1, -23), steel)
local light = game:GetService("Lighting")
light.ClockTime, light.Brightness = 14, 2
light.Ambient = Color3.fromRGB(115, 122, 124)
local states: { [Player]: any } = {}
local function root(p: Player): BasePart?
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return if h and h.Health > 0 and r and r:IsA("BasePart") then r else nil
end
local function sync(p: Player, message: string?)
	local s = states[p]
	remote:FireClient(p, {
		salvage = s.ledger.salvage,
		stored = #s.held,
		capacity = 2,
		hits = s.hits,
		message = message,
	})
end
local function clear(s: any)
	for _, p in s.held do
		p:Destroy()
	end
	s.held = {}
end
local function join(p: Player)
	local s = {
		ledger = Economy.new(),
		held = {},
		lastPull = 0,
		lastLaunch = 0,
		cooldowns = {},
		hits = 0,
		serial = 0,
	}
	states[p] = s
	p.CharacterAdded:Connect(function(c)
		clear(s)
		local hand = c:WaitForChild("RightHand", 5)
		if hand and hand:IsA("BasePart") then
			local model = Gear.build(1)
			model:PivotTo(hand.CFrame)
			for _, piece in model:GetDescendants() do
				if piece:IsA("BasePart") then
					piece.Anchored = false
					local w = Instance.new("WeldConstraint")
					w.Part0 = hand
					w.Part1 = piece
					w.Parent = piece
				end
			end
			model.Parent = c
		end
		sync(p)
	end)
end
Players.PlayerAdded:Connect(join)
for _, p in Players:GetPlayers() do
	join(p)
end
Players.PlayerRemoving:Connect(function(p)
	clear(states[p])
	states[p] = nil
end)
remote.OnServerEvent:Connect(function(p: Player, action: any, aim: any)
	local s = states[p]
	local r = root(p)
	if not s or not r then
		return
	end
	if action == "state" then
		sync(p)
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
	local now = os.clock()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { p.Character }
	if action == "pull" then
		if now - s.lastPull < 0.8 then
			return
		end
		s.lastPull = now
		if #s.held >= 2 then
			sync(p, "Field rail full — launch a piece")
			return
		end
		local chosen: BasePart? = nil
		local best = 0.85
		local dir = aim - r.Position
		if dir.Magnitude < 0.01 then
			return
		end
		for _, d in deposits do
			local delta = d.Position - r.Position
			local score = delta.Unit:Dot(dir.Unit)
			local hit = workspace:Raycast(r.Position, delta, params)
			if
				delta.Magnitude <= 18
				and score > best
				and now >= (s.cooldowns[d] or 0)
				and hit
				and hit.Instance == d
			then
				chosen = d
				best = score
			end
		end
		if not chosen then
			sync(p, "Aim at a metal deposit within 18 studs")
			return
		end
		s.cooldowns[chosen] = now + 2
		local metal = part("Loaded metal", Vector3.new(1.2, 0.45, 1), chosen.CFrame, copper)
		metal.CanCollide, metal.CanQuery, metal.CanTouch = false, false, false
		metal:SetAttribute("Owner", p.UserId)
		table.insert(s.held, metal)
		sync(p, "Metal extracted • loaded")
	elseif action == "launch" then
		if now - s.lastLaunch < 0.4 then
			return
		end
		s.lastLaunch = now
		if #s.held == 0 then
			sync(p, "Hold E at a deposit to load metal")
			return
		end
		local delta = aim - r.Position
		if delta.Magnitude < 0.01 then
			return
		end
		local metal = table.remove(s.held, 1)
		local origin = r.Position + Vector3.new(0, 1, 0)
		local hit = workspace:Raycast(origin, delta.Unit * 90, params)
		local destination = if hit then hit.Position else origin + delta.Unit * 90
		metal.CFrame = CFrame.new(origin)
		TweenService:Create(
			metal,
			TweenInfo.new((destination - origin).Magnitude / 100),
			{ CFrame = CFrame.new(destination) }
		):Play()
		task.delay((destination - origin).Magnitude / 100, function()
			metal:Destroy()
			if states[p] ~= s then
				return
			end
			if hit and (hit.Instance == target or hit.Instance.Name == "Target core") then
				s.serial += 1
				Economy.claim(s.ledger, "impact:" .. s.serial, "salvage", 10)
				s.hits += 1
				sync(p, "Confirmed hit • +10 Salvage")
				target.Color = jade
				task.delay(0.2, function()
					target.Color = steel
				end)
			end
		end)
		sync(p)
	end
end)
RunService.Heartbeat:Connect(function()
	for p, s in states do
		local r = root(p)
		if r then
			for i, metal in s.held do
				local desired = r.CFrame
					* CFrame.new(if i == 1 then -2 else 2, 1.3, 1.4)
					* CFrame.Angles(0, 0, 0.2)
				metal.CFrame = metal.CFrame:Lerp(desired, 0.25)
			end
		elseif #s.held > 0 then
			clear(s)
			sync(p)
		end
	end
end)

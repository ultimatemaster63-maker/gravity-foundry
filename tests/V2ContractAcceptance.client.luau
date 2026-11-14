--!strict
-- Opt-in Studio acceptance. Uses the actual action remotes and nearby prompts.
if not game:GetService("RunService"):IsStudio() then
	return
end
local player = game.Players.LocalPlayer
local remote = game.ReplicatedStorage.GravityFoundryShared.V2Action
local world = workspace:WaitForChild("GravityFoundryV2Runtime")
local latest: any = nil
local count = 0
local controls = require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
controls:Disable()
local evade = false
local dodge = game:GetService("RunService").Heartbeat:Connect(function()
	if not evade then
		return
	end
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h then
		return
	end
	for _, warning in world:GetChildren() do
		if warning:IsA("BasePart") and warning.Name == "Committed machine attack" then
			local d = r.Position - warning.Position
			if
				math.abs(d.X) < warning.Size.X / 2 + 1
				and math.abs(d.Z) < warning.Size.Z / 2 + 1
			then
				h:MoveTo(r.Position + Vector3.new(if d.X >= 0 then 10 else -10, 0, 0))
			end
		end
	end
end)
remote.OnClientEvent:Connect(function(s)
	latest = s
end)
local function check(ok: boolean, message: string)
	assert(ok, "REBUILD FAIL: " .. message)
	count += 1
	print("REBUILD PASS", count, message)
end
local function request(action: string, value: any?)
	remote:FireServer(action, value)
	task.wait(0.95)
end
local function move(pos: Vector3)
	player.Character:PivotTo(CFrame.new(pos))
	task.wait(0.35)
end
local function source(key: string): BasePart
	for _, p in world:GetChildren() do
		if p:IsA("BasePart") and p:GetAttribute("NodeKey") == key then
			return p
		end
	end
	error("Missing source " .. key)
end
local function pull(key: string)
	request("pull", { node = key })
end
local function shoot(pos: Vector3)
	request("launch", pos)
end
local function trigger(partName: string)
	local part = world:FindFirstChild(partName) :: BasePart
	move(part.Position + Vector3.new(0, 2, 5))
	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	assert(prompt and prompt.Enabled, "Prompt disabled: " .. partName)
	prompt:InputHoldBegin()
	task.wait(0.15)
	prompt:InputHoldEnd()
	task.wait(0.8)
	request("state")
end
local function reload(key: string, pos: Vector3)
	move(pos)
	if source(key):GetAttribute("MetalClass") == "Heavy" then
		task.wait(3.2)
	end
	while latest.depleted[key] do
		task.wait(0.25)
	end
	pull(key)
	check(latest.stored > 0, "physical ammunition loaded: " .. key)
end
local function damageEnemy(
	name: string,
	key: string,
	supplyPos: Vector3,
	firingPos: Vector3,
	limit: number
)
	local enemy = world:FindFirstChild(name) :: Model
	for _ = 1, limit do
		if enemy:GetAttribute("Health") <= 0 then
			break
		end
		if latest.stored == 0 then
			reload(key, supplyPos)
		end
		move(firingPos)
		shoot(enemy.PrimaryPart.Position)
	end
	check(enemy:GetAttribute("Health") == 0, "defeated " .. name .. " with earned equipment")
end
local ok, err = pcall(function()
	request("state")
	check(latest.equipped == 1 and not latest.owned, "starts as Rusthand")
	-- All three starting metal objects, traced through accepted capture and proxy.
	for i = 1, 3 do
		local key = "scrap:" .. i
		local src = source(key)
		move(src.Position + Vector3.new(0, 3, 6))
		local before = latest.stored
		pull(key)
		check(latest.stored == before + 1, key .. " server accepted and stored")
		local proxy = workspace.MagneticPresentation:FindFirstChild("Suspended " .. src.Name)
		check(
			proxy ~= nil and proxy.Transparency == 0 and proxy.LocalTransparencyModifier == 0,
			key .. " visible suspension"
		)
		shoot(Vector3.new(0, 4, -23))
		task.wait(0.3)
		check(
			latest.stored == before and proxy.Parent == nil,
			key .. " launched and temporary field cleaned"
		)
	end
	for i = 1, 3 do
		local key = "ferrite:" .. i
		move(source(key).Position + Vector3.new(0, 3, 6))
		local before, currency = latest.stored, latest.ferrite
		pull(key)
		check(
			latest.stored == before and latest.ferrite == currency + 2,
			key .. " explicitly currency, no lost ammunition"
		)
	end
	check(latest.learnedExtraction and latest.learnedLaunch, "tutorial retains completed actions")
	damageEnemy(
		"Inspection Sentry",
		"ammo:recycler",
		Vector3.new(7, 4, -12),
		Vector3.new(15, 4, -21),
		4
	)
	check(latest.processingReleased, "Rusthand releases inspection shutter")
	trigger("Processing lift console")
	check(
		latest.contractStage == 1 and not latest.feedRestored,
		"loading mission begins at feed jam"
	)
	reload("mission:feed", Vector3.new(-15, 4, -58))
	check(
		latest.feedRestored and source("mission:feed"):GetAttribute("Depleted"),
		"coupling removed and supply restored"
	)
	-- Allow a real attack to land: damage must be possible with a readable warning.
	move(Vector3.new(0, 4, -64))
	local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
	local hp = humanoid.Health
	task.wait(4)
	check(humanoid.Health < hp, "security attacks pressure and damage a stationary player")
	evade = true
	-- Rusthand shield extraction is only valid in a recovery window.
	move(Vector3.new(0, 4, -65))
	local shield = source("component:shield")
	for _ = 1, 80 do
		if not shield:GetAttribute("ExtractionLocked") then
			break
		end
		task.wait(0.1)
	end
	if latest.stored >= latest.capacity then
		shoot(world["Shield Carrier"].PrimaryPart.Position)
	end
	pull("component:shield")
	check(
		shield:GetAttribute("Depleted") == true,
		"Rusthand removes carrier defence for ammunition"
	)
	damageEnemy(
		"Shield Carrier",
		"ammo:lane:a",
		Vector3.new(-17, 4, -62),
		Vector3.new(0, 4, -65),
		7
	)
	damageEnemy(
		"Loading Sentry",
		"ammo:lane:a",
		Vector3.new(-17, 4, -62),
		Vector3.new(-12, 4, -79),
		5
	)
	check(
		latest.securityCleared and not latest.inductionKit,
		"single authored pair unlocks physical kit recovery"
	)
	trigger("Induction kit locker")
	check(
		latest.contractStage == 2 and latest.inductionKit and latest.salvage >= latest.inductionCost,
		"mission pays fitting cost without farming"
	)
	move(Vector3.new(-18, 4, -96))
	request("forge")
	request("buy")
	request("close")
	check(latest.owned and latest.equipped == 2, "Forge grants earned Induction")
	move(Vector3.new(0, 4, -96))
	pull("mission:baffle")
	check(
		latest.baffleRemoved and latest.heavyStored >= 1,
		"Induction removes physical baffle and stores heavy metal"
	)
	while latest.stored < 3 do
		reload("ammo:chamber:a", Vector3.new(-18, 4, -108))
	end
	move(Vector3.new(0, 4, -109))
	request("volley", Vector3.new(0, 3.2, -120))
	task.wait(1)
	request("state")
	check(
		latest.stored == 0 and latest.relaysCleared,
		"Volley disables interlock group with three real projectiles"
	)
	damageEnemy(
		"Separator Warden",
		"ammo:chamber:heavy",
		Vector3.new(17, 4, -110),
		Vector3.new(0, 4, -129),
		12
	)
	check(latest.contractStage == 3, "Warden disabled")
	trigger("Separator restart terminal")
	check(latest.contractStage == 4, "facility restarted")
	local balance = latest.salvage
	trigger("Separator restart terminal")
	check(
		latest.contractStage == 1
			and latest.owned
			and latest.salvage == balance
			and not latest.feedRestored
			and not latest.baffleRemoved,
		"replay resets machinery and retains earned equipment"
	)
	player:SetAttribute("RebuildAcceptance", "PASSED")
	print("REBUILD ACCEPTANCE COMPLETE", count)
end)
if not ok then
	player:SetAttribute("RebuildAcceptance", "FAILED")
	warn(err)
end
dodge:Disconnect()
controls:Enable()

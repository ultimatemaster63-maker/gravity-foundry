--!strict
-- Opt-in Studio fixture. Uses the shipped remotes; never grants equipment or currency.
if not game:GetService("RunService"):IsStudio() then
	return
end
local player = game.Players.LocalPlayer
local remote =
	game.ReplicatedStorage:WaitForChild("GravityFoundryShared"):WaitForChild("V2Action") :: RemoteEvent
local world = workspace:WaitForChild("GravityFoundryV2Runtime")
local latest: any = nil
local count = 0
remote.OnClientEvent:Connect(function(s)
	latest = s
end)
local function check(ok: boolean, message: string)
	assert(ok, "CONTRACT FAIL: " .. message)
	count += 1
	print("CONTRACT PASS", count, message)
end
local function request(action: string, value: any?)
	remote:FireServer(action, value)
	task.wait(1.05)
end
local function move(pos: Vector3, look: Vector3?)
	local c = player.Character or player.CharacterAdded:Wait()
	c:PivotTo(CFrame.new(pos))
	task.wait(0.7)
	if look then
		workspace.CurrentCamera.CFrame =
			CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, look)
		task.wait(0.2)
	end
end
local function pull(name: string)
	local source = world:FindFirstChild(name) :: BasePart
	request("pull", { node = source:GetAttribute("NodeKey") })
end
local function waitFor(test: () -> boolean, seconds: number, message: string)
	local untilTime = os.clock() + seconds
	repeat
		task.wait(0.2)
	until test() or os.clock() > untilTime
	check(test(), message)
end
local function manual(phase: string, test: () -> boolean)
	player:SetAttribute("ContractTestPhase", phase)
	print("CONTRACT MANUAL", phase)
	waitFor(test, 180, phase)
end
local function fireAt(name: string)
	local e = world:FindFirstChild(name) :: Model
	request("launch", e.PrimaryPart.Position)
end
local ok, err = pcall(function()
	repeat
		task.wait(0.5)
		remote:FireServer("state")
	until latest
	move(Vector3.new(0, 4, 10))
	pull("Exposed drive coupling")
	pull("Metal deposit 2")
	check(latest.stored == 2 and latest.salvage == 10, "fresh extraction credits and two slots")
	move(Vector3.new(12, 4, 4))
	pull("Ferrite seam 1")
	pull("Ferrite seam 2")
	pull("Ferrite seam 3")
	check(
		latest.ferrite == 6 and latest.stored == 2,
		"upgrade resources collect with full combat storage"
	)
	pull("Ferrite seam 3")
	check(latest.ferrite == 6, "duplicate Ferrite credit rejected")
	move(Vector3.new(7, 4, -8))
	pull("Recycling scrap outlet")
	check(
		latest.stored == 2 and not latest.depleted["ammo:recycler"],
		"full ammunition storage preserves recycler stock"
	)
	request("launch", Vector3.new(0, 4, -22.4))
	check(latest.hits == 1 and latest.salvage == 20, "practice launch confirmed")
	move(Vector3.new(15, 4, -19))
	fireAt("Inspection Sentry")
	move(Vector3.new(7, 4, -16))
	pull("Recycling scrap outlet")
	fireAt("Inspection Sentry")
	move(Vector3.new(7, 4, -12))
	pull("Recycling scrap outlet")
	move(Vector3.new(15, 4, -19))
	fireAt("Inspection Sentry")
	check(
		latest.kills == 1 and latest.processingReleased,
		"introductory Sentry defeat releases route"
	)
	move(Vector3.new(5, 4, -51), Vector3.new(5, 1, -52))
	manual("OPEN_GATE", function()
		return latest.contractStage == 1
	end)
	for wave = 1, 3 do
		move(Vector3.new(3, 4, -65))
		local shield = world:FindFirstChild("Carrier shield plate") :: BasePart
		waitFor(function()
			return not shield:GetAttribute("ExtractionLocked")
		end, 12, "carrier exposes mount")
		pull("Carrier shield plate")
		check(shield:GetAttribute("Depleted") == true, "Rusthand removes shield in wave " .. wave)
		local countBefore = latest.stored
		pull("Carrier shield plate")
		check(latest.stored == countBefore, "component cannot duplicate")
		for shot = 1, 6 do
			if (world["Loading Sentry"] :: Model):GetAttribute("Health") == 0 then
				break
			end
			if latest.stored == 0 then
				move(Vector3.new(-17, 4, -62))
				pull("Lane scrap outlet A")
			end
			move(Vector3.new(-14, 4, -78))
			fireAt("Loading Sentry")
		end
		check(
			(world["Loading Sentry"] :: Model):GetAttribute("Health") == 0,
			"gunner defeated with Rusthand"
		)
		for shot = 1, 8 do
			if (world["Shield Carrier"] :: Model):GetAttribute("Health") == 0 then
				break
			end
			move(Vector3.new(-17, 4, -62))
			pull("Lane scrap outlet A")
			move(Vector3.new(3, 4, -62))
			fireAt("Shield Carrier")
		end
		check(
			(world["Shield Carrier"] :: Model):GetAttribute("Health") == 0,
			"carrier defeated with Rusthand"
		)
		if wave < 3 then
			check(not latest.inductionKit and latest.contractStage == 1, "kit waits for final wave")
			move(Vector3.new(0, 4, -61))
			task.wait(5.5)
		end
	end
	check(
		latest.contractStage == 2 and latest.inductionKit and latest.salvage >= latest.inductionCost,
		"earned contract covers recipe"
	)
	move(Vector3.new(0, 4, -110))
	check(player.Character:GetPivot().Position.Z > -103, "next room locked before Induction")

	move(Vector3.new(-18, 4, -96))
	request("forge")
	request("buy")
	request("close")
	check(latest.owned and latest.equipped == 2, "lane Forge purchases and fits Induction")
	check(latest.routeOpen, "forged Induction releases physical security gate")
	move(Vector3.new(17, 4, -110))
	pull("Chamber heavy flywheel")
	check(latest.nextMetal == "HEAVY", "Induction extracts heavy stock")
	move(Vector3.new(0, 4, -125))
	fireAt("Separator Warden")
	check(
		(world["Separator Warden"] :: Model):GetAttribute("MotionState") == "staggered",
		"heavy hit interrupts Warden"
	)
	move(Vector3.new(-6, 4, -132), Vector3.new(-6, 6, -146))
	pull("Warden sweep regulator")
	check(
		(world["Warden sweep regulator"] :: BasePart):GetAttribute("Depleted") == true,
		"functional Warden regulator removed"
	)
	move(Vector3.new(0, 4, -130))
	fireAt("Separator Warden")
	local hp = (world["Separator Warden"] :: Model):GetAttribute("Health")
	check(hp == 288, "heavy regulator reused for confirmed 72 damage")
	move(Vector3.new(17, 4, -110))
	pull("Chamber heavy flywheel")
	move(Vector3.new(-18, 4, -108))
	pull("Chamber scrap outlet A")
	task.wait(2)
	move(Vector3.new(17, 4, -110))
	pull("Chamber heavy flywheel")
	move(Vector3.new(18, 4, -125))
	pull("Chamber scrap outlet B")
	move(Vector3.new(0, 4, -96), Vector3.new(0, 4, -130))
	check(latest.stored == 4, "four mixed pieces available for visual review")
	manual("STORAGE_REVIEW", function()
		return player:GetAttribute("StorageReviewed") == true
	end)
	request("volley", Vector3.new(0, 6, -80))
	check(
		latest.stored == 0 and latest.volleyReadyAt > workspace:GetServerTimeNow(),
		"Volley atomically consumes ammo and starts cooldown"
	)
	check(
		player.PlayerGui.BreakerQuayHUD.MagneticVolley.Visible,
		"right-side Volley indicator visible"
	)
	-- Death recovery retains equipment/rewards and resets the unfinished machine.
	local balance = latest.salvage
	local humanoid = player.Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.Health = 0
	player.CharacterAdded:Wait()
	task.wait(2)
	request("state")
	check(
		latest.owned and latest.salvage == balance and latest.stored == 0,
		"death retains progression and clears held metal"
	)
	check(player.Character:GetPivot().Position.Z < -90, "respawn uses lane checkpoint")
	task.wait(8)
	check(
		(world["Separator Warden"] :: Model):GetAttribute("Health") == 432,
		"abandoned boss encounter resets"
	)
	for _ = 1, 6 do
		move(Vector3.new(17, 4, -110))
		pull("Chamber heavy flywheel")
		move(Vector3.new(0, 4, -125))
		fireAt("Separator Warden")
		task.wait(1.4)
	end
	check(
		latest.contractStage == 3,
		"major encounter can be defeated with recoverable heavy supply"
	)
	move(Vector3.new(0, 4, -132), Vector3.new(0, 2, -136))
	local preReward = latest.salvage
	manual("RESTART_SEPARATOR", function()
		return latest.contractStage == 4
	end)
	check(latest.salvage == preReward + 90, "restart grants exactly one completion reward")
	manual("REPLAY_CONTRACT", function()
		return latest.contractStage == 1
	end)
	check(
		latest.owned and latest.salvage == preReward + 90 and latest.contractCycle == 2,
		"replay retains gear and economy"
	)
	check(
		(world["Carrier shield plate"] :: BasePart):GetAttribute("Depleted") == false,
		"replay restores authored components"
	)
	player:SetAttribute("ContractTestPhase", "PASSED")
	print("CONTRACT ACCEPTANCE COMPLETE", count)
end)
if not ok then
	player:SetAttribute("ContractTestPhase", "FAILED")
	warn(err)
end

--!strict
-- Optional Studio-only acceptance runner. Excluded from the playable project.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end
local p = game.Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("GravityFoundryShared")
local remote = shared:WaitForChild("V2Action") :: RemoteEvent
local latest: any = nil
remote.OnClientEvent:Connect(function(s)
	latest = s
end)
local world = workspace:WaitForChild("GravityFoundryV2Runtime")
local passed = 0
local function check(ok: boolean, message: string)
	assert(ok, "V2 ACCEPTANCE: " .. message)
	passed += 1
	print("V2 PASS", passed, message)
end
local function request(action: string, value: any?)
	remote:FireServer(action, value)
	task.wait(0.95)
end
local function move(pos: Vector3)
	local c = p.Character or p.CharacterAdded:Wait()
	c:PivotTo(CFrame.new(pos))
	task.wait(0.4)
end
local function pull(name: string)
	request("pull", { node = (world:FindFirstChild(name) :: BasePart):GetAttribute("NodeKey") })
end
local function launch(pos: Vector3)
	request("launch", pos)
end
local ok, err = pcall(function()
	repeat
		task.wait(0.5)
		remote:FireServer("state")
	until latest ~= nil
	move(Vector3.new(-19, 4, 14))
	request("forge")
	request("buy")
	check(
		latest.equipped == 1 and latest.salvage == 0 and not latest.owned,
		"unaffordable purchase rejected"
	)
	request("close")
	move(Vector3.new(20, 4, -3))
	pull("Heavy flywheel")
	check(latest.stored == 0 and latest.salvage == 0, "Rusthand cannot extract heavy machinery")
	move(Vector3.new(0, 4, 10))
	pull("Exposed drive coupling")
	check(latest.stored == 1 and latest.salvage == 5, "fresh scrap credits and loads")
	local coupling = world:FindFirstChild("Exposed drive coupling") :: BasePart
	check(
		coupling.Transparency == 1 and coupling:GetAttribute("Depleted") == true,
		"coupling leaves its socket"
	)
	pull("Exposed drive coupling")
	check(latest.stored == 1 and latest.salvage == 5, "coupling cannot be extracted twice")
	pull("Metal deposit 2")
	check(latest.stored == 2, "Rusthand two-slot capacity")
	local before = latest.salvage
	request("pull", Vector3.new(0, 500, 0))
	check(latest.salvage == before and latest.stored == 2, "invalid aim rejected")
	launch(Vector3.new(0, 4, -22.4))
	launch(Vector3.new(0, 4, -22.4))
	check(latest.salvage == 30 and latest.stored == 0, "launch consumes metal and awards two hits")
	move(Vector3.new(12, 4, 4))
	pull("Ferrite seam 1")
	pull("Ferrite seam 2")
	pull("Ferrite seam 3")
	check(
		latest.ferrite == 4 and latest.stored == 2 and not latest.depleted["ferrite:3"],
		"full storage rejects Ferrite before source consumption"
	)
	for _ = 1, 8 do
		remote:FireServer("pull", { node = "ferrite:3" })
	end
	task.wait(1)
	request("state")
	check(
		latest.ferrite == 4 and latest.stored == 2 and not latest.depleted["ferrite:3"],
		"rapid full-storage requests preserve stock and balances"
	)
	launch(Vector3.new(0, 4, -22.4))
	pull("Ferrite seam 3")
	check(
		latest.ferrite == 6 and latest.stored == 2,
		"remaining Ferrite loads after freeing one slot"
	)
	local ferrite = latest.ferrite
	pull("Ferrite seam 3")
	check(latest.ferrite == ferrite, "depleted seams cannot duplicate credit")
	launch(Vector3.new(0, 4, -22.4))
	launch(Vector3.new(0, 4, -22.4))
	check(latest.salvage == 60, "recipe earned through gameplay")
	move(Vector3.new(-19, 4, 14))
	request("forge")
	request("buy")
	check(
		latest.owned and latest.equipped == 2 and latest.salvage == 10 and latest.ferrite == 0,
		"atomic recipe purchase and auto-equip"
	)
	request("buy")
	check(latest.salvage == 10 and latest.ferrite == 0, "duplicate purchase does not deduct")
	request("equip", 1)
	check(latest.capacity == 2 and latest.reach == 18, "owned Rusthand equips")
	request("equip", 2)
	check(
		latest.capacity == 4 and latest.reach == 24,
		"owned Induction equips with real statistics"
	)
	request("close")
	move(Vector3.new(12, 4, 4))
	task.wait(30)
	pull("Ferrite seam 1")
	pull("Ferrite seam 2")
	pull("Ferrite seam 3")
	move(Vector3.new(0, 4, 10))
	pull("Metal deposit 2")
	check(latest.stored == 4, "Induction stores four distinct pieces")
	move(Vector3.new(-19, 4, 14))
	request("forge")
	request("equip", 1)
	check(
		latest.stored == 4 and latest.equipped == 2,
		"equipment downgrade cannot silently discard ammunition"
	)
	request("close")
	move(Vector3.new(0, 4, 10))
	for _ = 1, 5 do
		remote:FireServer("launch", Vector3.new(0, 20, 80))
	end
	task.wait(1)
	request("state")
	check(latest.stored == 3, "rapid launch burst consumes only one field slot")
	move(Vector3.new(18, 4, -13))
	local pin = world:FindFirstChild("Shutter shear pin") :: BasePart
	launch(pin.Position)
	check(not latest.processingReleased, "reinforced pin resists light metal")
	move(Vector3.new(15, 4, -20))
	task.wait(6)
	local hum = (p.Character :: Model):FindFirstChildOfClass("Humanoid")
	check(
		hum ~= nil and hum.Health < 100,
		"sentry telegraph applies damage to a stationary character"
	)
	if script:GetAttribute("HeavyRoute") then
		while latest.stored > 0 do
			launch(Vector3.new(15, 30, 80))
		end
		move(Vector3.new(20, 4, -3))
		p.CameraMode = Enum.CameraMode.Classic
		p.CameraMinZoomDistance, p.CameraMaxZoomDistance = 12, 12
		task.wait(0.5)
		local focus = p.Character.HumanoidRootPart.Position + Vector3.new(0, 1.5, 0)
		workspace.CurrentCamera.CFrame =
			CFrame.lookAt(focus - (world["Heavy flywheel"].Position - focus).Unit * 12, focus)
		workspace:SetAttribute("V2ManualHeavy", "extract")
		local deadline = os.clock() + 90
		repeat
			task.wait(0.2)
			remote:FireServer("state")
		until latest.heavyStored == 1 or os.clock() > deadline
		check(latest.heavyStored == 1, "actual player E extracts heavy stock in third person")
		move(Vector3.new(18, 4, -13))
		p.CameraMinZoomDistance, p.CameraMaxZoomDistance = 0.5, 128
		p.CameraMode = Enum.CameraMode.LockFirstPerson
		task.wait(0.5)
		workspace.CurrentCamera.CFrame =
			CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, pin.Position)
		workspace:SetAttribute("V2ManualHeavy", "launch")
		deadline = os.clock() + 90
		repeat
			task.wait(0.2)
			remote:FireServer("state")
		until latest.processingReleased or os.clock() > deadline
		check(
			latest.processingReleased and latest.kills == 0,
			"actual player shot bypasses security without a Sentry kill"
		)
		local old = p.Character :: Model
		(old:FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
		repeat
			task.wait(0.2)
		until p.Character ~= old and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		p.CameraMode = Enum.CameraMode.Classic
		task.wait(1)
		request("state")
		check(
			latest.processingReleased and latest.owned and latest.kills == 0,
			"mechanical bypass survives death without combat credit"
		)
		move(Vector3.new(23, 4, -13))
		workspace:SetAttribute("V2AcceptanceNeedsConsole", true)
		deadline = os.clock() + 90
		repeat
			task.wait(0.2)
			remote:FireServer("state")
		until latest.processingActive or os.clock() > deadline
		check(latest.processingActive, "respawned player completes bypass route with console F")
		workspace:SetAttribute("V2AcceptanceNeedsConsole", false)
		workspace:SetAttribute("V2ManualHeavy", "complete")
		task.wait(2)
		for _, slat in world["Jammed processing shutter"]:GetChildren() do
			check(slat.Position.Y > 6, "bypass shutter opens")
		end
		print("V2 HEAVY ROUTE COMPLETE", passed)
		workspace:SetAttribute("V2AcceptancePassed", passed)
		return
	end
	launch(Vector3.new(15, 4, -36))
	check(latest.enemyHP == 36, "light metal deals a readable partial hit")
	launch(Vector3.new(15, 4, -36))
	check(latest.enemyHP == 0 and latest.kills == 1, "two light hits defeat Sentry")
	check(latest.salvage >= 25, "enemy reward credited to participant")
	check(latest.processingReleased, "defeating Sentry remotely releases the shutter latch")
	local beforeDeath = p.Character :: Model
	(beforeDeath:FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	repeat
		task.wait(0.2)
	until p.Character ~= beforeDeath
		and p.Character
		and p.Character:FindFirstChild("HumanoidRootPart")
	task.wait(1)
	request("state")
	check(
		latest.processingReleased and not latest.processingActive and latest.owned,
		"released latch survives death before console activation"
	)
	move(Vector3.new(23, 4, -13))
	workspace:SetAttribute("V2AcceptanceNeedsConsole", true)
	local consoleDeadline = os.clock() + 90
	repeat
		task.wait(0.5)
		remote:FireServer("state")
	until latest.processingActive or os.clock() > consoleDeadline
	check(latest.processingActive, "player activates processing console using F")
	workspace:SetAttribute("V2AcceptanceNeedsConsole", false)
	task.wait(1.6)
	local gate = world:FindFirstChild("Jammed processing shutter") :: Model
	for _, slat in gate:GetChildren() do
		check((slat :: BasePart).Position.Y > 6, "shutter opens a traversable passage")
	end
	local ui = p.PlayerGui:FindFirstChild("BreakerQuayHUD")
	check(ui ~= nil, "new HUD exists")
	if ui then
		check(
			ui.ObjectiveTracker.Heading.Text == "PROCESSING ACCESS RESTORED",
			"completed shutter has an explicit completed objective"
		)
		check(
			ui.ResourceLedger.Salvage.Text == tostring(latest.salvage),
			"HUD shows confirmed Salvage"
		)
		check(
			ui.FieldRail.Capacity.Text == latest.stored .. " / " .. latest.capacity,
			"HUD tracks storage"
		)
	end
	check(
		latest.droneUnlocked and latest.droneActive,
		"first Sentry victory unlocks and deploys Scavenger"
	)
	local collections = latest.droneCollections
	move(Vector3.new(15, 4, -30))
	task.wait(2)
	request("state")
	check(latest.droneCollections == collections, "Scavenger pauses collection in combat zone")
	local seam = world:FindFirstChild("Metal deposit 3") :: BasePart
	move(seam.Position + Vector3.new(0, 2.7, 6))
	task.wait(2)
	request("state")
	check(latest.droneCollections == collections + 1, "Scavenger collects nearby visible scrap")
	local balance = latest.salvage
	pull("Metal deposit 3")
	check(latest.salvage == balance, "drone and manual extraction share depletion cooldown")
	move(Vector3.new(7, 4, 10))
	task.wait(9)
	request("state")
	check(
		latest.droneCollections == collections + 2,
		"Scavenger observes recovery interval at second source"
	)
	move(seam.Position + Vector3.new(0, 2.7, 6))
	local calibrationDeadline = os.clock() + 22
	repeat
		task.wait(0.5)
		remote:FireServer("state")
	until latest.droneCollections >= 3 or os.clock() > calibrationDeadline
	check(
		latest.droneCollections == 3 and latest.droneReach == 10,
		"three recoveries calibrate companion reach"
	)
	check(latest.enemyHP == 72, "Sentry respawns with full health")
	task.wait(0.2) -- Let the next rendered frame consume the confirmed calibration state.
	check(
		ui.ObjectiveTracker.Heading.Text == "PROCESSING ACCESS RESTORED",
		"calibration completes first-session objective"
	)
	request("drone")
	check(not latest.droneActive, "Scavenger can be recalled")
	local function droneCount(): number
		local count = 0
		for _, v in world:GetChildren() do
			if v.Name == "Scavenger Drone" and v:GetAttribute("Owner") == p.UserId then
				count += 1
				for _, part in v:GetDescendants() do
					if part:IsA("BasePart") then
						check(
							part.Anchored
								and not part.CanCollide
								and not part.CanQuery
								and not part.CanTouch,
							"safe companion part"
						)
					end
				end
			end
		end
		return count
	end
	check(droneCount() == 0, "recall removes companion geometry")
	request("drone")
	check(droneCount() == 1, "deployment creates exactly one companion")
	local oldCharacter = p.Character :: Model
	(oldCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid).Health = 0
	task.wait(0.5)
	check(droneCount() == 0, "death removes companion immediately")
	local deadline = os.clock() + 12
	repeat
		task.wait(0.2)
	until (
			p.Character ~= oldCharacter
			and p.Character
			and p.Character:FindFirstChild("HumanoidRootPart")
		) or os.clock() > deadline
	check(p.Character ~= oldCharacter, "player respawns")
	task.wait(1)
	request("state")
	check(
		latest.owned and latest.droneUnlocked and latest.equipped == 2 and latest.stored == 0,
		"respawn retains unlocks and clears ammunition"
	)
	check(droneCount() == 1, "respawn restores one active companion")
	request("drone")
	print("V2 ACCEPTANCE COMPLETE", passed)
	workspace:SetAttribute("V2AcceptancePassed", passed)
end)
if not ok then
	warn(err)
	workspace:SetAttribute("V2AcceptanceError", tostring(err))
end

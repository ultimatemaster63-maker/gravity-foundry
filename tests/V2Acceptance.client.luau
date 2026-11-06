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
	request("pull", (world:FindFirstChild(name) :: BasePart).Position)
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
		latest.ferrite == 6 and latest.stored == 2,
		"three Ferrite claims and overflow compression"
	)
	local ferrite = latest.ferrite
	pull("Ferrite seam 3")
	check(latest.ferrite == ferrite, "depleted seams cannot duplicate credit")
	launch(Vector3.new(0, 4, -22.4))
	launch(Vector3.new(0, 4, -22.4))
	check(latest.salvage == 50, "recipe earned through gameplay")
	move(Vector3.new(-19, 4, 14))
	request("forge")
	request("buy")
	check(
		latest.owned and latest.equipped == 2 and latest.salvage == 0 and latest.ferrite == 0,
		"atomic recipe purchase and auto-equip"
	)
	request("buy")
	check(latest.salvage == 0 and latest.ferrite == 0, "duplicate purchase does not deduct")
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
	move(Vector3.new(15, 4, -20))
	task.wait(6)
	local hum = (p.Character :: Model):FindFirstChildOfClass("Humanoid")
	check(
		hum ~= nil and hum.Health < 100,
		"sentry telegraph applies damage to a stationary character"
	)
	launch(Vector3.new(15, 4, -36))
	check(latest.enemyHP == 0 and latest.kills == 1, "Induction defeats sentry with one heavy hit")
	check(latest.salvage >= 25, "enemy reward credited to participant")
	local ui = p.PlayerGui:FindFirstChild("BreakerQuayHUD")
	check(ui ~= nil, "new HUD exists")
	if ui then
		check(ui.ObjectiveTracker.Heading.Text == "QUAY SECURED", "onboarding reaches completion")
		check(
			ui.ResourceLedger.Salvage.Text == tostring(latest.salvage),
			"HUD shows confirmed Salvage"
		)
		check(
			ui.FieldRail.Capacity.Text == latest.stored .. " / " .. latest.capacity,
			"HUD tracks storage"
		)
	end
	print("V2 ACCEPTANCE COMPLETE", passed)
	workspace:SetAttribute("V2AcceptancePassed", passed)
end)
if not ok then
	warn(err)
	workspace:SetAttribute("V2AcceptanceError", tostring(err))
end

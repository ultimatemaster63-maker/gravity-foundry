--!strict
-- Opt-in only: inject into a fresh unpublished Studio session, never the shipping place.
if not game:GetService("RunService"):IsStudio() then
	return
end
local player = game.Players.LocalPlayer
local remote = game.ReplicatedStorage.GravityFoundryShared:WaitForChild("V2Action") :: RemoteEvent
local world = workspace:WaitForChild("GravityFoundryV2Runtime")
local latest: any = nil
local count = 0
local listener = remote.OnClientEvent:Connect(function(s)
	latest = s
end)
local function check(ok: boolean, message: string)
	assert(ok, message)
	count += 1
	print("UPDATE 1 PASS", count, message)
end
local function request(a: string, value: any?)
	remote:FireServer(a, value)
	task.wait(1)
end
local function move(pos: Vector3)
	(player.Character :: Model):PivotTo(CFrame.new(pos))
	task.wait(0.5)
end
local function source(key: string): BasePart
	for _, p in world:GetChildren() do
		if p:IsA("BasePart") and p:GetAttribute("NodeKey") == key then
			return p
		end
	end
	error("Missing source: " .. key)
end
local ok, err = pcall(function()
	request("state")
	move(Vector3.new(1, 3, 13))
	request("pull", { node = "training:scrap" })
	check(latest.tutorialStage == 2, "Successful extraction advances tutorial")
	check(
		latest.stored == 1 and source("training:scrap").Transparency == 1,
		"Source disappears and one round loads"
	)
	request("pull", { node = "training:scrap" })
	check(latest.stored == 1, "Duplicate request rejected")
	request("launch", Vector3.new(0, 4, -22))
	check(latest.tutorialStage == 3 and latest.stored == 0, "Actual launch advances tutorial")
	move(Vector3.new(6, 3, -10))
	request("pull", { node = "ammo:recycler" })
	request("pull", { node = "ammo:recycler:batch:2" })
	check(latest.stored == 2, "Rusthand capacity preserved")
	move(Vector3.new(-3, 3, 13))
	request("pull", { node = "training:regulator" })
	check(latest.tutorialStage == 4 and latest.stored == 2, "Full storage still allows dismantling")
	local drop = source("drop:1")
	check(drop.CanQuery and not drop.Anchored, "Physical recoverable drop created")
	request("launch", Vector3.new(0, 8, -20))
	move(drop.Position + Vector3.new(0, 2, 3))
	request("pull", { node = "drop:1" })
	check(latest.stored == 2, "Detached component recovered")
	request("tutorialSkip")
	check(latest.tutorialStage == 0, "Skip exits training")
	move(Vector3.new(5, 3, 13))
	local balance = latest.salvage
	request("tutorialReplay")
	check(
		latest.tutorialStage == 1 and latest.stored == 2 and latest.salvage == balance,
		"Replay retains ammunition and resources"
	)
	request("tutorialSkip")
	move(Vector3.new(7, 4, -12))
	request("launch", Vector3.new(30, 12, -10))
	request("launch", Vector3.new(30, 12, -10))
	for _, key in { "ammo:recycler:batch:3", "ammo:recycler:batch:4" } do
		request("pull", { node = key })
		request("launch", Vector3.new(30, 12, -10))
	end
	local keys = {
		"ammo:recycler",
		"ammo:recycler:batch:2",
		"ammo:recycler:batch:3",
		"ammo:recycler:batch:4",
	}
	for _, key in keys do
		check(source(key):GetAttribute("Depleted"), "Batch stays depleted: " .. key)
	end
	task.wait(13)
	for _, key in keys do
		check(not source(key):GetAttribute("Depleted"), "Recovery batch produced: " .. key)
	end
	check(latest.salvage == balance, "Recycler produces no currency")
	local before = latest.stored
	move(Vector3.new(12, 4, 1))
	request("pull", { node = "ferrite:2" })
	check(latest.ferrite == 2 and latest.stored == before, "Ferrite remains currency only")
end)
listener:Disconnect()
player:SetAttribute("Update1Acceptance", if ok then "PASSED" else "FAILED")
if ok then
	print("UPDATE 1 ACCEPTANCE COMPLETE", count)
else
	warn(err)
end

-- Run only after the 32-check Update2Acceptance route, at completed Atlas research.
--!strict
-- Opt-in Studio only. Real action remotes/prompts; scripted positioning, not a normal-input playthrough.
-- Focused mechanics QA: temporarily raise the test Humanoid health from Server before execution.
-- Never insert this runner or the test health setup into a shipping place.
assert(game:GetService("RunService"):IsStudio())
local player = game.Players.LocalPlayer
local remote = game.ReplicatedStorage.GravityFoundryShared.V2Action
local world = workspace:WaitForChild("GravityFoundryV2Runtime")
local latest: any = nil
local checks = 32
local listener = remote.OnClientEvent:Connect(function(s)
	latest = s
end)
local function check(ok: boolean, text: string)
	assert(ok, "UPDATE2 FAIL: " .. text)
	checks += 1
	print("UPDATE2 PASS", checks, text)
end
local function request(action: string, value: any?)
	remote:FireServer(action, value)
	task.wait(0.95)
end
local function move(pos: Vector3)
	player.Character:PivotTo(CFrame.new(pos))
	task.wait(0.45)
end
local function source(key: string): BasePart
	for _, p in world:GetChildren() do
		if p:IsA("BasePart") and p:GetAttribute("NodeKey") == key then
			return p
		end
	end
	error("missing " .. key)
end
local function pull(key: string)
	request("pull", { node = key })
end
local function trigger(name: string)
	local p = world[name]
	move(p.Position + Vector3.new(0, 2, 5))
	task.wait(0.8) -- Allow position replication before the server validates prompt distance.
	local prompt = p:FindFirstChildOfClass("ProximityPrompt")
	assert(prompt and prompt.Enabled, "disabled prompt " .. name)
	prompt:InputHoldBegin()
	task.wait(0.3)
	prompt:InputHoldEnd()
	task.wait(0.8)
	request("state")
end
local function reload(zone: number)
	move(
		if zone == 0
			then Vector3.new(7, 4, -9)
			else if zone == 1 then Vector3.new(-17, 4, -60) else Vector3.new(-18, 4, -106)
	)
	for _ = 1, 100 do
		for _, p in world:GetChildren() do
			if
				p:IsA("BasePart")
				and p:GetAttribute("NodeKey")
				and ((p:GetAttribute("Wreck") and latest.stored == 0 and latest.equipped == 2) or p:GetAttribute(
					"CombatSupply"
				) or string.sub(p:GetAttribute("NodeKey") or "", 1, 5) == "drop:")
				and not p:GetAttribute("Depleted")
				and not p:GetAttribute("ExtractionLocked")
				and (p:GetAttribute("MetalClass") ~= "Heavy" or latest.equipped == 2)
			then
				local z = if p.Position.Z > -57 then 0 else if p.Position.Z > -103 then 1 else 2
				if z == zone then
					local before = latest.stored
					move(p.Position + Vector3.new(0, 3, 5))
					pull(p:GetAttribute("NodeKey"))
					if latest.stored > before then
						return
					end
				end
			end
		end
		task.wait(0.2)
	end
	error("no recoverable ammunition in zone " .. zone)
end
local function defeat(name: string, zone: number, pos: Vector3, limit: number)
	local enemy = world[name]
	for _ = 1, limit do
		if enemy:GetAttribute("Health") <= 0 then
			break
		end
		if latest.stored == 0 then
			reload(zone)
		end
		move(pos)
		request("launch", enemy.PrimaryPart.Position)
	end
	check(enemy:GetAttribute("Health") == 0, "defeated " .. name)
end
local dodge = { Disconnect = function() end }
task.spawn(function()
	local ok, err = pcall(function()
		request("state")
		while latest.stored > 0 do
			request("launch", Vector3.new(0, 18, -130))
		end
		local feed = source("ammo:chamber:a")
		move(feed.Position + Vector3.new(0, 3, 5))
		pull("ammo:chamber:a")
		task.wait(4)
		check(
			not feed:GetAttribute("Depleted") and not feed:GetAttribute("ExtractionLocked"),
			"feeder replenishes while another round is held"
		)
		pull("ammo:chamber:a")
		task.wait(4)
		local n = 0
		for _, v in world:GetChildren() do
			if v:GetAttribute("NodeKey") == "ammo:chamber:a" then
				n += 1
			end
		end
		check(
			n == 1 and not feed:GetAttribute("Depleted"),
			"repeated one-piece output reuses a single source without stock accumulation"
		)
		move(Vector3.new(-18, 4, -111))
		request("volley", Vector3.new(28, 4, -113))
		task.wait(2)
		check(latest.stored == 0, "Volley consumes the real batch")
		trigger("Separator restart terminal")
		check(
			latest.equipped == 1
				and not latest.owned
				and not latest.inductionKit
				and latest.capacity == 2,
			"replay resets ownership kit and equipped gear to Rusthand"
		)
		check(
			not world["Induction kit locker"]:FindFirstChildOfClass("ProximityPrompt").Enabled,
			"replay case guarded again"
		)
		move(Vector3.new(-13, 4, -49))
		pull("mission:feed")
		move(Vector3.new(0, 4, -66))
		local shield = source("component:shield")
		for _ = 1, 120 do
			if not shield:GetAttribute("ExtractionLocked") then
				break
			end
			task.wait(0.1)
		end
		pull("component:shield")
		defeat("Shield Carrier", 1, Vector3.new(13, 4, -69), 8)
		defeat("Loading Sentry", 1, Vector3.new(-12, 4, -79), 6)
		trigger("Induction kit locker")
		move(Vector3.new(-18, 4, -96))
		request("forge")
		request("buy")
		request("close")
		check(
			latest.owned and latest.equipped == 2,
			"Induction can be recovered and fitted after replay"
		)
	end)

	dodge:Disconnect()
	listener:Disconnect()
	player:SetAttribute("Update2Acceptance", if ok then "PASSED" else "FAILED")
	player:SetAttribute("Update2Checks", checks)
	if ok then
		print("UPDATE2 COMPLETE", checks)
	else
		warn(err)
	end
end)

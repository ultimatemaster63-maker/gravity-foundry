--!strict
-- Opt-in Studio only. Real action remotes/prompts; scripted positioning, not a normal-input playthrough.
-- Focused mechanics QA: temporarily raise the test Humanoid health from Server before execution.
-- Never insert this runner or the test health setup into a shipping place.
assert(game:GetService("RunService"):IsStudio())
local player = game.Players.LocalPlayer
local remote = game.ReplicatedStorage.GravityFoundryShared.V2Action
local world = workspace:WaitForChild("GravityFoundryV2Runtime")
local latest: any = nil
local checks = 0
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
		check(latest.equipped == 1, "Rusthand retained")
		defeat("Inspection Sentry", 0, Vector3.new(15, 4, -23), 5)
		check(latest.processingReleased, "inspection releases processing")
		local wreck = source("wreck:1")
		check(
			#wreck:GetChildren() > 10 and wreck:GetAttribute("MetalClass") == "Heavy",
			"recognisable multipart heavy wreck"
		)
		move(wreck.Position + Vector3.new(0, 2, 6))
		pull("wreck:1")
		check(
			latest.stored == 0 and not wreck:GetAttribute("Depleted"),
			"Rusthand cannot capture heavy wreck"
		)
		trigger("Processing lift console")
		move(Vector3.new(-13, 4, -49))
		pull("mission:feed")
		check(latest.feedRestored, "generator shaft extraction powers line")
		check(world["Generator power indicator"].Color.G > 0.5, "generator visibly illuminated")
		task.wait(3)
		local batch = 0
		for _, p in world:GetChildren() do
			if
				p:IsA("BasePart")
				and string.sub(p:GetAttribute("NodeKey") or "", 1, 11) == "ammo:lane:a"
			then
				batch += 1
			end
		end
		check(batch == 3, "three physical offcuts per batch")
		move(Vector3.new(0, 4, -66))
		local shield = source("component:shield")
		for _ = 1, 100 do
			if not shield:GetAttribute("ExtractionLocked") then
				break
			end
			task.wait(0.1)
		end
		pull("component:shield")
		check(shield:GetAttribute("Depleted") == true, "carrier shield dismantled")
		defeat("Shield Carrier", 1, Vector3.new(13, 4, -69), 8)
		defeat("Loading Sentry", 1, Vector3.new(-12, 4, -79), 6)
		trigger("Induction kit locker")
		move(Vector3.new(-18, 4, -96))
		request("forge")
		request("buy")
		request("close")
		check(latest.owned and latest.equipped == 2, "Induction forged through existing economy")
		while latest.stored > 0 do
			request("launch", Vector3.new(0, 8, -90))
		end
		local w: BasePart? = nil
		for _, p in world:GetChildren() do
			if p:IsA("BasePart") and p:GetAttribute("Wreck") and p.Position.Z < -57 then
				w = p
				break
			end
		end
		assert(w, "missing combat wreck")
		move(w.Position + Vector3.new(0, 3, 6))
		pull(w:GetAttribute("NodeKey"))
		check(latest.stored == 4, "one robot occupies whole field rail")
		local body: BasePart? = nil
		for _, p in world:GetChildren() do
			if p:IsA("BasePart") and p.Name == "Loaded metal" and p:GetAttribute("Wreck") then
				body = p
			end
		end
		check(body ~= nil and #body:GetChildren() > 5, "held wreck preserves body pieces")
		pull(w:GetAttribute("NodeKey"))
		check(latest.stored == 4, "wreck cannot duplicate")
		move(Vector3.new(0, 4, -96))
		pull("mission:baffle")
		check(
			latest.baffleRemoved and latest.stored == 4,
			"full-wreck rail still dismantles heavy baffle"
		)
		move(Vector3.new(0, 4, -110))
		request("launch", world["Interlock Sentry 2"].PrimaryPart.Position)
		check(latest.stored == 0, "whole robot launched once")
		for i = 1, 3 do
			defeat("Interlock Sentry " .. i, 2, Vector3.new((i - 2) * 5, 4, -110), 3)
		end
		check(latest.relaysCleared, "security interlock cleared")
		local boss = world["Separator Warden"]
		while latest.stored < latest.capacity do
			reload(2)
		end
		for _, key in { "component:sweep", "component:press" } do
			local component = source(key)
			move(component.Position + Vector3.new(0, 0, 10))
			for _ = 1, 90 do
				if not component:GetAttribute("ExtractionLocked") then
					break
				end
				task.wait(0.1)
			end
			pull(key)
			check(component:GetAttribute("Depleted") == true, "regulator removed: " .. key)
		end
		check(latest.stored == 4, "full rail permits both regulator removals")
		check(
			boss:GetAttribute("BossPhase") == 2,
			"both regulators mechanically open central compartment"
		)
		local assembly = world["Warden central assembly"]
		for _ = 1, 8 do
			if boss:GetAttribute("BossPhase") == 3 then
				break
			end
			if latest.stored == 0 then
				reload(2)
			end
			move(Vector3.new(0, 5, -133))
			request("launch", assembly.Position)
		end
		check(boss:GetAttribute("BossPhase") == 3, "central assembly weakened; core extractable")
		while latest.stored < latest.capacity do
			-- Preserve arena recovery rules: top up at unused entry stock rather than requesting new stock while holding rounds.
			reload(0)
		end
		move(Vector3.new(0, 5, -136))
		pull("mission:warden-core")
		check(latest.stored == 4, "quest core secures even with full rail")
		check(
			latest.contractStage == 3 and latest.coreSecured and latest.owned,
			"core extraction shuts boss down; Induction retained"
		)
		trigger("Separator restart terminal")
		check(latest.contractStage == 4, "post-boss facility restarted")
		move(Vector3.new(-7, 4, -162))
		pull("mission:annex-lock")
		check(latest.annexReleased, "new environmental gantry interaction")
		trigger("Resonance research cradle")
		check(
			latest.researchComplete and player:GetAttribute("V2ResonanceResearch") == true,
			"Tier 3 research recorded without granting third gauntlet"
		)
		trigger("Atlas coupling console")
		check(
			latest.atlasCalibrated
				and player:GetAttribute("V2AtlasCalibrated") == true
				and latest.equipped == 2,
			"Atlas coupling calibrated while retaining Induction and unique core"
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

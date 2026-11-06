--!strict
-- Optional Studio-only observer. Run alongside V2Acceptance; never in the playable build.
if not game:GetService("RunService"):IsStudio() then
	return
end
local player = game.Players.LocalPlayer
local remote =
	game.ReplicatedStorage:WaitForChild("GravityFoundryShared"):WaitForChild("V2Motion") :: RemoteEvent
local events: { [string]: number } = {}
local movingMetal, posing, actuating = false, false, false
local directionalField, launchTrail = false, false
remote.OnClientEvent:Connect(function(event)
	events[event.kind] = (events[event.kind] or 0) + 1
	if event.actor == player and event.kind == "pull" then
		local metal = event.metal
		local start = if metal then metal.Position else Vector3.zero
		task.delay(0.22, function()
			for _, fx in workspace.GravityFoundryMotionFX:GetChildren() do
				if
					fx:IsA("Beam")
					and fx.Attachment0
					and fx.Attachment1
					and fx.Attachment0.Parent == metal
					and fx.Attachment1.Parent.Name == "FieldEmitter"
				then
					directionalField = true
				end
			end
			local c = player.Character
			local gear = c and c:FindFirstChild("GravityGauntlet")
			if gear and (gear:GetAttribute("AnimationEnergy") or 0) > 0.2 then
				posing = true
			end
			if metal and metal.Parent and (metal.Position - start).Magnitude > 0.1 then
				movingMetal = true
			end
			for _, d in (if gear then gear:GetDescendants() else {}) do
				if
					d:IsA("Motor6D")
					and d:GetAttribute("Mechanism")
					and d.Transform.Position.Magnitude > 0.005
				then
					actuating = true
				end
			end
		end)
	elseif event.actor == player and event.kind == "launch" then
		task.delay(0.02, function()
			if event.metal and event.metal:FindFirstChildOfClass("Trail") then
				launchTrail = true
			end
		end)
	end
end)
task.spawn(function()
	repeat
		task.wait(0.25)
	until workspace:GetAttribute("V2AcceptancePassed")
		or workspace:GetAttribute("V2AcceptanceError")
	if workspace:GetAttribute("V2AcceptanceError") then
		return
	end
	task.wait(1.2)
	local passed = 0
	local function check(ok: boolean, description: string)
		assert(ok, "MOTION FAIL: " .. description)
		passed += 1
		print("MOTION PASS", passed, description)
	end
	check((events.pull or 0) >= 3, "server-confirmed extraction events")
	check((events.launch or 0) >= 3, "server-confirmed launch events")
	check((events.impact or 0) >= 3, "bounded impact feedback")
	check((events.equip or 0) >= 2, "equipment activation events")
	check(movingMetal, "metal travels between source and rail")
	check(posing, "gauntlet activation energy reaches the R15 rig")
	check(actuating, "mechanical Motor6D actuators move")
	check(directionalField, "directional field connects actual metal to gauntlet emitter")
	check(launchTrail, "launched metal carries a short motion trail")
	local c = player.Character :: Model
	local gear = c:FindFirstChild("GravityGauntlet") :: Model
	for _, d in gear:GetDescendants() do
		if d:IsA("BasePart") then
			check(
				not d.Anchored and not d.CanCollide and d.Massless,
				"safe equipped part: " .. d.Name
			)
		end
	end
	local shoulder = c:FindFirstChild("RightShoulder", true)
	check(shoulder ~= nil, "actual R15 shoulder joint")
	check((gear:GetAttribute("AnimationEnergy") or 0) < 0.01, "animation returns to idle")
	check(#workspace.GravityFoundryMotionFX:GetChildren() <= 24, "effects remain bounded")
	local camera = workspace.CurrentCamera
	local reticle = player.PlayerGui.GravityFoundryAim.Reticle
	local centre = reticle.AbsolutePosition + reticle.AbsoluteSize / 2
	local displayedRay = camera:ScreenPointToRay(centre.X, centre.Y)
	local launchRay =
		camera:ViewportPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	check(
		(displayedRay.Direction - launchRay.Direction).Magnitude < 0.001,
		"visible crosshair matches launch ray"
	)
	workspace:SetAttribute("V2MotionAcceptancePassed", passed)
	print("MOTION ACCEPTANCE COMPLETE", passed)
end)

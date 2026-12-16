--!strict
-- First person leads; Q offers a collision-aware shoulder camera with free aiming.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local player = Players.LocalPlayer
local shoulder = false
local yaw, pitch = 0, 0
player.CameraMode = Enum.CameraMode.LockFirstPerson
CAS:BindAction("V2ShoulderCamera", function(_, state)
	if state ~= Enum.UserInputState.Begin or player:GetAttribute("V2ForgeOpen") then
		return Enum.ContextActionResult.Pass
	end
	shoulder = not shoulder
	local look = workspace.CurrentCamera.CFrame.LookVector
	yaw, pitch = math.atan2(-look.X, -look.Z), math.asin(look.Y)
	player:SetAttribute("V2ShoulderCamera", shoulder)
	player.CameraMode = if shoulder
		then Enum.CameraMode.Classic
		else Enum.CameraMode.LockFirstPerson
	workspace.CurrentCamera.CameraType = if shoulder
		then Enum.CameraType.Scriptable
		else Enum.CameraType.Custom
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonR3)
UIS.InputChanged:Connect(function(input: InputObject, processed: boolean)
	if
		shoulder
		and not processed
		and not player:GetAttribute("V2ForgeOpen")
		and input.UserInputType == Enum.UserInputType.MouseMovement
	then
		yaw -= input.Delta.X * 0.003
		pitch = math.clamp(pitch - input.Delta.Y * 0.003, -1.05, 1.05)
	end
end)
RunService:BindToRenderStep(
	"FoundryShoulderCamera",
	Enum.RenderPriority.Camera.Value + 1,
	function()
		local c = player.Character
		local root = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local open = player:GetAttribute("V2ForgeOpen") == true
		if open then
			UIS.MouseBehavior = Enum.MouseBehavior.Default
			UIS.MouseIconEnabled = true
			return
		end
		if not shoulder or not root or not h or h.Health <= 0 then
			return
		end
		UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
		UIS.MouseIconEnabled = false
		local cam = workspace.CurrentCamera
		local pivot = CFrame.new(root.Position + Vector3.new(0, 1.5, 0))
			* CFrame.Angles(0, yaw, 0)
			* CFrame.Angles(pitch, 0, 0)
		local desired = (pivot * CFrame.new(2.2, 0.5, 7)).Position
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { c }
		local hit = workspace:Raycast(pivot.Position, desired - pivot.Position, params)
		local pos = if hit
			then hit.Position + (pivot.Position - hit.Position).Unit * 0.4
			else desired
		cam.CFrame = CFrame.lookAt(pos, pos + pivot.LookVector)
		cam.Focus = CFrame.new(root.Position)
		for _, v in c:GetDescendants() do
			if v:IsA("BasePart") then
				v.LocalTransparencyModifier = if (pos - root.Position).Magnitude < 2 then 1 else 0
			end
		end
	end
)

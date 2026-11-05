--!strict
local Players = game:GetService("Players")
local CAS = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local remote =
	game.ReplicatedStorage:WaitForChild("GravityFoundryShared"):WaitForChild("V2Action") :: RemoteEvent
local gui = Instance.new("ScreenGui")
gui.Name = "BreakerQuayHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local function text(name: string, size: UDim2, pos: UDim2, value: string): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.Size = size
	t.Position = pos
	t.BackgroundColor3 = Color3.fromRGB(17, 26, 30)
	t.BackgroundTransparency = 0.15
	t.BorderSizePixel = 0
	t.TextColor3 = Color3.fromRGB(215, 211, 199)
	t.Font = Enum.Font.BuilderSans
	t.TextSize = 18
	t.TextWrapped = true
	t.Text = value
	t.Parent = gui
	return t
end
local resources = text(
	"Resources",
	UDim2.fromOffset(240, 56),
	UDim2.fromOffset(16, 86),
	"SALVAGE 0  •  METAL 0 / 2"
)
local objective = text(
	"Objective",
	UDim2.new(0.9, 0, 0, 60),
	UDim2.new(0.05, 0, 0, 16),
	"BREAKER QUAY\nFind a metal deposit • hold E to extract"
)
local feedback = text(
	"Feedback",
	UDim2.new(0.6, 0, 0, 40),
	UDim2.new(0.2, 0, 1, -90),
	"Hold E / Pull   •   Click / Launch   •   Aim at the amber target"
)
local reticle = text("Reticle", UDim2.fromOffset(24, 24), UDim2.new(0.5, -12, 0.5, -12), "+")
reticle.BackgroundTransparency = 1
local held = false
local clock = 0
local function aim(): Vector3
	local camera = workspace.CurrentCamera
	local v = camera.ViewportSize
	local ray = camera:ViewportPointToRay(v.X / 2, v.Y / 2)
	return ray.Origin + ray.Direction * 80
end
CAS:BindAction("V2Pull", function(_, state)
	held = state == Enum.UserInputState.Begin or state == Enum.UserInputState.Change
	if held then
		remote:FireServer("pull", aim())
	end
	return Enum.ContextActionResult.Sink
end, true, Enum.KeyCode.E, Enum.KeyCode.ButtonL2)
CAS:BindAction("V2Launch", function(_, state)
	if state == Enum.UserInputState.Begin then
		remote:FireServer("launch", aim())
	end
	return Enum.ContextActionResult.Sink
end, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
CAS:SetTitle("V2Pull", "PULL")
CAS:SetTitle("V2Launch", "LAUNCH")
CAS:SetPosition("V2Pull", UDim2.new(1, -170, 1, -160))
CAS:SetPosition("V2Launch", UDim2.new(1, -80, 1, -230))
remote.OnClientEvent:Connect(function(s)
	resources.Text = string.format("SALVAGE %d\nMETAL %d / %d", s.salvage, s.stored, s.capacity)
	objective.Text = if s.stored == 0
		then "BREAKER QUAY\nHold E at a metal deposit to load your field rail"
		else "BREAKER QUAY\nAim at the amber target • click to launch"
	if s.hits > 0 then
		objective.Text = "BREAKER QUAY • "
			.. s.hits
			.. " CONFIRMED HITS\nExtract → load → launch • earn 10 Salvage per hit"
	end
	if s.message then
		feedback.Text = s.message
	end
end)
RunService.RenderStepped:Connect(function(dt)
	clock += dt
	if held and clock > 0.85 then
		clock = 0
		remote:FireServer("pull", aim())
	end
end)
remote:FireServer("state")

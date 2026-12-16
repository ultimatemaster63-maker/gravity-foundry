--!strict
local player = game:GetService("Players").LocalPlayer
local CAS = game:GetService("ContextActionService")
local UIS = game:GetService("UserInputService")
local shared = game.ReplicatedStorage:WaitForChild("GravityFoundryShared")
local remote = shared:WaitForChild("V2Action") :: RemoteEvent
local world = workspace:WaitForChild("GravityFoundryV2Runtime")
local Field = require(shared:WaitForChild("Field"))
local FX = require(script.Parent.MagneticFX)
local UI = require(script.Parent.Instrument)
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.Parent =
	"Recovery", false, true, player:WaitForChild("PlayerGui")
local panel = UI.frame("Run", gui, UDim2.fromOffset(460, 74), UDim2.new(0.5, -230, 0, 48))
local title =
	UI.text("Objective", panel, UDim2.fromOffset(292, 32), UDim2.fromOffset(12, 2), "", 16, true)
local hint =
	UI.text("Mechanism", panel, UDim2.fromOffset(436, 32), UDim2.fromOffset(12, 36), "", 15)
local dot =
	UI.text("Sight", gui, UDim2.fromOffset(20, 20), UDim2.new(0.5, -10, 0.5, -10), "+", 21, true)
dot.TextXAlignment = Enum.TextXAlignment.Center
dot.TextStrokeTransparency = 0.35
local status =
	UI.text("Field", gui, UDim2.fromOffset(380, 30), UDim2.new(0.5, -190, 0.5, 26), "", 15, true)
status.TextXAlignment = Enum.TextXAlignment.Center
status.TextStrokeTransparency = 0.2
local rail = UI.frame("Rusthand", gui, UDim2.fromOffset(350, 36), UDim2.new(0.5, -175, 1, -50))
local slots = UI.text("Rail", rail, UDim2.fromScale(1, 1), UDim2.new(), "", 14, true)
slots.TextXAlignment = Enum.TextXAlignment.Center
local highlight = Instance.new("Highlight")
highlight.DepthMode = Enum.HighlightDepthMode.Occluded
highlight.FillColor, highlight.FillTransparency, highlight.OutlineColor = UI.jade, 0.8, UI.cream
highlight.Parent = workspace
local held = false
local nextPull = 0
local function selectMode(mode: string)
	held = false
	remote:FireServer(world:GetAttribute("Round"), mode)
end
for i, mode in { "A", "B", "reset" } do
	local key = ({ Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.R })[i]
	local button = UI.button(
		mode,
		panel,
		UDim2.fromOffset(if i == 3 then 70 else 36, 32),
		UDim2.fromOffset(302 + (i - 1) * 40, 5),
		({ "1 A", "2 B", "R Reset" })[i],
		function()
			selectMode(mode)
		end
	)
	button.TextSize = 14
	CAS:BindAction("Bay" .. mode, function(_, state)
		if state == Enum.UserInputState.Begin then
			selectMode(mode)
		end
		return Enum.ContextActionResult.Sink
	end, false, key, ({ Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadRight, Enum.KeyCode.DPadDown })[i])
end
local function aim(): (Instance?, Vector3)
	local cam = workspace.CurrentCamera
	local v = cam.ViewportSize / 2
	local ray = cam:ViewportPointToRay(v.X, v.Y)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character :: Model }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 90, params)
	return if hit then hit.Instance else nil,
		if hit then hit.Position else ray.Origin + ray.Direction * 90
end
CAS:BindAction("V2Pull", function(_, state)
	held = state == Enum.UserInputState.Begin or state == Enum.UserInputState.Change
	nextPull = 0
	return Enum.ContextActionResult.Sink
end, true, Enum.KeyCode.E, Enum.KeyCode.ButtonL2)
CAS:BindAction("V2Launch", function(_, state)
	if state == Enum.UserInputState.Begin then
		local _, position = aim()
		remote:FireServer(world:GetAttribute("Round"), "launch", position)
	end
	return Enum.ContextActionResult.Sink
end, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
CAS:SetTitle("V2Pull", "PULL")
CAS:SetTitle("V2Launch", "LAUNCH")
CAS:SetPosition("V2Pull", UDim2.new(1, -170, 1, -160))
CAS:SetPosition("V2Launch", UDim2.new(1, -80, 1, -230))
world:GetAttributeChangedSignal("Round"):Connect(function()
	held = false
	nextPull = 0
end)
UIS.WindowFocusReleased:Connect(function()
	held = false
end)
local scale = Instance.new("UIScale")
scale.Parent = panel
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 48)
game:GetService("RunService").RenderStepped:Connect(function()
	local mode = world:GetAttribute("Mode") or "A"
	local stored = world:GetAttribute("Stored") or 0
	local won = world:GetAttribute("Won")
	local t = workspace:GetServerTimeNow()
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local target = aim()
	local ready = not won
		and r
		and r:IsA("BasePart")
		and h
		and h.Health > 0
		and target
		and target:IsA("BasePart")
		and target:IsDescendantOf(world)
		and Field.ready(target, r, stored)
		and t >= (world:GetAttribute("ReadyAt") or 0)
	local active = if ready then target :: BasePart else nil
	highlight.Adornee = active
	highlight.Enabled = active ~= nil
	FX.target(active, if active then "READY" else "UNAVAILABLE")
	player:SetAttribute("V2PullActive", held and active ~= nil)
	if active and held and t >= nextPull then
		nextPull = t + 0.85
		remote:FireServer(world:GetAttribute("Round"), "pull", active)
	end
	local size = workspace.CurrentCamera.ViewportSize
	scale.Scale = math.min(1, (size.X - 12) / 460, size.Y / 475)
	title.Text = mode
		.. "   /   "
		.. (if won then "Assembly recovered" else "Recover the drive assembly")
	title.TextColor3 = if won then UI.amber else UI.jade
	local core = world:FindFirstChild("Drive assembly")
	hint.Text = if won
		then "Reset to replay or choose the other bay configuration."
		elseif
			core and not core:GetAttribute("ExtractionLocked")
		then "Cradle clear   /   Pull the mint drive assembly"
		elseif mode == "A" then "Pull the jaw regulator or launch a billet at the amber optic."
		else "Pull the brake pin or launch a billet at the tilt rocker."
	status.Text = if active
		then "PULL   /   " .. active.Name
		elseif target and target.Name == "Steel billet" and stored == 2 then "RAIL FULL"
		else ""
	slots.Text = "RUSTHAND   "
		.. stored
		.. " / 2     "
		.. (
			if UIS.TouchEnabled
				then "PULL    •    LAUNCH"
				elseif UIS.GamepadEnabled then "LT Pull    RT Launch    R3 View"
				else "E Pull    Click Launch    Q View"
		)
end)

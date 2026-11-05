--!strict
local Players = game:GetService("Players")
local CAS = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("GravityFoundryShared")
local remote = shared:WaitForChild("V2Action") :: RemoteEvent
local Gear = require(shared.Gear)
local gui = Instance.new("ScreenGui")
gui.Name = "BreakerQuayHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local cream, jade, ink, surface =
	Color3.fromRGB(215, 211, 199),
	Color3.fromRGB(131, 191, 178),
	Color3.fromRGB(17, 26, 30),
	Color3.fromRGB(29, 41, 46)
local function panel(name: string, parent: Instance, size: UDim2, pos: UDim2): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = size
	f.Position = pos
	f.BorderSizePixel = 0
	f.BackgroundColor3 = ink
	f.Parent = parent
	return f
end
local function label(
	name: string,
	parent: Instance,
	size: UDim2,
	pos: UDim2,
	value: string,
	fontSize: number?
): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.Size = size
	t.Position = pos
	t.BackgroundTransparency = 1
	t.TextColor3 = cream
	t.Font = Enum.Font.BuilderSans
	t.TextSize = fontSize or 18
	t.TextWrapped = true
	t.Text = value
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = parent
	return t
end
local function button(
	name: string,
	parent: Instance,
	size: UDim2,
	pos: UDim2,
	value: string,
	callback: () -> ()
): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = surface
	b.BorderSizePixel = 0
	b.TextColor3 = cream
	b.TextSize = 18
	b.Font = Enum.Font.BuilderSansBold
	b.TextWrapped = true
	b.Text = value
	b.Parent = parent
	b.Activated:Connect(callback)
	return b
end
local objective = label(
	"Objective",
	gui,
	UDim2.new(0.8, 0, 0, 48),
	UDim2.new(0.1, 0, 0, 8),
	"BREAKER QUAY • Hold E at a metal seam",
	18
)
objective.TextXAlignment = Enum.TextXAlignment.Center
local resources = label(
	"Resources",
	gui,
	UDim2.fromOffset(210, 64),
	UDim2.new(1, -226, 0, 72),
	"SALVAGE 0\nFERRITE 0",
	18
)
resources.TextXAlignment = Enum.TextXAlignment.Right
local health =
	label("Health", gui, UDim2.fromOffset(200, 48), UDim2.fromOffset(16, 72), "INTEGRITY 100", 16)
local slots = label(
	"Slots",
	gui,
	UDim2.fromOffset(330, 36),
	UDim2.new(0.5, -165, 1, -58),
	"RUSTHAND  ▱ ▱",
	18
)
slots.TextXAlignment = Enum.TextXAlignment.Center
local feedback = label(
	"Feedback",
	gui,
	UDim2.new(0.9, 0, 0, 40),
	UDim2.new(0.05, 0, 1, -104),
	"E / Pull   •   Click / Launch   •   B / Forge",
	16
)
feedback.TextXAlignment = Enum.TextXAlignment.Center
for _, readout in { objective, resources, health, slots, feedback } do
	readout.BackgroundColor3 = ink
	readout.BackgroundTransparency = 0.12
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = readout
end
local reticle =
	label("Reticle", gui, UDim2.fromOffset(24, 24), UDim2.new(0.5, -12, 0.5, -12), "+", 24)
reticle.TextXAlignment = Enum.TextXAlignment.Center
local context =
	label("Context", gui, UDim2.fromOffset(240, 36), UDim2.new(0.5, -120, 0.5, 22), "", 16)
context.TextXAlignment = Enum.TextXAlignment.Center
context.TextColor3 = jade
local forge = panel("Forge", gui, UDim2.fromScale(0.94, 0.68), UDim2.fromScale(0.03, 0.16))
forge.Visible = false
label("Title", forge, UDim2.new(0.6, 0, 0, 42), UDim2.fromOffset(16, 8), "FORGE / MAINTENANCE", 24)
local balance =
	label("Balance", forge, UDim2.new(0.72, 0, 0, 36), UDim2.new(0.02, 0, 1, -42), "", 16)
label("Divider", forge, UDim2.new(0.96, 0, 0, 1), UDim2.new(0.02, 0, 0, 54), "", 16).BackgroundColor3 =
	jade
local selected = 2
local state: any = nil
local open = false
local held = false
local pending = false
local messageUntil = 0
local preview: Model? = nil
local viewport = Instance.new("ViewportFrame")
viewport.Name = "EquipmentPreview"
viewport.Size = UDim2.fromScale(0.40, 0.64)
viewport.Position = UDim2.fromScale(0.26, 0.18)
viewport.BackgroundColor3 = surface
viewport.BorderSizePixel = 0
viewport.Ambient = Color3.fromRGB(170, 175, 175)
viewport.LightColor = Color3.new(1, 1, 1)
viewport.Parent = forge
local camera = Instance.new("Camera")
camera.CFrame = CFrame.lookAt(Vector3.new(3, 2, 4), Vector3.zero)
camera.Parent = viewport
viewport.CurrentCamera = camera
local title = label(
	"EquipmentName",
	forge,
	UDim2.new(0.29, 0, 0, 42),
	UDim2.fromScale(0.69, 0.2),
	"INDUCTION",
	22
)
local details = label(
	"EquipmentDetails",
	forge,
	UDim2.fromScale(0.29, 0.39),
	UDim2.fromScale(0.69, 0.32),
	"",
	16
)
local action: TextButton
local rustButton: TextButton
local inductionButton: TextButton
local function refresh()
	if not state then
		return
	end
	if preview then
		preview:Destroy()
	end
	preview = Gear.build(selected)
	preview.Parent = viewport
	title.Text = if selected == 1 then "RUSTHAND" else "INDUCTION"
	details.Text = if selected == 1
		then "Salvaged single coil\n\n2 metal slots\n18-stud reach\n36 damage\n\nOwned"
		else "Twin copper coil pack\n\n4 metal slots • 2 → 4\n24-stud reach • +6\n72 damage • ×2\n25% faster extraction\n\n50 Salvage + 6 Ferrite"
	rustButton.Text = "RUSTHAND\n" .. (if state.equipped == 1 then "Equipped" else "Owned")
	inductionButton.Text = "INDUCTION\n"
		.. (
			if state.equipped == 2 then "Equipped" elseif state.owned then "Owned" else "50 S + 6 F"
		)
	if pending then
		action.Text = "Fitting…"
	elseif state.equipped == selected then
		action.Text = "Equipped"
	elseif selected == 1 or state.owned then
		action.Text = "Equip " .. title.Text
	elseif state.salvage < 50 then
		action.Text = "Need " .. (50 - state.salvage) .. " Salvage"
	elseif state.ferrite < 6 then
		action.Text = "Need " .. (6 - state.ferrite) .. " Ferrite"
	else
		action.Text = "Forge Induction"
	end
	action.BackgroundColor3 = if action.Text == "Forge Induction"
			or action.Text:sub(1, 5) == "Equip"
		then Color3.fromRGB(53, 91, 82)
		else surface
	balance.Text = "Salvage "
		.. state.salvage
		.. "   Ferrite "
		.. state.ferrite
		.. "  |  Session progress"
end
rustButton = button(
	"Rusthand",
	forge,
	UDim2.new(0.21, 0, 0, 60),
	UDim2.fromScale(0.02, 0.20),
	"RUSTHAND",
	function()
		selected = 1
		refresh()
	end
)
inductionButton = button(
	"Induction",
	forge,
	UDim2.new(0.21, 0, 0, 60),
	UDim2.fromScale(0.02, 0.42),
	"INDUCTION",
	function()
		selected = 2
		refresh()
	end
)
action = button(
	"PrimaryAction",
	forge,
	UDim2.new(0.29, 0, 0, 56),
	UDim2.fromScale(0.69, 0.74),
	"Forge Induction",
	function()
		if not state or pending or state.equipped == selected then
			return
		end
		if selected == 2 and not state.owned and (state.salvage < 50 or state.ferrite < 6) then
			return
		end
		pending = true
		refresh()
		remote:FireServer(if selected == 2 and not state.owned then "buy" else "equip", selected)
		task.delay(2, function()
			if pending then
				pending = false
				refresh()
			end
		end)
	end
)
local function close()
	held = false
	remote:FireServer("close")
end
button("Close", forge, UDim2.fromOffset(70, 40), UDim2.new(1, -86, 0, 8), "Close", close)
label(
	"PreviewHint",
	forge,
	UDim2.new(0.4, 0, 0, 32),
	UDim2.fromScale(0.26, 0.84),
	"Same equipment used on your character",
	14
)
button(
	"ForgeButton",
	gui,
	UDim2.fromOffset(110, 44),
	UDim2.new(0, 16, 1, -64),
	"B  FORGE",
	function()
		remote:FireServer(if open then "close" else "forge")
	end
)
local function aim(): Vector3
	local c = workspace.CurrentCamera
	local v = c.ViewportSize
	local ray = c:ViewportPointToRay(v.X / 2, v.Y / 2)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 90, params)
	return if hit then hit.Position else ray.Origin + ray.Direction * 90
end
CAS:BindAction("V2Pull", function(_, s)
	if open then
		return Enum.ContextActionResult.Sink
	end
	held = s == Enum.UserInputState.Begin or s == Enum.UserInputState.Change
	if held then
		remote:FireServer("pull", aim())
	end
	return Enum.ContextActionResult.Sink
end, true, Enum.KeyCode.E, Enum.KeyCode.ButtonL2)
CAS:BindAction("V2Launch", function(_, s)
	if not open and s == Enum.UserInputState.Begin then
		remote:FireServer("launch", aim())
	end
	return Enum.ContextActionResult.Sink
end, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
CAS:BindAction("V2Forge", function(_, s)
	if s == Enum.UserInputState.Begin then
		held = false
		remote:FireServer(if open then "close" else "forge")
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.B, Enum.KeyCode.ButtonY)
CAS:SetTitle("V2Pull", "PULL")
CAS:SetTitle("V2Launch", "LAUNCH")
CAS:SetPosition("V2Pull", UDim2.new(1, -170, 1, -160))
CAS:SetPosition("V2Launch", UDim2.new(1, -80, 1, -230))
remote.OnClientEvent:Connect(function(s)
	state = s
	pending = false
	open = s.forge
	forge.Visible = open
	if open then
		held = false
		UIS.MouseBehavior = Enum.MouseBehavior.Default
	end
	resources.Text = string.format("SALVAGE %d\nFERRITE %d", s.salvage, s.ferrite)
	local markers = {}
	for i = 1, s.capacity do
		markers[i] = if i <= s.stored then "■" else "□"
	end
	slots.Text = (if s.equipped == 2 then "INDUCTION" else "RUSTHAND")
		.. "  "
		.. table.concat(markers, " ")
		.. "  "
		.. s.stored
		.. "/"
		.. s.capacity
	if s.kills > 0 then
		objective.Text = "QUAY SECURED • Refit at the Forge or challenge the returning sentry"
	elseif s.owned then
		objective.Text =
			"INDUCTION READY • Test your stronger launch against the sentry beyond the crane"
	elseif s.hits == 0 then
		objective.Text = if s.stored == 0
			then "01 / Damaged winch left of spawn • Aim at the copper coupling and hold E"
			else "02 / Aim at the amber target and click to launch"
	elseif s.salvage < 50 then
		objective.Text = "03 / Earn Salvage • "
			.. s.salvage
			.. " / 50 • Extract and practise launching"
	elseif s.ferrite < 6 then
		objective.Text = "04 / Mine the red Ferrite seams • " .. s.ferrite .. " / 6"
	else
		objective.Text = "05 / Visit the Forge beside spawn • B to fabricate Induction"
	end
	if s.message then
		feedback.Text = s.message
		messageUntil = os.clock() + 4
	end
	local world = workspace:FindFirstChild("GravityFoundryV2Runtime")
	if world then
		for _, p in world:GetChildren() do
			if p:IsA("BasePart") and p:GetAttribute("NodeKey") then
				local key = p:GetAttribute("NodeKey")
				p.LocalTransparencyModifier = if s.depleted[key] then 0.65 else 0
			end
		end
	end
	if open then
		refresh()
	end
end)
local clock = 0
RunService.RenderStepped:Connect(function(dt)
	clock += dt
	if held and not open and clock > (if state and state.equipped == 2 then 0.65 else 0.85) then
		clock = 0
		remote:FireServer("pull", aim())
	end
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then
		health.Text = "INTEGRITY " .. math.ceil(h.Health)
	end
	if not open and state then
		local cam = workspace.CurrentCamera
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { c }
		local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 90, params)
		context.Text = ""
		if hit then
			local p = hit.Instance
			local key = p:GetAttribute("NodeKey")
			if key then
				context.Text = if state.depleted[key]
					then "Reforming • " .. math.ceil(state.depleted[key]) .. "s"
					else "Hold E • " .. tostring(p:GetAttribute("Resource"))
			elseif
				p:IsDescendantOf(
					workspace.GravityFoundryV2Runtime:FindFirstChild("Inspection Sentry")
				)
			then
				context.Text = "SENTRY " .. state.enemyHP .. " / 72"
			end
		end
	end
	if os.clock() > messageUntil then
		feedback.Text = "E / Pull   •   Click / Launch   •   B / Forge"
	end
end)
GuiService.MenuOpened:Connect(function()
	held = false
end)
remote:FireServer("state")

--!strict
local Players = game:GetService("Players")
local CAS = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
local UI = require(script.Parent.Instrument)
local Objectives = require(script.Parent.Objectives)
local MagneticFX = require(script.Parent.MagneticFX)
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("GravityFoundryShared")
local remote = shared:WaitForChild("V2Action") :: RemoteEvent
local Gear = require(shared.Gear)
local Profiles = require(shared.MagneticProfiles)
local Targeting = require(shared.Targeting)
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "BreakerQuayHUD", false, 5
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")
local state: any = nil
local selected, open, held, pending = 2, false, false, false
local launched, aimed = false, false
local launchedAt = -10
local messageUntil, clock, markerClock = 0, 0, 0
local objectiveId = 0
local introUntil = os.clock() + 6
local objectivePanel =
	UI.frame("ObjectiveTracker", gui, UDim2.fromOffset(310, 102), UDim2.fromOffset(24, 16))
UI.rule(objectivePanel, UDim2.new(), UDim2.new(0, 3, 1, 0), UI.copper)
local step = UI.text(
	"Step",
	objectivePanel,
	UDim2.new(1, -32, 0, 20),
	UDim2.fromOffset(16, 10),
	"NEW CONTRACT / RESTORE THE LOADING LINE",
	13,
	true
)
step.TextColor3 = UI.jade
local heading = UI.text(
	"Heading",
	objectivePanel,
	UDim2.new(1, -32, 0, 30),
	UDim2.fromOffset(16, 32),
	"FIND RECOVERABLE METAL",
	24,
	true
)
local instruction = UI.text(
	"Instruction",
	objectivePanel,
	UDim2.new(1, -32, 0, 42),
	UDim2.fromOffset(16, 59),
	"Aim at the exposed coupling on the winch left of spawn.",
	16
)
instruction.TextColor3 = UI.muted
local skipTraining = UI.button(
	"SkipTutorial",
	gui,
	UDim2.fromOffset(160, 44),
	UDim2.fromOffset(24, 128),
	"T / Skip Tutorial",
	function()
		held = false
		remote:FireServer("tutorialSkip")
	end
)
CAS:BindAction("V2SkipTutorial", function(_, input)
	if
		input == Enum.UserInputState.Begin
		and state
		and (state.tutorialStage or 0) >= 1
		and state.tutorialStage <= 3
	then
		held = false
		remote:FireServer("tutorialSkip")
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.T, Enum.KeyCode.ButtonB)
local trainingTitle = UI.text(
	"TrainingTitle",
	gui,
	UDim2.fromOffset(300, 25),
	UDim2.new(0.5, -150, 0, 18),
	"MAGNETIC SYSTEM ONLINE",
	18,
	true
)
trainingTitle.TextXAlignment = Enum.TextXAlignment.Center
local ledger = UI.frame("ResourceLedger", gui, UDim2.fromOffset(220, 74), UDim2.new(1, -244, 0, 16))
UI.rule(ledger, UDim2.fromOffset(110, 12), UDim2.fromOffset(1, 50))
UI.text(
	"SalvageLabel",
	ledger,
	UDim2.fromOffset(96, 18),
	UDim2.fromOffset(12, 10),
	"SALVAGE",
	13,
	true
).TextColor3 =
	UI.muted
UI.text(
	"FerriteLabel",
	ledger,
	UDim2.fromOffset(90, 18),
	UDim2.fromOffset(124, 10),
	"FERRITE",
	13,
	true
).TextColor3 =
	UI.muted
local salvage =
	UI.text("Salvage", ledger, UDim2.fromOffset(96, 32), UDim2.fromOffset(12, 30), "0", 28, true)
local ferrite =
	UI.text("Ferrite", ledger, UDim2.fromOffset(90, 32), UDim2.fromOffset(124, 30), "0", 28, true)
local health = UI.text(
	"Integrity",
	gui,
	UDim2.fromOffset(150, 24),
	UDim2.new(0, 24, 1, -92),
	"INTEGRITY 100",
	14,
	true
)
local healthTrack =
	UI.frame("IntegrityTrack", gui, UDim2.fromOffset(140, 3), UDim2.new(0, 24, 1, -65))
local healthFill = UI.rule(healthTrack, UDim2.new(), UDim2.fromScale(1, 1), UI.jade)
local rail = UI.frame("FieldRail", gui, UDim2.fromOffset(320, 76), UDim2.new(0.5, -160, 1, -100))
local equipment = UI.text(
	"Equipment",
	rail,
	UDim2.fromOffset(180, 24),
	UDim2.fromOffset(16, 8),
	"RUSTHAND",
	16,
	true
)
local capacity = UI.text(
	"Capacity",
	rail,
	UDim2.fromOffset(100, 24),
	UDim2.fromOffset(208, 8),
	"0 / 2",
	16,
	true
)
capacity.TextXAlignment = Enum.TextXAlignment.Right
local slotFrames: { Frame } = {}
for i = 1, 4 do
	local f = UI.frame(
		"Slot" .. i,
		rail,
		UDim2.fromOffset(64, 12),
		UDim2.fromOffset(16 + (i - 1) * 74, 39)
	)
	slotFrames[i] = f
end
local railHint = UI.text(
	"RailHint",
	rail,
	UDim2.fromOffset(288, 18),
	UDim2.fromOffset(16, 55),
	"EMPTY  /  HOLD E TO LOAD",
	12
)
railHint.TextColor3 = UI.muted
local receipt =
	UI.text("Receipt", gui, UDim2.fromOffset(420, 38), UDim2.new(0.5, -210, 1, -146), "", 18, true)
receipt.TextXAlignment = Enum.TextXAlignment.Center
-- Camera rays use the full viewport. Keep the aiming layer outside the
-- top-bar inset and responsive HUD scale so its crosshair stays on that ray.
local targetingGui = Instance.new("ScreenGui")
targetingGui.Name, targetingGui.ResetOnSpawn, targetingGui.DisplayOrder =
	"GravityFoundryAim", false, 5
targetingGui.IgnoreGuiInset = true
targetingGui.Parent = gui.Parent
local reticle = UI.text(
	"Reticle",
	targetingGui,
	UDim2.fromOffset(30, 30),
	UDim2.new(0.5, -15, 0.5, -15),
	"+",
	24
)
reticle.TextXAlignment = Enum.TextXAlignment.Center
local context = UI.text(
	"Context",
	targetingGui,
	UDim2.fromOffset(470, 54),
	UDim2.new(0.5, -235, 0, 78),
	"",
	24,
	true
)
context.TextXAlignment, context.TextColor3 = Enum.TextXAlignment.Center, UI.jade
context.BackgroundColor3, context.BackgroundTransparency = UI.ink, 0.12
local droneReceipt = UI.text(
	"DroneDelivery",
	gui,
	UDim2.fromOffset(260, 48),
	UDim2.new(1, -284, 0, 98),
	"",
	19,
	true
)
droneReceipt.TextColor3 = UI.jade
local droneReceiptUntil = 0
local pullTrack =
	UI.frame("PullTrack", targetingGui, UDim2.fromOffset(100, 3), UDim2.new(0.5, -50, 0.5, 22))
pullTrack.Visible = false
local pullFill = UI.rule(pullTrack, UDim2.new(), UDim2.fromScale(0, 1), UI.jade)
local function sendForge()
	held = false
	remote:FireServer(if open then "close" else "forge")
end
local forgeButton = UI.button(
	"ForgeButton",
	gui,
	UDim2.fromOffset(158, 48),
	UDim2.new(1, -182, 1, -76),
	"B  /  FORGE",
	sendForge
)
local droneButton = UI.button(
	"DroneButton",
	gui,
	UDim2.fromOffset(210, 40),
	UDim2.new(1, -234, 1, -122),
	"V / SCAVENGER",
	function()
		remote:FireServer("drone")
	end
)
droneButton.Visible = false
CAS:BindAction("V2Scavenger", function(_, input)
	if input == Enum.UserInputState.Begin then
		remote:FireServer("drone")
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.V, Enum.KeyCode.DPadUp)
local shade = UI.frame("MenuShade", gui, UDim2.fromScale(1, 1), UDim2.new())
shade.BackgroundTransparency, shade.Visible = 0.35, false
local forge = UI.frame("Forge", shade, UDim2.fromOffset(840, 496), UDim2.fromScale(0.5, 0.5))
forge.AnchorPoint = Vector2.new(0.5, 0.5)
local forgeScale = Instance.new("UIScale")
forgeScale.Parent = forge
local hudScale = Instance.new("UIScale")
hudScale.Parent = objectivePanel
UI.rule(forge, UDim2.new(), UDim2.new(1, 0, 0, 4), UI.copper)
UI.text(
	"Eyebrow",
	forge,
	UDim2.fromOffset(600, 18),
	UDim2.fromOffset(24, 18),
	"BREAKER QUAY   /   MAINTENANCE TERMINAL  01",
	13,
	true
).TextColor3 =
	UI.jade
UI.text(
	"Title",
	forge,
	UDim2.fromOffset(500, 40),
	UDim2.fromOffset(24, 38),
	"FORGE / EQUIPMENT",
	28,
	true
)
UI.button("Close", forge, UDim2.fromOffset(80, 48), UDim2.new(1, -104, 0, 22), "CLOSE", function()
	remote:FireServer("close")
end)
UI.rule(forge, UDim2.fromOffset(24, 92), UDim2.fromOffset(792, 1))
UI.text(
	"FrameLabel",
	forge,
	UDim2.fromOffset(170, 24),
	UDim2.fromOffset(24, 108),
	"FRAME CATALOGUE",
	13,
	true
).TextColor3 =
	UI.muted
local rustButton: TextButton
local inductionButton: TextButton
local action: TextButton
local preview: Model? = nil
local previewSelection = 0
local viewport = Instance.new("ViewportFrame")
viewport.Name, viewport.Size, viewport.Position =
	"EquipmentPreview", UDim2.fromOffset(290, 278), UDim2.fromOffset(212, 136)
viewport.BackgroundColor3, viewport.BorderSizePixel = UI.surface, 0
viewport.Ambient, viewport.LightColor = Color3.fromRGB(190, 190, 180), Color3.fromRGB(255, 244, 224)
viewport.LightDirection = Vector3.new(-1, -1, -1)
viewport.Parent = forge
local camera = Instance.new("Camera")
camera.CFrame = CFrame.lookAt(Vector3.new(3, 2, 4), Vector3.zero)
camera.FieldOfView = 40
camera.Parent = viewport
viewport.CurrentCamera = camera
local previewWorld = Instance.new("WorldModel")
previewWorld.Parent = viewport
local title = UI.text(
	"EquipmentName",
	forge,
	UDim2.fromOffset(288, 40),
	UDim2.fromOffset(526, 130),
	"INDUCTION",
	26,
	true
)
local subtitle = UI.text(
	"EquipmentDescription",
	forge,
	UDim2.fromOffset(286, 38),
	UDim2.fromOffset(526, 170),
	"Twin copper coils. Heavy clamps unlocked.",
	16
)
subtitle.TextColor3 = UI.muted
local comparison =
	UI.text("Comparison", forge, UDim2.fromOffset(286, 116), UDim2.fromOffset(526, 218), "", 18)
local recipe = UI.text(
	"Recipe",
	forge,
	UDim2.fromOffset(286, 44),
	UDim2.fromOffset(526, 338),
	"180 Salvage  +  Contract kit",
	18,
	true
)
local requirements =
	UI.text("Requirements", forge, UDim2.fromOffset(286, 24), UDim2.fromOffset(526, 366), "", 14)
requirements.TextColor3 = UI.amber
local balance =
	UI.text("Balance", forge, UDim2.fromOffset(750, 24), UDim2.fromOffset(24, 458), "", 14)
balance.TextColor3 = UI.muted
UI.rule(forge, UDim2.fromOffset(24, 448), UDim2.fromOffset(792, 1))
UI.text(
	"PreviewNote",
	forge,
	UDim2.fromOffset(290, 24),
	UDim2.fromOffset(212, 416),
	"FIELD ASSEMBLY / LIVE EQUIPMENT",
	12,
	true
).TextColor3 =
	UI.muted
local function refresh()
	if not state then
		return
	end
	if selected ~= previewSelection then
		if preview then
			preview:Destroy()
		end
		preview = Gear.build(selected)
		preview.Parent = previewWorld
		previewSelection = selected
	end
	title.Text = if selected == 1 then "RUSTHAND" else "INDUCTION"
	subtitle.Text = if selected == 1
		then "Salvaged single coil. Your first magnetic tool."
		else "Twin copper coils. Heavy clamps unlocked."
	comparison.Text = if selected == 1
		then "FIELD SLOTS     2\nPULL REACH      18 studs\nLAUNCH HIT       36 damage\nEXTRACTION      Standard"
		else "FIELD SLOTS     2  →  4\nPULL REACH      18  →  24 studs\nLAUNCH HIT       36  →  72 damage\nEXTRACTION      25% faster"
	rustButton.Text = "01  RUSTHAND\n" .. (if state.equipped == 1 then "EQUIPPED" else "OWNED")
	inductionButton.Text = "02  INDUCTION\n"
		.. (
			if state.equipped == 2
				then "EQUIPPED"
				elseif state.owned then "OWNED"
				elseif
					state.salvage >= state.inductionCost and state.inductionKit
				then "READY TO FORGE"
				else "LOCKED / RECIPE"
		)
	rustButton.BackgroundColor3 = if selected == 1 then Color3.fromRGB(52, 76, 72) else UI.surface
	inductionButton.BackgroundColor3 = if selected == 2
		then Color3.fromRGB(52, 76, 72)
		else UI.surface
	recipe.Text = if selected == 1 or state.owned
		then "OWNED  /  FREE TO EQUIP"
		else "180 Salvage  +  Contract kit"
	requirements.Text = if selected == 1 or state.owned
		then "Change frames freely at this bench."
		else if state.inductionKit
			then "CONTRACT KIT SECURED / Forge to unlock heavy extraction + R Volley"
			else "Clear all 3 loading-lane security waves for the Induction kit"
	if pending then
		action.Text = "FITTING…"
	elseif state.equipped == selected then
		action.Text = "EQUIPPED"
	elseif selected == 1 or state.owned then
		action.Text = "EQUIP " .. title.Text
	elseif state.salvage < state.inductionCost then
		action.Text = "NEED " .. (state.inductionCost - state.salvage) .. " SALVAGE"
	elseif not state.inductionKit then
		action.Text = "CLEAR LOADING CONTRACT FOR KIT"
	else
		action.Text = "FORGE INDUCTION"
	end
	local ready = not pending
		and state.equipped ~= selected
		and (
			selected == 1
			or state.owned
			or (state.salvage >= state.inductionCost and state.inductionKit)
		)
	action.BackgroundColor3 = if ready then UI.jade else UI.surface
	action.TextColor3 = if ready then UI.ink else UI.muted
	balance.Text = string.format(
		"AVAILABLE  /  %d Salvage   ·   %d Ferrite                         SESSION PROGRESS",
		state.salvage,
		state.ferrite
	)
end
rustButton = UI.button(
	"Rusthand",
	forge,
	UDim2.fromOffset(164, 76),
	UDim2.fromOffset(24, 144),
	"",
	function()
		selected = 1
		refresh()
	end
)
inductionButton = UI.button(
	"Induction",
	forge,
	UDim2.fromOffset(164, 76),
	UDim2.fromOffset(24, 232),
	"",
	function()
		selected = 2
		refresh()
	end
)
action = UI.button(
	"PrimaryAction",
	forge,
	UDim2.fromOffset(286, 48),
	UDim2.fromOffset(526, 394),
	"FORGE INDUCTION",
	function()
		if not state or pending or state.equipped == selected then
			return
		end
		if
			selected == 2
			and not state.owned
			and (state.salvage < state.inductionCost or not state.inductionKit)
		then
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
local marker = Instance.new("BillboardGui")
marker.Name, marker.Size, marker.StudsOffset, marker.AlwaysOnTop =
	"ObjectiveMarker", UDim2.fromOffset(180, 54), Vector3.new(0, 4, 0), true
marker.Parent = player:WaitForChild("PlayerGui")
local markerText = UI.text("Destination", marker, UDim2.fromScale(1, 1), UDim2.new(), "", 15, true)
markerText.TextXAlignment = Enum.TextXAlignment.Center
markerText.BackgroundColor3, markerText.BackgroundTransparency = UI.ink, 0.1
local objectiveGlow = Instance.new("Highlight")
objectiveGlow.Name, objectiveGlow.FillColor, objectiveGlow.OutlineColor =
	"ActiveObjective", UI.jade, UI.jade
objectiveGlow.FillTransparency, objectiveGlow.DepthMode = 0.85, Enum.HighlightDepthMode.Occluded
objectiveGlow.Parent = workspace
local objectiveLight = Instance.new("PointLight")
objectiveLight.Color, objectiveLight.Range, objectiveLight.Brightness = UI.jade, 12, 1.5
local highlight = Instance.new("Highlight")
highlight.Name, highlight.FillTransparency, highlight.OutlineColor = "AimFeedback", 1, UI.jade
highlight.DepthMode = Enum.HighlightDepthMode.Occluded
highlight.FillColor, highlight.Enabled = UI.jade, false
highlight.Parent = workspace
gui.Destroying:Connect(function()
	targetingGui:Destroy()
	marker:Destroy()
	objectiveGlow:Destroy()
	objectiveLight:Destroy()
	highlight:Destroy()
end)
local function aim(): Vector3
	local c = workspace.CurrentCamera
	local v = c.ViewportSize
	local ray = c:ViewportPointToRay(v.X / 2, v.Y / 2)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character }
	local runtime = workspace:FindFirstChild("GravityFoundryV2Runtime")
	local ignore: { Instance } = { player.Character :: Model }
	for _, source in (if runtime then runtime:GetChildren() else {}) do
		if
			source:IsA("BasePart")
			and source:GetAttribute("NodeKey")
			and (
				source:GetAttribute("Depleted")
				or (state and state.depleted[source:GetAttribute("NodeKey")])
			)
		then
			table.insert(ignore, source)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 90, params)
	return if hit then hit.Position else ray.Origin + ray.Direction * 90
end
local function volley()
	if not open and state and Profiles.get(state.equipped).volley then
		held = false
		remote:FireServer("volley", aim())
	end
end
local volleyButton = UI.button(
	"MagneticVolley",
	gui,
	UDim2.fromOffset(244, 58),
	UDim2.new(1, -268, 0.5, 16),
	"R / MAGNETIC VOLLEY",
	volley
)
volleyButton.Visible = false
volleyButton.Text = ""
local volleyKey = UI.text(
	"Keycap",
	volleyButton,
	UDim2.fromOffset(32, 30),
	UDim2.fromOffset(10, 12),
	"R",
	20,
	true
)
volleyKey.TextXAlignment = Enum.TextXAlignment.Center
volleyKey.BackgroundTransparency, volleyKey.BackgroundColor3 = 0, UI.surface
local volleyTitle = UI.text(
	"Ability",
	volleyButton,
	UDim2.fromOffset(184, 22),
	UDim2.fromOffset(51, 7),
	"MAGNETIC VOLLEY",
	15,
	true
)
local volleyStatus = UI.text(
	"Status",
	volleyButton,
	UDim2.fromOffset(184, 20),
	UDim2.fromOffset(51, 30),
	"LOAD METAL",
	12
)
local volleyIntroUntil, volleySeen = 0, false
local volleyFill = UI.rule(volleyButton, UDim2.new(0, 0, 1, -3), UDim2.fromScale(1, 0), UI.jade)
volleyFill.Size = UDim2.new(1, 0, 0, 3)
CAS:BindAction("V2Volley", function(_, input)
	if input == Enum.UserInputState.Begin then
		volley()
	end
	return if state and Profiles.get(state.equipped).volley
		then Enum.ContextActionResult.Sink
		else Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.R, Enum.KeyCode.ButtonX)
RunService.RenderStepped:Connect(function()
	local ability = state and Profiles.get(state.equipped).volley
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	volleyButton.Visible = ability ~= nil and not open and h ~= nil and h.Health > 0
	if not ability then
		return
	end
	local remaining = math.max(0, (state.volleyReadyAt or 0) - workspace:GetServerTimeNow())
	local key = if UIS:GetLastInputType() == Enum.UserInputType.Gamepad1
		then "X"
		else if UIS.TouchEnabled then "TAP" else "R"
	if not volleySeen then
		volleySeen, volleyIntroUntil = true, os.clock() + 6
	end
	volleyKey.Text = key
	volleyTitle.Text = if os.clock() < volleyIntroUntil
		then "LAUNCH ALL METAL"
		else "MAGNETIC VOLLEY"
	volleyStatus.Text = if state.volleyCharging
		then "RELEASING"
		elseif remaining > 0 then string.format("COOLDOWN / %.1fs", remaining)
		elseif state.stored == 0 then "UNAVAILABLE / LOAD METAL"
		elseif state.wreckLoaded then "READY / ONE ROBOT WRECK"
		else "READY / " .. (state.pieces or state.stored) .. " PIECES"
	local color = if remaining > 0 or state.stored == 0 then UI.muted else UI.jade
	volleyKey.TextColor3, volleyTitle.TextColor3, volleyStatus.TextColor3 = color, color, color
	volleyButton.AutoButtonColor = remaining == 0 and state.stored > 0
	volleyFill.Size = UDim2.new(1 - remaining / ability.cooldown, 0, 0, 3)
end)
local sourceCache: { BasePart } = {}
local sourceHints: { [BasePart]: Highlight } = {}
local stockLabels: { [BasePart]: TextLabel } = {}
local sourceClock = -1
local focusedSource: BasePart? = nil
local function sourceStatus(p: BasePart, root: BasePart): string
	return Targeting.status(
		p,
		root.Position,
		state.reach,
		state.equipped,
		state.stored,
		state.capacity,
		state.depleted[p:GetAttribute("NodeKey")] ~= nil,
		Targeting.visible(p, root.Position + Vector3.new(0, 1.5, 0), player.Character, sourceCache)
	)
end
local function sourceTarget(): BasePart?
	local runtime = workspace:FindFirstChild("GravityFoundryV2Runtime")
	local root = player.Character
		and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not runtime or not root or not state then
		return nil
	end
	if os.clock() - sourceClock > 0.25 then
		sourceClock = os.clock()
		sourceCache = {}
		for p, h in sourceHints do
			if not p.Parent then
				h:Destroy()
				sourceHints[p] = nil
				stockLabels[p] = nil
			end
		end
		for _, p in runtime:GetChildren() do
			if p:IsA("BasePart") and p:GetAttribute("NodeKey") then
				table.insert(sourceCache, p)
				local h = sourceHints[p]
				if not h then
					h = Instance.new("Highlight")
					h.Name, h.Adornee, h.DepthMode =
						"RecoverableMetal", p, Enum.HighlightDepthMode.Occluded
					h.FillTransparency, h.OutlineTransparency = 1, 0.15
					h.FillColor, h.OutlineColor = UI.jade, UI.jade
					h.Parent = workspace
					sourceHints[p] = h
				end
				h.Enabled = (p.Position - root.Position).Magnitude <= state.reach + 8
					and not p:GetAttribute("Depleted")
					and not state.depleted[p:GetAttribute("NodeKey")]
				local status = sourceStatus(p, root)
				h.Enabled = h.Enabled and status ~= "OBSTRUCTED"
				h.OutlineColor = if status == "READY" then UI.jade else UI.amber
				h.OutlineTransparency = if status == "READY" then 0.1 else 0.65

				if
					not p:GetAttribute("CombatSupply")
					and (p:GetAttribute("MetalClass") == "Heavy" or p:GetAttribute("CurrencyOnly"))
				then
					local label = stockLabels[p]
					if not label then
						local board = Instance.new("BillboardGui")
						board.Name, board.Size, board.StudsOffset, board.MaxDistance =
							"StockStatus", UDim2.fromOffset(230, 50), Vector3.new(0, 1.7, 0), 32
						board.Parent = p
						label = UI.text(
							"Status",
							board,
							UDim2.fromScale(1, 1),
							UDim2.new(),
							"",
							15,
							true
						)
						label.TextXAlignment, label.TextStrokeTransparency =
							Enum.TextXAlignment.Center, 0.3
						stockLabels[p] = label
					end
					local cooling = state.depleted[p:GetAttribute("NodeKey")]
					local stockBoard = label.Parent :: BillboardGui
					stockBoard.Enabled = not p:GetAttribute("Depleted")
						and (p.Position - root.Position).Magnitude < 10
					label.Text = if p:GetAttribute("CurrencyOnly")
						then "FERRITE / CURRENCY ONLY\nNO AMMUNITION"
						else (if p:GetAttribute("CombatSupply")
							then "SCRAP RECYCLER\n"
							elseif p:GetAttribute("OneShotSource") then "HEAVY MACHINERY\n"
							else "SPARE FLYWHEEL STOCK\n") .. (if cooling
							then "REFILLING • " .. math.ceil(cooling) .. "s"
							else (if p:GetAttribute("CombatSupply")
								then "READY • AMMUNITION ONLY"
								elseif state.equipped == 2 then "READY • HEAVY METAL"
								else "REQUIRES INDUCTION"))
					label.TextColor3 = if cooling then UI.amber else UI.jade
				end
			end
		end
	end
	local selectionCamera = workspace.CurrentCamera
	local function pick(reach: number, available: boolean): BasePart?
		return Targeting.pick(
			sourceCache,
			selectionCamera.CFrame.Position,
			selectionCamera.CFrame.Position + selectionCamera.CFrame.LookVector * 90,
			reach,
			function(p)
				return not p:GetAttribute("Depleted")
					and (not available or sourceStatus(p, root) == "READY")
			end,
			function(p)
				return not available
					or Targeting.visible(
						p,
						root.Position + Vector3.new(0, 1.5, 0),
						player.Character,
						sourceCache
					)
			end,
			focusedSource,
			root.Position
		)
	end
	local target = pick(state.reach, true) or pick(state.reach + 8, false)
	local params = RaycastParams.new()
	local ignore: { Instance } = { player.Character :: Model }
	for _, p in sourceCache do
		if p:GetAttribute("Depleted") or state.depleted[p:GetAttribute("NodeKey")] then
			table.insert(ignore, p)
		end
	end
	params.FilterDescendantsInstances = ignore
	local direct = workspace:Raycast(
		selectionCamera.CFrame.Position,
		selectionCamera.CFrame.LookVector * 90,
		params
	)
	if
		direct
		and direct.Instance:GetAttribute("NodeKey")
		and (direct.Instance.Position - root.Position).Magnitude <= state.reach + 8
	then
		target = direct.Instance
	end
	if direct then
		local model = direct.Instance:FindFirstAncestorOfClass("Model")
		if
			model
			and model:GetAttribute("ContractEnemy")
			and not direct.Instance:GetAttribute("NodeKey")
		then
			target = nil
		end
	end
	focusedSource = target
	return target
end
local function pullAim(): any
	local target = sourceTarget()
	return if target then { node = target:GetAttribute("NodeKey") } else aim()
end
CAS:BindAction("V2Pull", function(_, s)
	if open then
		return Enum.ContextActionResult.Sink
	end
	held = s == Enum.UserInputState.Begin or s == Enum.UserInputState.Change
	if held then
		clock = 0
		remote:FireServer("pull", pullAim())
	end
	return Enum.ContextActionResult.Sink
end, true, Enum.KeyCode.E, Enum.KeyCode.ButtonL2)
CAS:BindAction("V2Launch", function(_, s)
	if not open and s == Enum.UserInputState.Begin then
		launched = state ~= nil and state.stored > 0 or launched
		launchedAt = os.clock()
		remote:FireServer("launch", aim())
	end
	return Enum.ContextActionResult.Sink
end, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
CAS:BindAction("V2Forge", function(_, s)
	if s == Enum.UserInputState.Begin then
		sendForge()
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.B, Enum.KeyCode.ButtonY)
CAS:SetTitle("V2Pull", "PULL")
CAS:SetTitle("V2Launch", "LAUNCH")
CAS:SetPosition("V2Pull", UDim2.new(1, -170, 1, -160))
CAS:SetPosition("V2Launch", UDim2.new(1, -80, 1, -230))
remote.OnClientEvent:Connect(function(s)
	local previous = state
	state = s
	if not previous then
		UI.flash(heading, UI.jade)
		UI.flash(instruction, UI.jade)
	end
	pending = false
	open = s.forge
	player:SetAttribute("V2ForgeOpen", open)
	if s.reward and s.reward.source == "Scavenger" then
		droneReceipt.Text = "+" .. s.reward.amount .. " SALVAGE\nSCAVENGER DELIVERY • CURRENCY"
		droneReceiptUntil = os.clock() + 5
		UI.flash(droneReceipt, UI.amber)
	end
	shade.Visible = open
	objectivePanel.Visible = not open
	rail.Visible = not open
	ledger.Visible = not open
	context.Visible = not open
	reticle.Visible = not open
	forgeButton.Visible = not open
	droneButton.Visible = not open and s.droneUnlocked == true
	droneButton.Text = if s.droneActive then "V / RECALL SCAVENGER" else "V / DEPLOY SCAVENGER"
	if open then
		held = false
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		refresh()
	end
	if previous then
		if s.salvage ~= previous.salvage then
			UI.flash(salvage, UI.jade)
		end
		if s.ferrite ~= previous.ferrite then
			UI.flash(ferrite, UI.copper)
		end
		if s.equipped ~= previous.equipped then
			UI.flash(equipment, UI.jade)
		end
	end
	if s.message then
		receipt.Text = s.message
		messageUntil = os.clock() + 3.5
		UI.flash(
			receipt,
			if s.message:find("hit") or s.message:find("defeated") then UI.amber else UI.jade
		)
	end
	local runtime = workspace:FindFirstChild("GravityFoundryV2Runtime")
	for _, p in (if runtime then runtime:GetChildren() else {}) do
		if p:IsA("BasePart") then
			local key = p:GetAttribute("NodeKey")
			if key then
				p.LocalTransparencyModifier = if s.depleted[key]
						and not p:GetAttribute("CurrencyOnly")
					then 1
					else 0
			end
		end
	end
end)
local function updateState(s: any)
	salvage.Text = tostring(s.salvage)
	ferrite.Text = tostring(s.ferrite)
	equipment.Text = if s.equipped == 2 then "INDUCTION / MK.02" else "RUSTHAND / MK.01"
	capacity.Text = string.format("%d / %d", s.stored, s.capacity)
	for i, f in slotFrames do
		f.Visible = i <= s.capacity
		f.Size = UDim2.fromOffset(if s.capacity == 2 then 138 else 64, 12)
		f.Position = UDim2.fromOffset(16 + (i - 1) * (if s.capacity == 2 then 150 else 74), 39)
		UI.tween(
			f,
			{ BackgroundColor3 = if i <= s.stored then UI.jade else Color3.fromRGB(61, 76, 80) }
		)
	end
	railHint.Text = if s.stored == 0
		then "EMPTY / HOLD E TO LOAD"
		elseif s.wreckLoaded then "ROBOT WRECK / WHOLE RAIL / CLICK TO LAUNCH"
		elseif s.stored == s.capacity then "RAIL FULL / NEXT: " .. (s.nextMetal or "LIGHT")
		else (s.nextMetal or "LIGHT") .. " READY / CLICK TO LAUNCH"
end
remote.OnClientEvent:Connect(updateState)
local compactLayout: boolean? = nil
local cameraFaded: { [BasePart]: boolean } = {}
local cameraDecor: { BasePart } = {}
local cameraClock = 0
-- Cosmetic trim is non-queryable. Include camera-inside-trim cases that
-- Roblox's normal camera obstruction ray cannot see.
local function cameraBlocked(p: BasePart, from: Vector3, to: Vector3): boolean
	local a, b = p.CFrame:PointToObjectSpace(from), p.CFrame:PointToObjectSpace(to)
	local direction, half = b - a, p.Size / 2 + Vector3.one * 0.75
	local first, last = 0, 1
	for _, axis in { "X", "Y", "Z" } do
		if math.abs(direction[axis]) < 0.0001 then
			if math.abs(a[axis]) > half[axis] then
				return false
			end
		else
			local enter, leave =
				(-half[axis] - a[axis]) / direction[axis], (half[axis] - a[axis]) / direction[axis]
			first, last =
				math.max(first, math.min(enter, leave)), math.min(last, math.max(enter, leave))
			if first > last then
				return false
			end
		end
	end
	return true
end
player.CharacterAdded:Connect(function()
	held, launched, aimed = false, false, false
	player:SetAttribute("V2PullActive", false)
end)
local function layout(size: Vector2)
	local compact = size.Y < 560
	if compact ~= compactLayout then
		compactLayout = compact
		forge.Size = UDim2.fromOffset(840, if compact then 346 else 496)
		forge.Eyebrow.Visible = not compact
		forge.Title.Position = UDim2.fromOffset(24, if compact then 10 else 38)
		forge.Close.Position = UDim2.new(1, -104, 0, if compact then 8 else 22)
		forge.FrameLabel.Visible = not compact
		rustButton.Position = UDim2.fromOffset(24, if compact then 78 else 144)
		inductionButton.Position = UDim2.fromOffset(24, if compact then 166 else 232)
		viewport.Position = UDim2.fromOffset(212, if compact then 70 else 136)
		viewport.Size = UDim2.fromOffset(290, if compact then 248 else 278)
		title.Position = UDim2.fromOffset(526, if compact then 64 else 130)
		subtitle.Position = UDim2.fromOffset(526, if compact then 104 else 170)
		comparison.Position = UDim2.fromOffset(526, if compact then 145 else 218)
		comparison.Size = UDim2.fromOffset(286, if compact then 92 else 116)
		recipe.Position = UDim2.fromOffset(526, if compact then 234 else 338)
		recipe.Size = UDim2.fromOffset(286, if compact then 30 else 44)
		requirements.Visible = not compact
		action.Position = UDim2.fromOffset(526, if compact then 276 else 394)
		balance.Visible = not compact
		forge.PreviewNote.Visible = not compact
		for _, child in forge:GetChildren() do
			if child.Name == "Rule" and child:IsA("Frame") and child.Position.Y.Offset > 0 then
				child.Visible = not compact
			end
		end
	end
	forgeScale.Scale =
		math.min(1, (size.X - 24) / 840, (size.Y - 24) / (if compact then 346 else 496))
end
RunService.RenderStepped:Connect(function(dt)
	clock += dt
	markerClock += dt
	if held and not open and clock > (if state and state.equipped == 2 then 0.65 else 0.85) then
		clock = 0
		remote:FireServer("pull", pullAim())
	end
	pullTrack.Visible = held and not open
	pullFill.Size = UDim2.fromScale(
		math.clamp(clock / (if state and state.equipped == 2 then 0.65 else 0.85), 0, 1),
		1
	)
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then
		health.Text = "INTEGRITY  " .. math.ceil(h.Health)
		healthFill.Size = UDim2.fromScale(math.clamp(h.Health / h.MaxHealth, 0, 1), 1)
	end
	local cam = workspace.CurrentCamera
	local size = cam.ViewportSize
	droneReceipt.Visible = not open and os.clock() < droneReceiptUntil
	context.Position = UDim2.new(0.5, -235, 0, if size.X < 1000 then 150 else 78)
	cameraClock += dt
	if cameraClock > 0.1 then
		cameraClock = 0
		for p in cameraFaded do
			if p.Parent then
				p.LocalTransparencyModifier = 0
			end
		end
		table.clear(cameraFaded)
		local body = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
		if body then
			if #cameraDecor == 0 then
				local runtime = workspace:FindFirstChild("GravityFoundryV2Runtime")
				for _, p in (if runtime then runtime:GetDescendants() else {}) do
					if p:IsA("BasePart") and p:GetAttribute("CameraFade") then
						table.insert(cameraDecor, p)
					end
				end
			end
			for _, p in cameraDecor do
				if
					p.Parent
					and (p.Position - body.Position).Magnitude < 36
					and cameraBlocked(
						p,
						cam.CFrame.Position,
						body.Position + Vector3.new(0, 1.5, 0)
					)
				then
					p.LocalTransparencyModifier = 1
					cameraFaded[p] = true
				end
			end
		end
	end
	layout(size)
	hudScale.Scale = if size.X < 900 then 0.82 else 1
	objectivePanel.Position = UDim2.new(1, -math.floor(310 * hudScale.Scale) - 16, 0, 16)
	ledger.Position = UDim2.new(1, -244, 0, 128)
	if not state or open or not h or h.Health <= 0 then
		player:SetAttribute("V2PullActive", false)
		MagneticFX.target(nil, "UNAVAILABLE")
		context.Visible = false
		marker.Enabled = false
		highlight.Enabled = false
		highlight.Adornee = nil
		return
	end
	local runtime = workspace:FindFirstChild("GravityFoundryV2Runtime")
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { c }
	local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 90, params)
	context.Text = ""
	highlight.Enabled = false
	highlight.Adornee = nil
	local source = sourceTarget()
	local body = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	local selectedStatus = if source and body then sourceStatus(source, body) else "UNAVAILABLE"
	player:SetAttribute("V2PullActive", held and selectedStatus == "READY")
	MagneticFX.target(source, selectedStatus)
	if source or hit then
		local p = source or (hit :: RaycastResult).Instance
		local key = p:GetAttribute("NodeKey")
		if key and source then
			aimed = true
			local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
			local status = if r then sourceStatus(p :: BasePart, r) else "UNAVAILABLE"
			context.Text = if status ~= "READY"
				then (if status == "STORAGE FULL"
					then "STORAGE FULL — LAUNCH METAL"
					elseif status == "RECHARGING" then "SOURCE RECHARGING"
					elseif status == "OBSTRUCTED" then "SOURCE BLOCKED — MOVE AROUND"
					else status)
				else (if p:GetAttribute("QuestComponent")
					then "HOLD E — SECURE THE UNIQUE CORE"
					elseif p:GetAttribute("Wreck") then "HOLD E — LIFT WRECK / CLEAR THE RAIL"
					elseif
						p:GetAttribute("MetalClass") == "Heavy"
					then "HOLD E — EXTRACT HEAVY METAL"
					elseif p:GetAttribute("CombatSupply") then "HOLD E — LOAD COMBAT SCRAP"
					elseif p:GetAttribute("Component") then "HOLD E — REMOVE COMPONENT"
					elseif p:GetAttribute("OneShotSource") then "HOLD E — EXTRACT COUPLING"
					elseif p:GetAttribute("Resource") == "Ferrite" then "E — COLLECT FERRITE +2"
					else "HOLD E — PULL METAL")
			highlight.Adornee = p
			highlight.Enabled = true
			highlight.FillTransparency = 1
			highlight.OutlineColor = if status ~= "READY" then UI.amber else UI.jade
		elseif runtime then
			local enemyModel = p:FindFirstAncestorOfClass("Model")
			if enemyModel and enemyModel:GetAttribute("ContractEnemy") then
				context.Text = "PROTECTED ARMOUR / AIM AT A COMPONENT"
			end
			local sentry = runtime:FindFirstChild("Inspection Sentry")
			if sentry and p:IsDescendantOf(sentry) then
				context.Text = if state.stored > 0
					then "SENTRY / " .. state.enemyHP .. " HP · CLICK TO LAUNCH"
					else "FIND SCRAP TO LOAD AMMUNITION"
				highlight.Adornee = sentry
				highlight.Enabled = false
			end
		end
	end
	if
		state.stored >= state.capacity
		and (
			not source
			or (not source:GetAttribute("CurrencyOnly") and not source:GetAttribute("Component"))
		)
	then
		context.Text = "STORAGE FULL — LAUNCH METAL"
	elseif context.Text == "" and state.stored > 0 then
		context.Text = "CLICK TO LAUNCH"
	elseif context.Text == "" and body and runtime then
		local bench = runtime:FindFirstChild("Forge bench") :: BasePart?
		if bench and (bench.Position - body.Position).Magnitude <= 12 then
			context.Text = "PRESS B TO OPEN FORGE"
		end
	end
	context.Visible = context.Text ~= ""
	context.TextColor3 = if selectedStatus == "READY" then UI.cream else UI.amber
	local id, head, objectiveBody, destination =
		Objectives.describe(state, aimed, launched, launched and os.clock() - launchedAt < 1)
	if id ~= objectiveId then
		objectiveId = id
		UI.flash(heading, UI.jade)
	end
	local lesson = state.tutorialStage or 0
	skipTraining.Text = if UIS.TouchEnabled
		then "Skip Tutorial"
		else if UIS.GamepadEnabled then "B / Skip Tutorial" else "T / Skip Tutorial"
	skipTraining.Visible = lesson >= 1 and lesson <= 3 and not open
	trainingTitle.Visible = lesson >= 1 and lesson <= 3 and os.clock() < introUntil
	if lesson >= 1 and lesson <= 3 then
		local pad = UIS:GetLastInputType() == Enum.UserInputType.Gamepad1
		local pullKey = if UIS.TouchEnabled then "PULL" elseif pad then "L2" else "E"
		local launchKey = if UIS.TouchEnabled then "LAUNCH" elseif pad then "R2" else "CLICK"
		objectiveBody = (
			if lesson == 2 or (lesson == 1 and state.stored >= state.capacity)
				then launchKey
				else pullKey
		)
			.. " • "
			.. objectiveBody
	end
	heading.Text, instruction.Text = head, objectiveBody
	heading.TextSize = if #head > 27 then 17 else 19
	instruction.TextSize = 14
	step.Text = if lesson >= 1 and lesson <= 3
		then "MAGNETIC CALIBRATION / " .. lesson .. " OF 3"
		else "GRAVITY FOUNDRY / ACTIVE OBJECTIVE"
	if markerClock > 0.25 then
		markerClock = 0
		local nearest: BasePart? = nil
		local best = math.huge
		for _, p in (if runtime then runtime:GetDescendants() else {}) do
			if p:IsA("BasePart") then
				local matches = destination ~= ""
					and (
						p.Name:find(destination, 1, true) ~= nil
						or (
							destination == "Practice target"
							and p.Name:lower():find("target", 1, true) ~= nil
						)
					)
				if
					matches
					and not p:GetAttribute("Depleted")
					and not state.depleted[p:GetAttribute("NodeKey")]
				then
					local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
					local d = ((if r then r.Position else cam.CFrame.Position) - p.Position).Magnitude
					if d < best then
						nearest = p
						best = d
					end
				end
			end
		end
		objectiveGlow.Adornee = nearest
		objectiveGlow.Enabled = false -- Objective guidance never implies extractability.
		objectiveLight.Parent = nil
		marker.Adornee = nearest
		marker.Enabled = nearest ~= nil
		markerText.Text = string.upper(
			if destination == "Training steel bracket"
				then "PULL METAL"
				elseif destination == "Training regulator" then "PULL REGULATOR"
				elseif destination == "Forge bench" then "FORGE"
				elseif destination == "Practice target" then "LAUNCH TARGET"
				elseif destination == "Sentry hull" then "INSPECTION SENTRY"
				else destination
		) .. "\n" .. math.ceil(best) .. " STUDS"
	end
	if os.clock() > messageUntil then
		receipt.Text = ""
	end
end)
GuiService.MenuOpened:Connect(function()
	held = false
end)
UIS.WindowFocusReleased:Connect(function()
	held = false
end)
remote:FireServer("state")

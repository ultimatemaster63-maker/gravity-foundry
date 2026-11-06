--!strict
local TweenService = game:GetService("TweenService")
local UI = {}
UI.ink = Color3.fromRGB(17, 26, 30)
UI.surface = Color3.fromRGB(29, 41, 46)
UI.cream = Color3.fromRGB(235, 232, 222)
UI.muted = Color3.fromRGB(170, 184, 184)
UI.jade = Color3.fromRGB(131, 191, 178)
UI.copper = Color3.fromRGB(186, 126, 86)
UI.amber = Color3.fromRGB(230, 183, 92)
function UI.frame(name: string, parent: Instance, size: UDim2, pos: UDim2): Frame
	local f = Instance.new("Frame")
	f.Name, f.Size, f.Position = name, size, pos
	f.BackgroundColor3, f.BorderSizePixel = UI.ink, 0
	f.Parent = parent
	return f
end
function UI.text(
	name: string,
	parent: Instance,
	size: UDim2,
	pos: UDim2,
	value: string,
	pixels: number,
	bold: boolean?
): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.Size, t.Position, t.Text = name, size, pos, value
	t.BackgroundTransparency, t.TextSize = 1, pixels
	t.Font = if bold then Enum.Font.BuilderSansBold else Enum.Font.BuilderSans
	t.TextColor3, t.TextXAlignment, t.TextWrapped = UI.cream, Enum.TextXAlignment.Left, true
	t.Parent = parent
	return t
end
function UI.tween(object: Instance, properties: any)
	TweenService:Create(
		object,
		TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		properties
	):Play()
end
function UI.button(
	name: string,
	parent: Instance,
	size: UDim2,
	pos: UDim2,
	value: string,
	callback: () -> ()
): TextButton
	local b = Instance.new("TextButton")
	b.Name, b.Size, b.Position, b.Text = name, size, pos, value
	b.BackgroundColor3, b.BorderSizePixel, b.AutoButtonColor = UI.surface, 0, false
	b.TextColor3, b.Font, b.TextSize, b.TextWrapped = UI.cream, Enum.Font.BuilderSansBold, 18, true
	b.Parent = parent
	local base = b.BackgroundColor3
	b.MouseEnter:Connect(function()
		base = b.BackgroundColor3
		UI.tween(b, { BackgroundColor3 = Color3.fromRGB(58, 77, 79) })
	end)
	b.MouseLeave:Connect(function()
		UI.tween(b, { BackgroundColor3 = base })
	end)
	b.SelectionGained:Connect(function()
		UI.tween(b, { TextColor3 = UI.jade })
	end)
	b.SelectionLost:Connect(function()
		UI.tween(b, { TextColor3 = UI.cream })
	end)
	b.Activated:Connect(callback)
	return b
end
function UI.rule(parent: Instance, pos: UDim2, size: UDim2, color: Color3?): Frame
	local r = UI.frame("Rule", parent, size, pos)
	r.BackgroundColor3 = color or UI.surface
	return r
end
function UI.flash(t: TextLabel, color: Color3)
	t.TextColor3 = color
	TweenService:Create(t, TweenInfo.new(0.65), { TextColor3 = UI.cream }):Play()
end
return UI

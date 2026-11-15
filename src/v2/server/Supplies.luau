--!strict
-- Three physical offcuts per powered batch. Emergency output only replaces exhausted ammunition.
local Supplies = {}
local TweenService = game:GetService("TweenService")
function Supplies.build(part: any, world: Instance, deposits: { any }): any
	local stations: { any } = {}
	local drops: { any } = {}
	local serial = 0
	local steel, copper, mint =
		Color3.fromRGB(40, 54, 59), Color3.fromRGB(151, 112, 78), Color3.fromRGB(131, 191, 178)
	for _, d in table.clone(deposits) do
		if d.part:GetAttribute("CombatSupply") then
			local base, pos = d.part, d.part.Position
			local station: any = {
				stock = { d },
				destinations = {},
				rollers = {},
				started = false,
				nextOutput = 0,
				index = 1,
				zone = if pos.Z > -57 then 0 else if pos.Z > -103 then 1 else 2,
			}
			part(
				"Recycler cast housing",
				Vector3.new(4.8, 4.5, 3.2),
				CFrame.new(pos + Vector3.new(0, 1, -3.7)),
				steel
			)
			part(
				"Recycler discharge throat",
				Vector3.new(3, 1, 0.18),
				CFrame.new(pos + Vector3.new(0, 0.3, -1.98)),
				Color3.fromRGB(15, 23, 25)
			).CanCollide =
				false
			for _, x in { -2.3, 2.3 } do
				part(
					"Conveyor side rail",
					Vector3.new(0.2, 0.6, 4.5),
					CFrame.new(pos + Vector3.new(x, -0.3, -0.3)),
					copper
				)
				part(
					"Recycler support leg",
					Vector3.new(0.4, 2, 0.5),
					CFrame.new(pos + Vector3.new(x, -0.3, -2.5)),
					steel
				)
			end
			for i = 1, 6 do
				local roller = part(
					"Conveyor driven roller",
					Vector3.new(4.2, 0.3, 0.3),
					CFrame.new(pos + Vector3.new(0, -0.4, -2.1 + i * 0.65)),
					copper
				)
				roller.Shape, roller.CanCollide, roller.CanQuery =
					Enum.PartType.Cylinder, false, false
				table.insert(station.rollers, roller)
			end
			station.lamp = part(
				"Recycler working lamp",
				Vector3.new(0.35, 0.5, 0.35),
				CFrame.new(pos + Vector3.new(2, 3, -3)),
				steel,
				Enum.Material.Neon
			)
			for i, item in station.stock do
				station.destinations[i] = base.CFrame * CFrame.new((i - 1) * 1.25 - 1.25, 0, 0.5)
				item.part.Transparency, item.part.CanQuery = 1, false
				item.part:SetAttribute("Depleted", true)
			end
			local gui = Instance.new("BillboardGui")
			gui.Size, gui.StudsOffset, gui.MaxDistance, gui.Parent =
				UDim2.fromOffset(230, 40), Vector3.new(0, 2, 0), 24, station.lamp
			local text = Instance.new("TextLabel")
			text.Size, text.BackgroundTransparency, text.TextSize, text.TextColor3, text.Font, text.Parent =
				UDim2.fromScale(1, 1),
				1,
				14,
				Color3.fromRGB(215, 211, 199),
				Enum.Font.BuilderSansBold,
				gui
			station.text = text
			table.insert(stations, station)
		end
	end
	local self = {}
	function self.extracted(
		d: any,
		player: Player,
		_s: any,
		capacity: number,
		now: number,
		slots: number
	)
		if slots < capacity or not d.part:GetAttribute("Component") then
			return
		end
		serial += 1
		local p = d.part:Clone()
		p:ClearAllChildren()
		for key in p:GetAttributes() do
			p:SetAttribute(key, nil)
		end
		p.Name = "Dropped " .. d.part.Name
		p.Transparency, p.CanQuery, p.CanCollide, p.Anchored = 0, true, true, false
		local rr = player.Character
			and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local pos = if rr
			then rr.Position + rr.CFrame.RightVector * 3 + Vector3.yAxis
			else d.part.Position + Vector3.new(4, 2, 0)
		if rr then
			local params = RaycastParams.new()
			params.FilterDescendantsInstances = { player.Character :: Model }
			local origin = rr.Position + Vector3.yAxis
			local hit = workspace:Raycast(origin, pos - origin, params)
			if hit then
				pos = hit.Position - rr.CFrame.RightVector * 1.5
			end
		end
		p.CFrame = CFrame.new(pos)
		p.Size *= math.min(1, 2.5 / math.max(p.Size.X, p.Size.Y, p.Size.Z))
		p:SetAttribute("NodeKey", "drop:" .. serial)
		p:SetAttribute("Resource", "Ammunition")
		p:SetAttribute("MetalClass", d.part:GetAttribute("MetalClass") or "Light")
		p.Parent = world
		p:SetNetworkOwner(nil)
		local item = {
			part = p,
			key = "drop:" .. serial,
			kind = "ammo",
			amount = 0,
			regrow = 0,
			expires = now + 90,
		}
		table.insert(deposits, item)
		table.insert(drops, item)
	end
	local previousCycle = 1
	local function output(station: any, index: number, now: number)
		local d = station.stock[index]
		local destination = station.destinations[index]
		d.part.CFrame = destination * CFrame.new(0, 0, -3.4)
		d.part.Transparency, d.part.CanQuery = 0, true
		d.part:SetAttribute("Depleted", false)
		d.part:SetAttribute("ExtractionLocked", true)
		TweenService
			:Create(d.part, TweenInfo.new(1.1, Enum.EasingStyle.Linear), { CFrame = destination })
			:Play()
		d.readyAt = now + 1.1
	end
	function self.step(
		now: number,
		dt: number,
		_states: any,
		_stage: number,
		cycle: number,
		powered: boolean
	)
		if cycle ~= previousCycle then
			previousCycle = cycle
			for _, station in stations do
				station.started = false
				for _, d in station.stock do
					d.part:SetAttribute("Depleted", true)
					d.part.Transparency, d.part.CanQuery = 1, false
				end
			end
		end
		for _, station in stations do
			local on = station.zone == 0 or powered
			if on and not station.started then
				station.started, station.index, station.nextOutput = true, 1, now + 1.4
			end
			if on and station.index <= #station.stock and now >= station.nextOutput then
				output(station, station.index, now)
				station.index += 1
				station.nextOutput = now + 0.65
			end
			-- Each powered outlet keeps at most one ready piece and replaces consumed stock.
			local first = station.stock[1]
			if
				on
				and station.index > #station.stock
				and first.part:GetAttribute("Depleted")
				and now >= station.nextOutput
			then
				output(station, 1, now)
				station.nextOutput = now + 3.5
			elseif not first.part:GetAttribute("Depleted") then
				station.nextOutput = now + 2.4
			end
			local available = 0
			for _, d in station.stock do
				if not d.part:GetAttribute("Depleted") then
					available += 1
				end
				if d.readyAt and now >= d.readyAt then
					d.part:SetAttribute("ExtractionLocked", false)
					d.readyAt = nil
				end
			end
			station.lamp.Color = if on then mint else steel
			station.text.Text = if not on
				then "GENERATOR OFFLINE / EXTRACT SHAFT JAM"
				else "FEED / " .. available .. " READY • AUTO 3.5s"
			if on then
				for _, roller in station.rollers do
					roller.CFrame *= CFrame.Angles(dt * 4, 0, 0)
				end
			end
		end
		for i = #drops, 1, -1 do
			local d = drops[i]
			if now >= d.expires or d.part:GetAttribute("Depleted") or d.part.Position.Y < -20 then
				d.part:Destroy()
				local index = table.find(deposits, d)
				if index then
					table.remove(deposits, index)
				end
				table.remove(drops, i)
			end
		end
	end
	return self
end
return Supplies

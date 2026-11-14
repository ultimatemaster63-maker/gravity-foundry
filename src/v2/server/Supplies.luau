--!strict
-- Global physical stock; no client cooldown can mint a second claim.
local Supplies = {}
local TweenService = game:GetService("TweenService")
function Supplies.build(part: any, world: Instance, deposits: { any }): any
	local stations: { any } = {}
	local drops: { any } = {}
	local serial = 0
	local initial = table.clone(deposits)
	for _, d in initial do
		if d.part:GetAttribute("CombatSupply") then
			local base = d.part
			local heavy = base:GetAttribute("MetalClass") == "Heavy"
			local station: any = { stock = { d }, emptyAt = 0, phase = 0 }
			local pos = base.Position
			part(
				"Recycler hopper",
				Vector3.new(3, 2.5, 2),
				CFrame.new(pos + Vector3.new(0, 1, -3)),
				Color3.fromRGB(40, 54, 59)
			)
			part(
				"Scrap intake",
				Vector3.new(2.4, 0.2, 1.4),
				CFrame.new(pos + Vector3.new(0, 2.3, -3)),
				Color3.fromRGB(16, 23, 25)
			)
			station.lamp = part(
				"Recycler working lamp",
				Vector3.new(0.4, 0.4, 0.4),
				CFrame.new(pos + Vector3.new(1.7, 2, -3)),
				Color3.fromRGB(131, 191, 178),
				Enum.Material.Neon
			)
			station.roller = part(
				"Recycler drive spindle",
				Vector3.new(0.6, 1.4, 1.4),
				CFrame.new(pos + Vector3.new(-1.8, 1, -3)),
				Color3.fromRGB(151, 112, 78)
			)
			station.roller.Shape = Enum.PartType.Cylinder
			for i = 2, (if heavy then 1 else 4) do
				local p = base:Clone()
				p.Name = "Recycled steel offcut " .. i
				p.CFrame = base.CFrame
					* CFrame.new((i % 2) * 1.8 - 0.9, math.floor(i / 2) * 0.75, 0)
				p.Parent = world
				local key = d.key .. ":batch:" .. i
				p:SetAttribute("NodeKey", key)
				local item = { part = p, key = key, kind = "ammo", amount = 0, regrow = 12 }
				table.insert(deposits, item)
				table.insert(station.stock, item)
			end
			local gui = Instance.new("BillboardGui")
			gui.Size, gui.StudsOffset, gui.MaxDistance =
				UDim2.fromOffset(210, 40), Vector3.new(0, 3, 0), 30
			gui.Parent = station.lamp
			local text = Instance.new("TextLabel")
			text.Size, text.BackgroundTransparency, text.TextSize = UDim2.fromScale(1, 1), 1, 14
			text.TextColor3, text.Font = Color3.fromRGB(215, 211, 199), Enum.Font.BuilderSansBold
			text.Parent = gui
			station.text, station.delay = text, if heavy then 24 else 12
			table.insert(stations, station)
		end
	end
	local self = {}
	function self.extracted(d: any, player: Player, s: any, capacity: number, now: number)
		if #s.held < capacity or not d.part:GetAttribute("Component") then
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
	local previousStage, previousCycle = 0, 1
	function self.step(now: number, dt: number, states: any, stage: number, cycle: number)
		local transition = stage ~= previousStage or cycle ~= previousCycle
		previousStage, previousCycle = stage, cycle
		for _, station in stations do
			local available = 0
			for _, d in station.stock do
				if not d.part:GetAttribute("Depleted") then
					available += 1
				end
				-- The feed jam locks every piece in the same outlet.
				if d ~= station.stock[1] then
					d.part:SetAttribute(
						"ExtractionLocked",
						station.stock[1].part:GetAttribute("ExtractionLocked")
					)
				end
			end
			if available > 0 then
				station.emptyAt = 0
			elseif station.emptyAt == 0 then
				station.emptyAt = now
			end
			local needed = false
			for player, s in states do
				local rr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if rr and #s.held == 0 and (rr.Position - station.lamp.Position).Magnitude < 30 then
					needed = true
				end
			end
			local working = available == 0 and needed
			station.lamp.Color = if working
				then Color3.fromRGB(235, 163, 65)
				else Color3.fromRGB(131, 191, 178)
			station.text.Text = if working
				then "RECYCLING / NEXT BATCH"
				else "METAL STOCK / " .. available .. " READY"
			if working then
				station.roller.CFrame *= CFrame.Angles(dt * 4, 0, 0)
			end
			if transition or (working and now - station.emptyAt >= station.delay) then
				for _, d in station.stock do
					if d.part:GetAttribute("Depleted") then
						local dest = d.part.CFrame
						d.part.CFrame *= CFrame.new(0, 0, -2)
						d.part.Transparency, d.part.CanQuery = 0, true
						d.part:SetAttribute("Depleted", false)
						TweenService:Create(d.part, TweenInfo.new(0.8), { CFrame = dest }):Play()
					end
				end
				station.emptyAt = 0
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

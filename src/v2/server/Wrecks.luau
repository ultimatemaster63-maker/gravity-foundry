--!strict
local Body = require(game.ReplicatedStorage.GravityFoundryShared.MetalBody)
local Wrecks = {}
function Wrecks.build(world: Instance, deposits: { any }, motion: RemoteEvent): any
	local active: { any } = {}
	local serial = 0
	local self = {}
	function self.spawn(model: Model, hull: BasePart)
		serial += 1
		local root = hull:Clone()
		root:ClearAllChildren()
		for key in root:GetAttributes() do
			root:SetAttribute(key, nil)
		end
		root.Name = model.Name .. " wreck"
		root.Anchored, root.CanCollide, root.CanTouch, root.CanQuery = true, true, false, true
		root.Material = Enum.Material.CorrodedMetal
		root:SetAttribute("Wreck", true)
		root:SetAttribute("MetalClass", "Heavy")
		root:SetAttribute("Resource", "Ammunition")
		root:SetAttribute("NodeKey", "wreck:" .. serial)
		local count = 0
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") and p ~= hull and p.Transparency < 1 and count < 40 then
				count += 1
				local v = p:Clone()
				v:ClearAllChildren()
				for key in v:GetAttributes() do
					v:SetAttribute(key, nil)
				end
				v:SetAttribute("BodyOffset", hull.CFrame:ToObjectSpace(p.CFrame))
				v.Anchored, v.CanCollide, v.CanQuery, v.CanTouch = true, false, false, false
				v.Material = if p.Material == Enum.Material.Neon
					then Enum.Material.Metal
					else p.Material
				v.Parent = root
			end
		end
		root.Parent = world
		local now = os.clock()
		local d = {
			part = root,
			key = "wreck:" .. serial,
			kind = "ammo",
			amount = 0,
			regrow = 0,
			expires = now + 120,
			born = now,
			origin = hull.CFrame,
			destination = CFrame.new(hull.Position.X, 1.5, hull.Position.Z)
				* hull.CFrame.Rotation
				* CFrame.Angles(0.9, 0, 0.35),
		}
		table.insert(deposits, d)
		table.insert(active, d)
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				p.Transparency, p.CanQuery, p.CanCollide, p.CanTouch = 1, false, false, false
			end
		end
		motion:FireAllClients({
			kind = "impact",
			position = hull.Position,
			normal = Vector3.yAxis,
			hit = true,
			heavy = true,
			disabled = true,
		})
	end
	function self.step(now: number)
		for i = #active, 1, -1 do
			local d = active[i]
			if now >= d.expires or d.part:GetAttribute("Depleted") or (#active > 8 and i == 1) then
				d.part:Destroy()
				local index = table.find(deposits, d)
				if index then
					table.remove(deposits, index)
				end
				table.remove(active, i)
			elseif now - d.born < 0.8 then
				Body.move(
					d.part,
					d.origin:Lerp(d.destination, math.clamp((now - d.born) / 0.75, 0, 1))
				)
			end
		end
	end
	return self
end
return Wrecks

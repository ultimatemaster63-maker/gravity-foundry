--!strict
-- Shared forgiving selection; the server supplies its own readiness and sight checks.
local Targeting = {}
local Profiles = require(script.Parent.MagneticProfiles)
-- Stock on adjacent outlets must not occlude one another. Solid machinery and
-- walls still block the field; cosmetic geometry is already non-queryable.
function Targeting.visible(
	source: BasePart,
	origin: Vector3,
	character: Model?,
	sources: { BasePart }
): boolean
	local ignore: { Instance } = {}
	if character then
		table.insert(ignore, character)
	end
	for _, other in sources do
		if other ~= source then
			table.insert(ignore, other)
		end
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	local hit = workspace:Raycast(origin, source.Position - origin, params)
	return hit == nil or hit.Instance == source
end
function Targeting.status(
	source: BasePart,
	origin: Vector3,
	reach: number,
	tier: number,
	stored: number,
	capacity: number,
	cooling: boolean,
	visible: boolean
): string
	if source:GetAttribute("Depleted") then
		return "RECOVERED"
	end
	if
		stored >= capacity
		and not source:GetAttribute("CurrencyOnly")
		and not source:GetAttribute("Component")
	then
		return "STORAGE FULL"
	end
	if source:GetAttribute("Wreck") and stored > 0 then
		return "CLEAR RAIL FOR WRECK"
	end
	if cooling then
		return "RECHARGING"
	end
	if source:GetAttribute("ExtractionLocked") then
		return "MOUNT LOCKED • WAIT FOR RECOVERY"
	end
	if (source.Position - origin).Magnitude > reach then
		return "OUT OF RANGE"
	end
	if source:GetAttribute("MetalClass") == "Heavy" and not Profiles.get(tier).heavy then
		return "REQUIRES INDUCTION"
	end
	if not visible then
		return "OBSTRUCTED"
	end
	return "READY"
end
function Targeting.pick(
	parts: { BasePart },
	origin: Vector3,
	aim: Vector3,
	reach: number,
	ready: (BasePart) -> boolean,
	visible: (BasePart) -> boolean,
	previous: BasePart?,
	rangeOrigin: Vector3?
): BasePart?
	local direction = aim - origin
	if direction.Magnitude < 0.01 then
		return nil
	end
	local best, score = nil, -math.huge
	for _, part in parts do
		local delta = part.Position - origin
		local distance = delta.Magnitude
		local facing = if distance > 0.01 then delta.Unit:Dot(direction.Unit) else 1
		local range = (part.Position - (rangeOrigin or origin)).Magnitude
		if range <= reach and facing >= 0.45 and ready(part) and visible(part) then
			local rank = facing * 4
				- distance / reach * 0.3
				+ (if part == previous then 0.16 else 0)
			if rank > score then
				best, score = part, rank
			end
		end
	end
	return best
end
return Targeting

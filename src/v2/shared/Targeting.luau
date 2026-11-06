--!strict
-- Shared forgiving selection; the server supplies its own readiness and sight checks.
local Targeting = {}
function Targeting.pick(
	parts: { BasePart },
	origin: Vector3,
	aim: Vector3,
	reach: number,
	ready: (BasePart) -> boolean,
	visible: (BasePart) -> boolean,
	previous: BasePart?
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
		if distance <= reach and facing >= 0.45 and ready(part) and visible(part) then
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

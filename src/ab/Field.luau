--!strict
local Targeting = require(script.Parent.Targeting)
local Field = {}
function Field.ready(p: BasePart, r: BasePart, stored: number): boolean
	if not p:GetAttribute("NodeKey") or not p:IsDescendantOf(workspace) then
		return false
	end
	local origin = r.Position + Vector3.yAxis
	return Targeting.status(
		p,
		origin,
		18,
		1,
		stored,
		2,
		false,
		Targeting.visible(p, origin, r.Parent :: Model, {})
	) == "READY"
end
return Field

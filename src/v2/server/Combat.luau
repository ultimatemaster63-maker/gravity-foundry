--!strict
local Combat = {}
function Combat.clear(origin: Vector3, target: Vector3, ignore: { Instance }): boolean
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	return workspace:Raycast(origin, target - origin, params) == nil
end
return Combat

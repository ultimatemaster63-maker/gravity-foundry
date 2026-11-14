--!strict
-- Editable, asset-free animation source. Times are seconds and angles are degrees.
local Motion = {}
Motion.pullTime = 0.62
Motion.releaseDelay = 0.09
Motion.poses = {
	volley = {
		{ 0, 30, -35, 0.35 },
		{ 0.09, 64, -22, 0.8 },
		{ 0.20, 76, -8, 1 },
		{ 0.24, 90, -4, 1 },
		{ 0.48, 0, 0, 0 },
	},
	stored = {
		{ 0, 26, -24, 0.8 },
		{ 0.10, 32, -30, 0.45 },
		{ 0.28, 0, 0, 0 },
	},
	pull = {
		{ 0, 0, 0, 0 },
		{ 0.11, 58, -22, 0.55 },
		{ 0.30, 72, -12, 1 },
		{ 0.49, 63, -28, 0.65 },
		{
			0.82,
			0,
			0,
			0,
		},
	},
	launch = {
		{ 0, 18, -38, 0.25 },
		{ 0.08, 76, -10, 1 },
		{ 0.16, 90, -4, 1 },
		{ 0.26, 65, -28, 0.35 },
		{
			0.56,
			0,
			0,
			0,
		},
	},
	equip = {
		{ 0, 12, -42, 0 },
		{ 0.20, 38, -65, 0.4 },
		{ 0.48, 34, -60, 1 },
		{ 0.72, 18, -28, 0.3 },
		{
			0.95,
			0,
			0,
			0,
		},
	},
}
function Motion.sample(kind: string, elapsed: number): (number, number, number)
	local keys = Motion.poses[kind]
	if not keys or elapsed < 0 then
		return 0, 0, 0
	end
	for i = 2, #keys do
		local a, b = keys[i - 1], keys[i]
		if elapsed <= b[1] then
			local t = math.clamp((elapsed - a[1]) / (b[1] - a[1]), 0, 1)
			t = t * t * (3 - 2 * t)
			return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t, a[4] + (b[4] - a[4]) * t
		end
	end
	return 0, 0, 0
end
function Motion.rail(tier: number, slot: number, t: number, size: Vector3?, count: number?): CFrame
	local side = if slot % 2 == 1 then -1 else 1
	local row = math.floor((slot - 1) / 2)
	local extent = if size then math.max(size.X, size.Y, size.Z) * 0.5 else 1
	local width = (if tier == 2 then 2.15 else 2.05) + extent * 0.35 + row * (1.25 + extent * 0.3)
	local y = if slot == 1 then 0.1 else 0.55 + row * 0.35
	local depth = -2.7 + row * (1.6 + extent * 0.35) + (if count and count > 2 then 0.1 else 0)
	return CFrame.new(side * width, y + math.sin(t * 2.1 + slot) * 0.04, depth)
		* CFrame.Angles(0.08, side * 0.13, side * 0.08 + math.sin(t * 1.7 + slot) * 0.018)
end

function Motion.pull(
	origin: CFrame,
	destination: CFrame,
	hand: Vector3,
	elapsed: number,
	duration: number?
): CFrame
	local resistance = (duration or Motion.pullTime) * 0.32
	if elapsed < resistance then
		local u = math.clamp(elapsed / resistance, 0, 1)
		return origin
			* CFrame.new(math.sin(u * 26) * 0.035 * u, 0.12 * u, 0)
			* CFrame.Angles(0, 0, math.sin(u * 18) * 0.06 * u)
	end
	local t =
		math.clamp((elapsed - resistance) / ((duration or Motion.pullTime) - resistance), 0, 1)
	t = t * t * (3 - 2 * t)
	local a = origin.Position + Vector3.new(0, 0.16, 0)
	local c = destination.Position
	-- Approach the storage lane from above rather than passing through the pilot.
	local b = Vector3.new(c.X, math.max(a.Y, c.Y, hand.Y) + 1.4, c.Z - 1.2)
	local pos = a * (1 - t) ^ 2 + b * (2 * (1 - t) * t) + c * t * t
	return CFrame.new(pos) * origin.Rotation:Lerp(destination.Rotation, t)
end
-- The same curve drives the authoritative projectile and its render proxy.
function Motion.flight(
	origin: CFrame,
	destination: Vector3,
	elapsed: number,
	duration: number,
	heavy: boolean,
	releaseDelay: number?
): CFrame
	local t = math.clamp((elapsed - (releaseDelay or Motion.releaseDelay)) / duration, 0, 1)
	local u = t * t
	local delta = destination - origin.Position
	local side = if delta.Magnitude > 0.01 then delta.Unit:Cross(Vector3.yAxis) else Vector3.xAxis
	local bend = math.min(delta.Magnitude * 0.13, if heavy then 3 else 4.5)
	local middle = origin.Position:Lerp(destination, 0.42)
		+ side * bend
		+ Vector3.yAxis * (bend * 0.5)
	local pos = origin.Position * (1 - u) ^ 2 + middle * 2 * (1 - u) * u + destination * u ^ 2
	return CFrame.new(pos)
		* origin.Rotation
		* CFrame.Angles(t * (if heavy then 2.4 else 5), 0, t * 0.6)
end
return Motion

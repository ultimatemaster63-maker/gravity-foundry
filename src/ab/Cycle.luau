--!strict
-- Single bay. Each reset replaces the entire cycle, including its timers.
local Cycle = {}
export type State = { mode: string, released: boolean, untilTime: number, lift: number, won: boolean }
function Cycle.new(mode: string): State
	return { mode = mode, released = false, untilTime = 0, lift = 0, won = false }
end
function Cycle.open(s: State, t: number): boolean
	return s.released or t < s.untilTime
end
function Cycle.strike(s: State, t: number)
	if s.released or s.won then
		return
	end
	if s.mode == "A" then
		s.untilTime = t + 5
	else
		s.untilTime = if Cycle.open(s, t) then 0 else math.huge
	end
end
function Cycle.step(s: State, t: number, dt: number): boolean
	local up = Cycle.open(s, t)
	s.lift = math.clamp(s.lift + (if up then dt else -dt) * 1.5, 0, 1)
	return up and s.lift == 1 and not s.won
end
return Cycle

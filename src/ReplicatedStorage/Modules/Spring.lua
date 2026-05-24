-- Spring.lua
-- WHAT: Smooth spring math for weapon sway and recoil (bouncy but controlled motion).
-- LEARNING: Springs lerp toward a target over time — great for FPS gun feel.

local Spring = {}
Spring.__index = Spring

export type Spring = typeof(setmetatable({} :: {
	Position: Vector3,
	Velocity: Vector3,
	Target: Vector3,
	Damping: number,
	Speed: number,
}, Spring))

function Spring.new(initial: Vector3?, damping: number?, speed: number?): Spring
	local self = setmetatable({}, Spring)
	self.Position = initial or Vector3.zero
	self.Velocity = Vector3.zero
	self.Target = initial or Vector3.zero
	self.Damping = damping or 0.75
	self.Speed = speed or 12
	return self
end

function Spring:setTarget(target: Vector3)
	self.Target = target
end

function Spring:impulse(force: Vector3)
	self.Velocity += force
end

function Spring:update(dt: number): Vector3
	local displacement = self.Target - self.Position
	local acceleration = displacement * (self.Speed * self.Speed) - self.Velocity * (2 * self.Damping * self.Speed)
	self.Velocity += acceleration * dt
	self.Position += self.Velocity * dt
	return self.Position
end

return Spring

-- GunState.lua
-- WHAT: Shared client-side state for aiming, recoil, and movement (for HUD + camera).
-- LEARNING: BindableEvent lets LocalScripts signal each other without RemoteEvents.

local GunState = {
	isAiming = false,
	isMoving = false,
}

GunState.OnLocalFire = Instance.new("BindableEvent")

function GunState.fireLocalEffects()
	GunState.OnLocalFire:Fire()
end

return GunState

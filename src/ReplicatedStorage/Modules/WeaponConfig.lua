-- WeaponConfig.lua
-- WHAT: Weapon stats for balance tuning (damage, fire rate, ammo, etc.).
-- LEARNING: Keeping stats in one module makes balancing easy without hunting through code.

local WeaponConfig = {}

WeaponConfig.DEFAULT_WEAPON = "Rifle"

WeaponConfig.Weapons = {
	Rifle = {
		Damage = 25,
		FIRE_RATE = 12, -- shots per second
		RANGE = 500,
		MAG_SIZE = 30,
		RESERVE_AMMO = 90,
		RELOAD_TIME = 1.8,
		HEADSHOT_MULTIPLIER = 2,
		-- Camera / viewmodel tuning
		RECOIL_PITCH = 0.04,
		RECOIL_YAW = 0.015,
		ADS_FOV = 55,
		HIP_FOV = 70,
	},
}

function WeaponConfig.get(weaponId: string)
	local stats = WeaponConfig.Weapons[weaponId]
	if not stats then
		warn("[WeaponConfig] Unknown weapon:", weaponId, "— using Rifle")
		return WeaponConfig.Weapons.Rifle
	end
	return stats
end

-- Legacy flat fields (point at default rifle for older require() patterns)
local defaultStats = WeaponConfig.Weapons.Rifle
WeaponConfig.DAMAGE = defaultStats.Damage
WeaponConfig.HEADSHOT_MULTIPLIER = defaultStats.HEADSHOT_MULTIPLIER
WeaponConfig.RANGE = defaultStats.RANGE
WeaponConfig.FIRE_RATE = defaultStats.FIRE_RATE
WeaponConfig.MAX_SHOTS_PER_SECOND = defaultStats.FIRE_RATE

return WeaponConfig

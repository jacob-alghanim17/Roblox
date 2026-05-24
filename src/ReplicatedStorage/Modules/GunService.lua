-- GunService.lua
-- WHAT: Server-side gun logic (validation, raycasts, ammo, damage).
-- LEARNING: ModuleScripts let other server scripts call GunService.resetAmmo() for rounds.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HitDetection = require(ReplicatedStorage.Modules.HitDetection)
local WeaponConfig = require(ReplicatedStorage.Modules.WeaponConfig)
local Remotes = require(ReplicatedStorage.Modules.Remotes)

local GunService = {}

type AmmoState = {
	mag: number,
	reserve: number,
	lastFireTime: number,
	reloading: boolean,
	weaponId: string,
}

local ammoByUserId: { [number]: AmmoState } = {}

local fireWeapon: RemoteEvent
local bulletImpact: RemoteEvent
local playerDamaged: RemoteEvent
local playerEliminated: RemoteEvent
local playerAmmoUpdate: RemoteEvent
local killFeed: RemoteEvent
local reloadWeapon: RemoteFunction

local function getWeaponStats(weaponId: string?)
	return WeaponConfig.get(weaponId or WeaponConfig.DEFAULT_WEAPON)
end

local function getAmmoState(player: Player, weaponId: string?): AmmoState
	local uid = player.UserId
	local id = weaponId or WeaponConfig.DEFAULT_WEAPON
	local state = ammoByUserId[uid]
	local stats = getWeaponStats(id)

	if not state or state.weaponId ~= id then
		state = {
			mag = stats.MAG_SIZE,
			reserve = stats.RESERVE_AMMO,
			lastFireTime = 0,
			reloading = false,
			weaponId = id,
		}
		ammoByUserId[uid] = state
	end

	return state
end

function GunService.syncAmmo(player: Player)
	local state = ammoByUserId[player.UserId]
	if not state then
		return
	end

	player:SetAttribute("MagAmmo", state.mag)
	player:SetAttribute("ReserveAmmo", state.reserve)
	player:SetAttribute("WeaponId", state.weaponId)
	playerAmmoUpdate:FireClient(player, state.mag, state.reserve, state.weaponId)
end

function GunService.resetAmmo(player: Player, weaponId: string?)
	local stats = getWeaponStats(weaponId)
	ammoByUserId[player.UserId] = {
		mag = stats.MAG_SIZE,
		reserve = stats.RESERVE_AMMO,
		lastFireTime = 0,
		reloading = false,
		weaponId = weaponId or WeaponConfig.DEFAULT_WEAPON,
	}
	GunService.syncAmmo(player)
end

local function isRoundActive(): boolean
	return workspace:GetAttribute("RoundActive") == true
end

local function canPlayerShoot(player: Player): boolean
	if not isRoundActive() then
		return false
	end
	if player:GetAttribute("CanShoot") == false then
		return false
	end
	local character = player.Character
	if not character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function getHeadPosition(character: Model): Vector3?
	local head = character:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head.Position
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

local function incrementStat(player: Player, statName: string, amount: number)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end
	local stat = leaderstats:FindFirstChild(statName)
	if stat and stat:IsA("IntValue") then
		stat.Value += amount
	end
end

local function handleFire(player: Player, origin: Vector3, direction: Vector3, weaponId: string?)
	if not canPlayerShoot(player) then
		return
	end

	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then
		return
	end
	if direction.Magnitude < 0.001 then
		return
	end

	local stats = getWeaponStats(weaponId)
	local ammoState = getAmmoState(player, weaponId)

	if ammoState.reloading or ammoState.mag <= 0 then
		return
	end

	local now = os.clock()
	local minInterval = 1 / math.max(stats.FIRE_RATE, 0.01)
	if now - ammoState.lastFireTime < minInterval then
		return
	end

	local character = player.Character
	if not character then
		return
	end

	local headPos = getHeadPosition(character)
	if headPos and (origin - headPos).Magnitude > 12 then
		return
	end

	ammoState.lastFireTime = now
	ammoState.mag -= 1
	GunService.syncAmmo(player)

	local result = HitDetection.Raycast(origin, direction, stats.RANGE, { character })
	local impactPosition = origin + direction.Unit * stats.RANGE

	if result then
		impactPosition = result.Position
		local hitPart = result.Instance
		local humanoid = HitDetection.findHumanoidFromPart(hitPart)

		if humanoid and humanoid.Health > 0 then
			local damage = stats.Damage
			if hitPart.Name:lower():find("head") then
				damage *= stats.HEADSHOT_MULTIPLIER
			end

			humanoid:TakeDamage(damage)
			playerDamaged:FireAllClients(humanoid, damage, player)

			if humanoid.Health <= 0 then
				local victimPlayer = Players:GetPlayerFromCharacter(humanoid.Parent)
				if victimPlayer then
					incrementStat(player, "Kills", 1)
					incrementStat(victimPlayer, "Deaths", 1)
					playerEliminated:FireAllClients(player, victimPlayer)
					killFeed:FireAllClients(player.Name, victimPlayer.Name)
				end
			end
		end
	end

	bulletImpact:FireAllClients(player, origin, impactPosition, weaponId or WeaponConfig.DEFAULT_WEAPON)
end

function GunService.init()
	fireWeapon = Remotes.getEvent(Remotes.EventNames.FireWeapon)
	bulletImpact = Remotes.getEvent(Remotes.EventNames.BulletImpact)
	playerDamaged = Remotes.getEvent(Remotes.EventNames.PlayerDamaged)
	playerEliminated = Remotes.getEvent(Remotes.EventNames.PlayerEliminated)
	playerAmmoUpdate = Remotes.getEvent(Remotes.EventNames.PlayerAmmoUpdate)
	killFeed = Remotes.getEvent(Remotes.EventNames.KillFeed)
	reloadWeapon = Remotes.getFunction(Remotes.FunctionNames.ReloadWeapon)

	fireWeapon.OnServerEvent:Connect(function(player, origin, direction, weaponId)
		handleFire(player, origin, direction, weaponId)
	end)

	reloadWeapon.OnServerInvoke = function(player, weaponId)
		if player:GetAttribute("CanShoot") == false then
			return false
		end

		local stats = getWeaponStats(weaponId)
		local ammoState = getAmmoState(player, weaponId)

		if ammoState.reloading or ammoState.mag >= stats.MAG_SIZE or ammoState.reserve <= 0 then
			return false
		end

		ammoState.reloading = true
		task.wait(stats.RELOAD_TIME)

		if not player.Parent then
			return false
		end

		local needed = stats.MAG_SIZE - ammoState.mag
		local pulled = math.min(needed, ammoState.reserve)
		ammoState.mag += pulled
		ammoState.reserve -= pulled
		ammoState.reloading = false
		GunService.syncAmmo(player)
		return true
	end

	Players.PlayerAdded:Connect(function(player)
		GunService.resetAmmo(player, WeaponConfig.DEFAULT_WEAPON)
		player.CharacterAdded:Connect(function()
			GunService.resetAmmo(player, WeaponConfig.DEFAULT_WEAPON)
		end)
	end)

	for _, player in Players:GetPlayers() do
		GunService.resetAmmo(player, WeaponConfig.DEFAULT_WEAPON)
	end
end

return GunService

-- GunController.client.lua
-- WHAT: Reads mouse input and tells the server when you fire or reload.
-- LEARNING: Clients send aim direction; the server raycasts to prevent cheating.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Remotes = require(ReplicatedStorage.Modules.Remotes)
local WeaponConfig = require(ReplicatedStorage.Modules.WeaponConfig)
local GunState = require(ReplicatedStorage.Modules.GunState)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local fireWeapon = Remotes.getEvent(Remotes.EventNames.FireWeapon)
local bulletImpact = Remotes.getEvent(Remotes.EventNames.BulletImpact)
local reloadWeapon = Remotes.getFunction(Remotes.FunctionNames.ReloadWeapon)

local weaponId = WeaponConfig.DEFAULT_WEAPON
local stats = WeaponConfig.get(weaponId)
local canFire = true
local lastFireTime = 0

local function getAimDirection(): Vector3?
	if not camera then
		return nil
	end
	return camera.CFrame.LookVector
end

local function canShootNow(): boolean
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

local function fire()
	if not canShootNow() then
		return
	end

	local now = os.clock()
	local minInterval = 1 / stats.FIRE_RATE
	if now - lastFireTime < minInterval then
		return
	end
	lastFireTime = now

	local origin = camera.CFrame.Position
	local direction = getAimDirection()
	if not direction then
		return
	end

	fireWeapon:FireServer(origin, direction, weaponId)
	GunState.fireLocalEffects()
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		fire()
	elseif input.KeyCode == Enum.KeyCode.R then
		task.spawn(function()
			reloadWeapon:InvokeServer(weaponId)
		end)
	end
end)

bulletImpact.OnClientEvent:Connect(function(shooter: Player, origin: Vector3, impactPosition: Vector3, firedWeaponId: string)
	if shooter ~= player then
		return
	end

	-- Simple tracer for your own shots (expand with particles later)
	local distance = (impactPosition - origin).Magnitude
	if distance < 1 then
		return
	end

	local tracer = Instance.new("Part")
	tracer.Name = "Tracer"
	tracer.Anchored = true
	tracer.CanCollide = false
	tracer.Material = Enum.Material.Neon
	tracer.Color = Color3.fromRGB(255, 220, 120)
	tracer.Size = Vector3.new(0.08, 0.08, distance)
	tracer.CFrame = CFrame.lookAt(origin, impactPosition) * CFrame.new(0, 0, -distance / 2)
	tracer.Parent = workspace
	task.delay(0.05, function()
		tracer:Destroy()
	end)
end)

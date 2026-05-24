-- CameraController.client.lua
-- WHAT: FPS camera — mouse lock, ADS zoom, and recoil kick.
-- LEARNING: CurrentCamera.FieldOfView controls zoom; UserInputService locks the mouse.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponConfig = require(ReplicatedStorage.Modules.WeaponConfig)
local GunState = require(ReplicatedStorage.Modules.GunState)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local stats = WeaponConfig.get(WeaponConfig.DEFAULT_WEAPON)
local currentFov = stats.HIP_FOV
local targetFov = stats.HIP_FOV
local recoilRotation = Vector2.zero

local function applyFpsSettings()
	camera.CameraType = Enum.CameraType.Custom
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
end

player.CharacterAdded:Connect(function()
	task.wait(0.1)
	applyFpsSettings()
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		camera.CameraSubject = humanoid
	end
end)

if player.Character then
	applyFpsSettings()
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		GunState.isAiming = true
		targetFov = stats.ADS_FOV
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		GunState.isAiming = false
		targetFov = stats.HIP_FOV
	end
end)

function GunState.applyRecoil(pitch: number, yaw: number)
	recoilRotation += Vector2.new(pitch, yaw)
end

GunState.OnLocalFire.Event:Connect(function()
	local stats = WeaponConfig.get(WeaponConfig.DEFAULT_WEAPON)
	GunState.applyRecoil(stats.RECOIL_PITCH, stats.RECOIL_YAW * (math.random() - 0.5))
end)

RunService.RenderStepped:Connect(function(dt)
	if not camera then
		return
	end

	currentFov += (targetFov - currentFov) * math.min(dt * 12, 1)
	camera.FieldOfView = currentFov

	recoilRotation = recoilRotation:Lerp(Vector2.zero, math.min(dt * 8, 1))
	local baseCFrame = camera.CFrame
	camera.CFrame = baseCFrame * CFrame.Angles(-recoilRotation.X, recoilRotation.Y, 0)

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		GunState.isMoving = humanoid.MoveDirection.Magnitude > 0.1
		if player:GetAttribute("CanMove") == false then
			humanoid.WalkSpeed = 0
		elseif player:GetAttribute("CanMove") ~= false then
			humanoid.WalkSpeed = 16
		end
	end
end)

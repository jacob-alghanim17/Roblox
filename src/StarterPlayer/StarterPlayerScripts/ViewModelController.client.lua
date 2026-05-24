-- ViewModelController.client.lua
-- WHAT: Draws a gun model on the camera with sway and recoil springs.
-- LEARNING: Viewmodels are cloned models parented to Camera — only you see them.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Spring = require(ReplicatedStorage.Modules.Spring)
local GunState = require(ReplicatedStorage.Modules.GunState)
local WeaponConfig = require(ReplicatedStorage.Modules.WeaponConfig)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local viewModel: Model? = nil
local swaySpring = Spring.new(Vector3.zero, 0.8, 14)
local recoilSpring = Spring.new(Vector3.zero, 0.55, 18)

local function buildFallbackViewModel(): Model
	local model = Instance.new("Model")
	model.Name = "FallbackRifle"

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.35, 0.35, 1.4)
	handle.Color = Color3.fromRGB(45, 45, 50)
	handle.Material = Enum.Material.Metal
	handle.CanCollide = false
	handle.Anchored = true
	handle.Parent = model

	local barrel = Instance.new("Part")
	barrel.Name = "Barrel"
	barrel.Size = Vector3.new(0.2, 0.2, 0.8)
	barrel.Color = Color3.fromRGB(25, 25, 28)
	barrel.Material = Enum.Material.Metal
	barrel.CanCollide = false
	barrel.Anchored = true
	barrel.CFrame = handle.CFrame * CFrame.new(0, 0.05, -1.1)
	barrel.Parent = model

	model.PrimaryPart = handle
	return model
end

local function getViewModelTemplate(): Model
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local viewModels = assets and assets:FindFirstChild("ViewModels")
	local rifle = viewModels and viewModels:FindFirstChild("Rifle")
	if rifle and rifle:IsA("Model") then
		return rifle
	end
	return buildFallbackViewModel()
end

local function attachViewModel()
	if viewModel then
		viewModel:Destroy()
	end

	local template = getViewModelTemplate()
	viewModel = template:Clone()
	viewModel.Name = "ViewModel"

	for _, part in viewModel:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.Anchored = true
			part.CastShadow = false
		end
	end

	viewModel.Parent = camera
end

player.CharacterAdded:Connect(function()
	task.wait(0.2)
	attachViewModel()
end)

if player.Character then
	attachViewModel()
end

local lastMouse = UserInputService:GetMouseDelta()

RunService.RenderStepped:Connect(function(dt)
	if not viewModel or not viewModel.PrimaryPart then
		return
	end

	local mouseDelta = UserInputService:GetMouseDelta()
	local swayTarget = Vector3.new(-mouseDelta.Y * 0.002, -mouseDelta.X * 0.002, 0)
	swaySpring:setTarget(swayTarget)
	recoilSpring:setTarget(Vector3.zero)

	local swayOffset = swaySpring:update(dt)
	local recoilOffset = recoilSpring:update(dt)

	local hipOffset = CFrame.new(0.65, -0.55, -1.2)
	local adsOffset = CFrame.new(0, -0.45, -0.85)
	local baseOffset = if GunState.isAiming then adsOffset else hipOffset

	local bob = 0
	if GunState.isMoving and not GunState.isAiming then
		bob = math.sin(os.clock() * 12) * 0.03
	end

	viewModel:PivotTo(
		camera.CFrame
			* baseOffset
			* CFrame.new(0, bob, 0)
			* CFrame.new(swayOffset + recoilOffset)
	)
end)

local stats = WeaponConfig.get(WeaponConfig.DEFAULT_WEAPON)

GunState.OnLocalFire.Event:Connect(function()
	recoilSpring:impulse(Vector3.new(stats.RECOIL_PITCH * 8, stats.RECOIL_YAW * 8, 0))
end)

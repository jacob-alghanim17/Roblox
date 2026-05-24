-- init.client.lua (HUD)
-- WHAT: Builds the RIVALS-style HUD — crosshair, health, ammo, kill feed.
-- LEARNING: LocalScripts in StarterGui run on every player and create ScreenGui UI.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local HUDController = require(ReplicatedStorage.Modules.HUDController)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RivalsHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

-- Crosshair (center dot + lines)
local crosshair = Instance.new("Frame")
crosshair.Name = "Crosshair"
crosshair.Size = UDim2.fromOffset(24, 24)
crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair.Position = UDim2.fromScale(0.5, 0.5)
crosshair.BackgroundTransparency = 1
crosshair.Parent = screenGui

local function makeCrosshairLine(name: string, size: UDim2, position: UDim2)
	local line = Instance.new("Frame")
	line.Name = name
	line.Size = size
	line.Position = position
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	line.BorderSizePixel = 0
	line.Parent = crosshair
	return line
end

local crosshairDot = Instance.new("Frame")
crosshairDot.Name = "Dot"
crosshairDot.Size = UDim2.fromOffset(4, 4)
crosshairDot.AnchorPoint = Vector2.new(0.5, 0.5)
crosshairDot.Position = UDim2.fromScale(0.5, 0.5)
crosshairDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
crosshairDot.BorderSizePixel = 0
crosshairDot.Parent = crosshair

local crosshairTop = makeCrosshairLine("Top", UDim2.fromOffset(2, 8), UDim2.new(0.5, 0, 0.5, -10))
local crosshairBottom = makeCrosshairLine("Bottom", UDim2.fromOffset(2, 8), UDim2.new(0.5, 0, 0.5, 10))
local crosshairLeft = makeCrosshairLine("Left", UDim2.fromOffset(8, 2), UDim2.new(0.5, -10, 0.5, 0))
local crosshairRight = makeCrosshairLine("Right", UDim2.fromOffset(8, 2), UDim2.new(0.5, 10, 0.5, 0))

-- Health bar (bottom-left)
local healthBarBg, healthFill = HUDController.makeBar({
	Name = "HealthBar",
	Parent = screenGui,
	Size = UDim2.fromOffset(220, 18),
	Position = UDim2.new(0, 24, 1, -48),
	BackgroundColor = Color3.fromRGB(25, 25, 30),
	FillColor = Color3.fromRGB(90, 220, 130),
})

local healthText = HUDController.makeLabel({
	Name = "HealthText",
	Parent = healthBarBg,
	Size = UDim2.fromScale(1, 1),
	Position = UDim2.fromOffset(8, 0),
	Text = "100",
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
})

-- Ammo counter (bottom-right)
local ammoLabel = HUDController.makeLabel({
	Name = "AmmoLabel",
	Parent = screenGui,
	Size = UDim2.fromOffset(160, 40),
	Position = UDim2.new(1, -184, 1, -56),
	Text = "30 / 90",
	TextSize = 28,
	TextXAlignment = Enum.TextXAlignment.Right,
})

-- Kill feed (top-right)
local killFeedFrame = Instance.new("Frame")
killFeedFrame.Name = "KillFeed"
killFeedFrame.Size = UDim2.fromOffset(280, 200)
killFeedFrame.Position = UDim2.new(1, -300, 0, 16)
killFeedFrame.BackgroundTransparency = 1
killFeedFrame.Parent = screenGui

local feedLayout = Instance.new("UIListLayout")
feedLayout.Padding = UDim.new(0, 4)
feedLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
feedLayout.SortOrder = Enum.SortOrder.LayoutOrder
feedLayout.Parent = killFeedFrame

-- Center countdown / round banner
local banner = Instance.new("TextLabel")
banner.Name = "Banner"
banner.Size = UDim2.fromOffset(400, 48)
banner.AnchorPoint = Vector2.new(0.5, 0)
banner.Position = UDim2.new(0.5, 0, 0.08, 0)
banner.BackgroundTransparency = 0.35
banner.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
banner.TextColor3 = Color3.fromRGB(255, 255, 255)
banner.Font = Enum.Font.GothamBold
banner.TextSize = 22
banner.Text = ""
banner.Visible = false
banner.Parent = screenGui

local bannerCorner = Instance.new("UICorner")
bannerCorner.CornerRadius = UDim.new(0, 8)
bannerCorner.Parent = banner

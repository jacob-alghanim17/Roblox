-- HUDListener.client.lua
-- WHAT: Updates HUD elements when health, ammo, kills, and rounds change.
-- LEARNING: LocalScripts listen to RemoteEvents and player attributes to refresh UI.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Remotes = require(ReplicatedStorage.Modules.Remotes)
local GunState = require(ReplicatedStorage.Modules.GunState)
local HUDController = require(ReplicatedStorage.Modules.HUDController)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local hud = playerGui:WaitForChild("RivalsHUD", 10)
if not hud then
	warn("[HUDListener] RivalsHUD not found — make sure HUD/init.client.lua is in StarterGui")
	return
end

local crosshair = hud:WaitForChild("Crosshair") :: Frame
local healthFill = hud.HealthBar.Fill :: Frame
local healthText = hud.HealthBar.HealthText :: TextLabel
local ammoLabel = hud.AmmoLabel :: TextLabel
local killFeedFrame = hud.KillFeed :: Frame
local banner = hud.Banner :: TextLabel

local playerAmmoUpdate = Remotes.getEvent(Remotes.EventNames.PlayerAmmoUpdate)
local killFeed = Remotes.getEvent(Remotes.EventNames.KillFeed)
local roundStarted = Remotes.getEvent(Remotes.EventNames.RoundStarted)
local roundEnded = Remotes.getEvent(Remotes.EventNames.RoundEnded)
local roundCountdown = Remotes.getEvent(Remotes.EventNames.RoundCountdown)
local playerDamaged = Remotes.getEvent(Remotes.EventNames.PlayerDamaged)

local displayedHealth = 100
local targetHealth = 100

local function updateAmmo(mag: number, reserve: number)
	ammoLabel.Text = string.format("%d / %d", mag, reserve)
end

local function updateHealthDisplay()
	healthFill.Size = UDim2.fromScale(math.clamp(displayedHealth / 100, 0, 1), 1)
	healthText.Text = tostring(math.floor(displayedHealth))
end

local function flashHealthBar()
	local tween = TweenService:Create(healthFill, TweenInfo.new(0.15), {
		BackgroundColor3 = Color3.fromRGB(240, 70, 70),
	})
	tween:Play()
	tween.Completed:Connect(function()
		TweenService:Create(healthFill, TweenInfo.new(0.25), {
			BackgroundColor3 = Color3.fromRGB(90, 220, 130),
		}):Play()
	end)
end

local function bindCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	targetHealth = humanoid.Health
	displayedHealth = humanoid.Health
	updateHealthDisplay()

	humanoid.HealthChanged:Connect(function(newHealth)
		if newHealth < targetHealth then
			flashHealthBar()
		end
		targetHealth = newHealth
	end)
end

player.CharacterAdded:Connect(bindCharacter)
if player.Character then
	bindCharacter(player.Character)
end

RunService.RenderStepped:Connect(function(dt)
	displayedHealth = HUDController.lerp(displayedHealth, targetHealth, math.min(dt * 8, 1))
	updateHealthDisplay()

	local spread = if GunState.isMoving then 10 elseif GunState.isAiming then 4 else 7
	crosshair.Top.Position = UDim2.new(0.5, 0, 0.5, -spread)
	crosshair.Bottom.Position = UDim2.new(0.5, 0, 0.5, spread)
	crosshair.Left.Position = UDim2.new(0.5, -spread, 0.5, 0)
	crosshair.Right.Position = UDim2.new(0.5, spread, 0.5, 0)
end)

playerAmmoUpdate.OnClientEvent:Connect(updateAmmo)
updateAmmo(player:GetAttribute("MagAmmo") or 30, player:GetAttribute("ReserveAmmo") or 90)

player:GetAttributeChangedSignal("MagAmmo"):Connect(function()
	updateAmmo(player:GetAttribute("MagAmmo") or 0, player:GetAttribute("ReserveAmmo") or 0)
end)

playerDamaged.OnClientEvent:Connect(function(humanoid: Humanoid)
	if player.Character and humanoid.Parent == player.Character then
		flashHealthBar()
	end
end)

killFeed.OnClientEvent:Connect(function(killerName: string, victimName: string)
	local entry = HUDController.makeLabel({
		Name = "FeedEntry",
		Parent = killFeedFrame,
		Size = UDim2.fromOffset(260, 22),
		Text = killerName .. "  eliminated  " .. victimName,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Right,
		BackgroundTransparency = 0.4,
	})

	entry.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	entry.TextColor3 = Color3.fromRGB(230, 230, 235)

	task.delay(4, function()
		entry:Destroy()
	end)
end)

local function showBanner(text: string, duration: number)
	banner.Text = text
	banner.Visible = true
	task.delay(duration, function()
		banner.Visible = false
	end)
end

roundCountdown.OnClientEvent:Connect(function(seconds: number)
	showBanner(tostring(seconds), 0.9)
end)

roundStarted.OnClientEvent:Connect(function(roundNumber: number)
	showBanner("Round " .. tostring(roundNumber), 1.5)
end)

roundEnded.OnClientEvent:Connect(function(winnerTeam: string?, _roundNumber: number)
	if winnerTeam then
		showBanner(winnerTeam .. " wins the round!", 2.5)
	else
		showBanner("Round draw", 2)
	end
end)

-- SpectateCameraController.client.lua
-- WHAT: When you die in a round, the camera follows a living teammate or enemy.
-- LEARNING: Camera.CameraSubject can follow another player's Humanoid while spectating.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local Remotes = require(ReplicatedStorage.Modules.Remotes)

local playerEliminated = Remotes.getEvent(Remotes.EventNames.PlayerEliminated)

local isSpectating = false
local spectateTarget: Player? = nil

local function findSpectateTarget(): Player?
	local myTeam = player:GetAttribute("Team")

	for _, other in Players:GetPlayers() do
		if other == player then
			continue
		end
		if not other.Character then
			continue
		end
		local humanoid = other.Character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			continue
		end

		if myTeam and other:GetAttribute("Team") == myTeam then
			return other
		end
	end

	for _, other in Players:GetPlayers() do
		if other ~= player and other.Character then
			local humanoid = other.Character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				return other
			end
		end
	end

	return nil
end

local function startSpectate()
	isSpectating = true
	spectateTarget = findSpectateTarget()

	if spectateTarget and spectateTarget.Character then
		local humanoid = spectateTarget.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			camera.CameraSubject = humanoid
			camera.CameraType = Enum.CameraType.Custom
		end
	else
		camera.CameraType = Enum.CameraType.Scriptable
	end
end

local function stopSpectate()
	isSpectating = false
	spectateTarget = nil

	if player.Character then
		local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			camera.CameraSubject = humanoid
			camera.CameraType = Enum.CameraType.Custom
		end
	end
end

playerEliminated.OnClientEvent:Connect(function(_killer, victim)
	if victim == player then
		startSpectate()
	elseif isSpectating and spectateTarget == victim then
		spectateTarget = findSpectateTarget()
		if spectateTarget and spectateTarget.Character then
			local humanoid = spectateTarget.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				camera.CameraSubject = humanoid
			end
		end
	end
end)

player.CharacterAdded:Connect(function()
	stopSpectate()
end)

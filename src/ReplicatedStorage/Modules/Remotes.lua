-- Remotes.lua
-- WHAT: Lists every RemoteEvent/RemoteFunction name and helps scripts find them.
-- LEARNING: One place for remote names prevents typos like "FireWeapon" vs "Fire_Weapon".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

Remotes.FOLDER_NAME = "Remotes"

-- All remote event names used by the game
Remotes.EventNames = {
	FireWeapon = "FireWeapon",
	BulletImpact = "BulletImpact",
	PlayerDamaged = "PlayerDamaged",
	PlayerEliminated = "PlayerEliminated",
	PlayerAmmoUpdate = "PlayerAmmoUpdate",
	RoundStarted = "RoundStarted",
	RoundEnded = "RoundEnded",
	RoundCountdown = "RoundCountdown",
	MatchStarted = "MatchStarted",
	MatchEnded = "MatchEnded",
	UpdateLeaderStats = "UpdateLeaderStats",
	RespawnNotify = "RespawnNotify",
	KillFeed = "KillFeed",
}

Remotes.FunctionNames = {
	RequestRespawn = "RequestRespawn",
	JoinMatchmaking = "JoinMatchmaking",
	ReloadWeapon = "ReloadWeapon",
}

local function getFolder(): Folder
	local folder = ReplicatedStorage:FindFirstChild(Remotes.FOLDER_NAME)
	if not folder then
		if RunService:IsServer() then
			folder = Instance.new("Folder")
			folder.Name = Remotes.FOLDER_NAME
			folder.Parent = ReplicatedStorage
		else
			folder = ReplicatedStorage:WaitForChild(Remotes.FOLDER_NAME)
		end
	end
	return folder :: Folder
end

function Remotes.setup()
	assert(RunService:IsServer(), "Remotes.setup() must only run on the server")

	local folder = getFolder()

	for _, name in pairs(Remotes.EventNames) do
		if not folder:FindFirstChild(name) then
			local event = Instance.new("RemoteEvent")
			event.Name = name
			event.Parent = folder
		end
	end

	for _, name in pairs(Remotes.FunctionNames) do
		if not folder:FindFirstChild(name) then
			local fn = Instance.new("RemoteFunction")
			fn.Name = name
			fn.Parent = folder
		end
	end
end

function Remotes.getEvent(name: string): RemoteEvent
	return getFolder():WaitForChild(name) :: RemoteEvent
end

function Remotes.getFunction(name: string): RemoteFunction
	return getFolder():WaitForChild(name) :: RemoteFunction
end

return Remotes

-- SpawnService.lua
-- WHAT: Teleports players to team spawn points in the arena (or fallback spawns).
-- LEARNING: Spawn parts in Workspace are named TeamA / TeamB — code reads their Position.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Modules.GameConfig)

local SpawnService = {}

local teamSpawnIndex = {
	TeamA = 0,
	TeamB = 0,
}

local function getArenaFolder(arenaName: string): Folder?
	local arenas = workspace:FindFirstChild("Arenas")
	if not arenas then
		return nil
	end
	return arenas:FindFirstChild(arenaName) :: Folder?
end

local function getSpawnParts(teamName: string, arenaName: string): { BasePart }
	local arena = getArenaFolder(arenaName)
	if not arena then
		return {}
	end

	local spawnsFolder = arena:FindFirstChild("Spawns")
	if not spawnsFolder then
		return {}
	end

	local teamFolder = spawnsFolder:FindFirstChild(teamName)
	if not teamFolder then
		return {}
	end

	local parts = {}
	for _, child in teamFolder:GetChildren() do
		if child:IsA("BasePart") then
			table.insert(parts, child)
		end
	end
	return parts
end

function SpawnService.getNextSpawnCFrame(teamName: string, arenaName: string?): CFrame
	local arena = arenaName or GameConfig.DEFAULT_ARENA
	local parts = getSpawnParts(teamName, arena)

	if #parts > 0 then
		teamSpawnIndex[teamName] = (teamSpawnIndex[teamName] or 0) + 1
		local index = ((teamSpawnIndex[teamName] - 1) % #parts) + 1
		return parts[index].CFrame + Vector3.new(0, 3, 0)
	end

	-- Fallback if arena is not built yet in Studio
	local offset = teamName == "TeamA" and Vector3.new(-20, 5, 0) or Vector3.new(20, 5, 0)
	return CFrame.new(GameConfig.LOBBY_SPAWN + offset)
end

function SpawnService.teleportPlayer(player: Player, teamName: string, arenaName: string?)
	local character = player.Character
	if not character then
		player:LoadCharacter()
		character = player.CharacterAdded:Wait()
	end

	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.CFrame = SpawnService.getNextSpawnCFrame(teamName, arenaName)
	end
end

function SpawnService.teleportToLobby(player: Player)
	local character = player.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.CFrame = CFrame.new(GameConfig.LOBBY_SPAWN)
	end
end

function SpawnService.resetSpawnCounters()
	teamSpawnIndex.TeamA = 0
	teamSpawnIndex.TeamB = 0
end

return SpawnService

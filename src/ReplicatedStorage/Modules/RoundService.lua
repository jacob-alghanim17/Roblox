-- RoundService.lua
-- WHAT: Runs arena rounds for 1v1/2v2 — countdown, team wins, match end.
-- LEARNING: workspace attributes (RoundActive, CanShoot) gate gameplay for all scripts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Modules.GameConfig)
local GunService = require(ReplicatedStorage.Modules.GunService)
local MatchService = require(ReplicatedStorage.Modules.MatchService)
local SpawnService = require(ReplicatedStorage.Modules.SpawnService)
local Remotes = require(ReplicatedStorage.Modules.Remotes)

local RoundService = {}

local roundStarted: RemoteEvent
local roundEnded: RemoteEvent
local roundCountdown: RemoteEvent

local function isPlayerAlive(player: Player): boolean
	local character = player.Character
	if not character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function getAliveTeamPlayers(match, teamName: string): { Player }
	local alive = {}
	for _, player in match.teams[teamName] do
		if isPlayerAlive(player) then
			table.insert(alive, player)
		end
	end
	return alive
end

local function resetPlayersForRound(match)
	for _, player in match.players do
		player:SetAttribute("CanShoot", false)
		player:SetAttribute("CanMove", false)

		if not player.Character or not player.Character.Parent then
			player:LoadCharacter()
		end

		local character = player.Character or player.CharacterAdded:Wait()
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = humanoid.MaxHealth
		end

		local teamName = player:GetAttribute("Team") or "TeamA"
		SpawnService.teleportPlayer(player, teamName, match.arenaName)
		GunService.resetAmmo(player)
	end
end

local function setRoundPermissions(match, canAct: boolean)
	workspace:SetAttribute("RoundActive", canAct)
	for _, player in match.players do
		player:SetAttribute("CanShoot", canAct)
		player:SetAttribute("CanMove", canAct)

		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.WalkSpeed = if canAct then 16 else 0
			end
		end
	end
end

local function runCountdown(match, roundNumber: number)
	for i = GameConfig.ROUND_COUNTDOWN, 1, -1 do
		roundCountdown:FireAllClients(i)
		task.wait(1)
	end
	roundStarted:FireAllClients(roundNumber)
	setRoundPermissions(match, true)
end

local function determineRoundWinner(match): string?
	local aliveA = getAliveTeamPlayers(match, "TeamA")
	local aliveB = getAliveTeamPlayers(match, "TeamB")

	if #aliveA > 0 and #aliveB == 0 then
		return "TeamA"
	end
	if #aliveB > 0 and #aliveA == 0 then
		return "TeamB"
	end

	local hpA, hpB = 0, 0
	for _, player in match.teams.TeamA do
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hpA += hum.Health
		end
	end
	for _, player in match.teams.TeamB do
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hpB += hum.Health
		end
	end

	if hpA == hpB then
		return nil
	end
	return if hpA > hpB then "TeamA" else "TeamB"
end

function RoundService.runRound(match, roundNumber: number): string?
	setRoundPermissions(match, false)
	SpawnService.resetSpawnCounters()
	resetPlayersForRound(match)
	runCountdown(match, roundNumber)

	local startTime = os.clock()
	while os.clock() - startTime < GameConfig.ROUND_TIME do
		local aliveA = getAliveTeamPlayers(match, "TeamA")
		local aliveB = getAliveTeamPlayers(match, "TeamB")

		if #aliveA == 0 or #aliveB == 0 then
			break
		end

		task.wait(0.25)
	end

	setRoundPermissions(match, false)
	local winnerTeam = determineRoundWinner(match)
	roundEnded:FireAllClients(winnerTeam, roundNumber)
	return winnerTeam
end

function RoundService.runMatchLoop()
	task.spawn(function()
		while true do
			local match = MatchService.getActiveMatch()
			if not match or not match.active then
				task.wait(0.5)
				continue
			end

			match.teamScores = { TeamA = 0, TeamB = 0 }
			local roundNumber = 0
			local matchWinner: string? = nil

			while match.active do
				roundNumber += 1
				local roundWinner = RoundService.runRound(match, roundNumber)

				if roundWinner then
					match.teamScores[roundWinner] += 1

					for _, player in match.teams[roundWinner] do
						local leaderstats = player:FindFirstChild("leaderstats")
						local wins = leaderstats and leaderstats:FindFirstChild("Wins")
						if wins and wins:IsA("IntValue") then
							wins.Value += 1
						end
					end

					if match.teamScores[roundWinner] >= GameConfig.ROUNDS_TO_WIN then
						matchWinner = roundWinner
						break
					end
				end

				task.wait(GameConfig.ROUND_COOLDOWN)
			end

			MatchService.endMatch(matchWinner)

			for _, player in Players:GetPlayers() do
				SpawnService.teleportToLobby(player)
			end

			task.wait(2)
		end
	end)
end

function RoundService.init()
	roundStarted = Remotes.getEvent(Remotes.EventNames.RoundStarted)
	roundEnded = Remotes.getEvent(Remotes.EventNames.RoundEnded)
	roundCountdown = Remotes.getEvent(Remotes.EventNames.RoundCountdown)
	RoundService.runMatchLoop()
end

return RoundService

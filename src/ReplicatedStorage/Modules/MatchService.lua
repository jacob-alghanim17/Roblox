-- MatchService.lua
-- WHAT: Queues players and starts 1v1 or 2v2 matches with team assignment.
-- LEARNING: RemoteFunctions let the client ask the server a question and get an answer back.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Modules.GameConfig)
local Remotes = require(ReplicatedStorage.Modules.Remotes)

local MatchService = {}

export type Match = {
	id: string,
	mode: string,
	players: { Player },
	teams: { [string]: { Player } },
	arenaName: string,
	teamScores: { [string]: number },
	active: boolean,
}

local queue: { Player } = {}
local activeMatch: Match? = nil

local joinMatchmaking: RemoteFunction
local matchStarted: RemoteEvent
local matchEnded: RemoteEvent

local function getRequiredPlayers(mode: string): number
	return GameConfig.MATCH_MODES[mode] or GameConfig.MATCH_MODES.OneVOne
end

local function assignTeams(players: { Player }): { [string]: { Player } }
	local teams = { TeamA = {}, TeamB = {} }
	for index, player in players do
		if index % 2 == 1 then
			table.insert(teams.TeamA, player)
			player:SetAttribute("Team", "TeamA")
		else
			table.insert(teams.TeamB, player)
			player:SetAttribute("Team", "TeamB")
		end
	end
	return teams
end

function MatchService.getActiveMatch(): Match?
	return activeMatch
end

function MatchService.isMatchActive(): boolean
	return activeMatch ~= nil and activeMatch.active
end

function MatchService.endMatch(winnerTeam: string?)
	if not activeMatch then
		return
	end

	local formerPlayers = activeMatch.players
	activeMatch.active = false
	matchEnded:FireAllClients(winnerTeam)

	for _, player in formerPlayers do
		player:SetAttribute("InMatch", false)
		player:SetAttribute("CanShoot", false)
		player:SetAttribute("CanMove", true)
	end

	activeMatch = nil
	queue = {}

	task.delay(3, function()
		for _, player in formerPlayers do
			if player.Parent then
				enqueuePlayer(player, GameConfig.DEFAULT_MATCH_MODE)
			end
		end
	end)
end

function MatchService.tryStartMatch(mode: string?): Match?
	if activeMatch and activeMatch.active then
		return activeMatch
	end

	local matchMode = mode or GameConfig.DEFAULT_MATCH_MODE
	local needed = getRequiredPlayers(matchMode)

	if #queue < needed then
		return nil
	end

	local matchPlayers = {}
	for _ = 1, needed do
		table.insert(matchPlayers, table.remove(queue, 1))
	end

	local match: Match = {
		id = "match-" .. tostring(math.floor(os.clock() * 1000)),
		mode = matchMode,
		players = matchPlayers,
		teams = assignTeams(matchPlayers),
		arenaName = GameConfig.DEFAULT_ARENA,
		teamScores = { TeamA = 0, TeamB = 0 },
		active = true,
	}

	activeMatch = match

	for _, player in matchPlayers do
		player:SetAttribute("InMatch", true)
		player:SetAttribute("MatchId", match.id)
	end

	matchStarted:FireAllClients(match.id, matchMode)
	return match
end

local function enqueuePlayer(player: Player, mode: string?)
	if activeMatch and activeMatch.active then
		return
	end
	if table.find(queue, player) then
		return
	end
	table.insert(queue, player)
	MatchService.tryStartMatch(mode or GameConfig.DEFAULT_MATCH_MODE)
end

function MatchService.init()
	joinMatchmaking = Remotes.getFunction(Remotes.FunctionNames.JoinMatchmaking)
	matchStarted = Remotes.getEvent(Remotes.EventNames.MatchStarted)
	matchEnded = Remotes.getEvent(Remotes.EventNames.MatchEnded)

	joinMatchmaking.OnServerInvoke = function(player, requestedMode: string?)
		if activeMatch and activeMatch.active then
			return {
				status = "in_match",
				matchId = activeMatch.id,
				playerCount = #activeMatch.players,
			}
		end

		enqueuePlayer(player, requestedMode)
		local mode = requestedMode or GameConfig.DEFAULT_MATCH_MODE
		local match = MatchService.getActiveMatch()

		return {
			status = if match and match.active then "started" else "queued",
			matchId = match and match.id or nil,
			playerCount = #queue + (match and #match.players or 0),
			queued = #queue,
			needed = getRequiredPlayers(mode),
		}
	end

	Players.PlayerAdded:Connect(function(player)
		task.delay(3, function()
			if player.Parent then
				enqueuePlayer(player, GameConfig.DEFAULT_MATCH_MODE)
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		local queueIndex = table.find(queue, player)
		if queueIndex then
			table.remove(queue, queueIndex)
		end

		if activeMatch then
			for _, matchPlayer in activeMatch.players do
				if matchPlayer == player then
					MatchService.endMatch(nil)
					break
				end
			end
		end
	end)
end

return MatchService

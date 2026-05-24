-- LeaderStatsManager.server.lua
-- WHAT: Creates Kills / Deaths / Wins leaderstats for every player.
-- LEARNING: leaderstats is a special Folder Roblox shows on the player list.

local Players = game:GetService("Players")

local function setupLeaderstats(player: Player)
	if player:FindFirstChild("leaderstats") then
		return
	end

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player

	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = 0
	kills.Parent = stats

	local deaths = Instance.new("IntValue")
	deaths.Name = "Deaths"
	deaths.Value = 0
	deaths.Parent = stats

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = 0
	wins.Parent = stats
end

Players.PlayerAdded:Connect(setupLeaderstats)

for _, player in Players:GetPlayers() do
	setupLeaderstats(player)
end

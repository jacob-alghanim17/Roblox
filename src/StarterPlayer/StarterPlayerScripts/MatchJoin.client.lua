-- MatchJoin.client.lua
-- WHAT: Auto-joins the matchmaking queue when you spawn (for easy testing).
-- LEARNING: RemoteFunction:InvokeServer() asks the server to add you to the queue.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Modules.Remotes)
local GameConfig = require(ReplicatedStorage.Modules.GameConfig)

local joinMatchmaking = Remotes.getFunction(Remotes.FunctionNames.JoinMatchmaking)

task.wait(2)
local result = joinMatchmaking:InvokeServer(GameConfig.DEFAULT_MATCH_MODE)
print("[MatchJoin] Queue status:", result.status, "needed:", result.needed, "queued:", result.queued)

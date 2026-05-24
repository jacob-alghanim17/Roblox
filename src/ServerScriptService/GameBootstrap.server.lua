-- GameBootstrap.server.lua
-- WHAT: Starts all server systems in the correct order (remotes first, then gameplay).
-- LEARNING: Script run order is not guaranteed — one bootstrap script avoids race bugs.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Modules.Remotes)
local GunService = require(ReplicatedStorage.Modules.GunService)
local MatchService = require(ReplicatedStorage.Modules.MatchService)
local RoundService = require(ReplicatedStorage.Modules.RoundService)

Remotes.setup()
GunService.init()
MatchService.init()
RoundService.init()

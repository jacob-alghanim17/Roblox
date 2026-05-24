-- GameConfig.lua
-- WHAT: Central place for game constants and tunable values.
-- LEARNING: ModuleScripts return one table other scripts can require() and read.

local GameConfig = {}

-- Match modes: how many players each mode needs
GameConfig.MATCH_MODES = {
	OneVOne = 2,
	TwoVTwo = 4,
}

-- Default mode when players queue ("OneVOne" or "TwoVTwo")
GameConfig.DEFAULT_MATCH_MODE = "OneVOne"

-- Duration of a single round (seconds)
GameConfig.ROUND_TIME = 90

-- Round wins needed to win the whole match
GameConfig.ROUNDS_TO_WIN = 5

-- Delay before next round starts
GameConfig.ROUND_COOLDOWN = 5

-- Countdown before players can move/shoot at round start
GameConfig.ROUND_COUNTDOWN = 3

-- Lobby spawn when not in a match
GameConfig.LOBBY_SPAWN = Vector3.new(0, 5, 0)

-- Arena name inside Workspace.Arenas (build this in Studio)
GameConfig.DEFAULT_ARENA = "Arena1"

-- Legacy aliases kept for older scripts
GameConfig.MIN_PLAYERS = GameConfig.MATCH_MODES.OneVOne
GameConfig.MAX_PLAYERS = GameConfig.MATCH_MODES.TwoVTwo
GameConfig.RESPAWN_DELAY = 3

return GameConfig

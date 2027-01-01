extends Node

# --------------------
# GLOBAL STATS
# --------------------
var difficulty = 2
var can_pause = false
var world: int = 1	# implement different worlds later
var level: int = 0
var secret_letter = ""
var secret_letters = ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"]

var bee_good_diff
var demo_time
var fruits = [0, 0]	# [apples, melons]
var temp_fruits = [0, 0]
var total_deaths = 0
var deaths = {
	# Natural Fields
	"spikes": 0,
	"snails": 0,
	"patrol_wood": 0,
	"mushrooms": 0,
	"trunks": 0,
	"plants": 0,
	"bees": 0,
	"bossbee": 0,
	# Wintery Fields
	"frostshrooms": 0,
	"snowballers": 0,
}
var last_secret_letters = {1: "D", 13: "A"}

# --------------------
# VOICELINE FACTORS
# --------------------
var level_deaths = 0
var levels_with_many_deaths = 0
var flawless_levels = 0
var switched_to_hard = 0
var switched_to_extreme = 0
var deaths_since_change = 0
var disagreed_diff_changes = 0
var quick_diff_changes = 0
var normal_diff_changes = 0

var difficulty_changed = false	# if chosen by player
var domainus_diff_changed = false	# if done by Domainus/Adaptive Difficulty

# --------------------
# GLOBAL SETTINGS
# --------------------
var player_moved = false
var speedrun_timer_on = false
var speedrun_timer_running = false
var speedrun_off_time = 0
var training = false
var adaptive_dfficulty = true
var voicelines_activated = true
var sensitivity_multi = 1

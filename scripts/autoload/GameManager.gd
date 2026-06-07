extends Node

## ============================================================
## GameManager.gd  —  NetWars
## Global singleton: player progress, scene routing, save/load
## ============================================================

signal level_completed(level_id: int)
signal game_over_signal()

# ---- Player persistent data ----
var player_data: Dictionary = {
	"max_health": 50,
	"current_health": 50,
	"completed_levels": [],
	"unlocked_levels": [1],
	"score": 0,
	"current_level": 1,
	"player_name": "Defender"
}

# ---- Transient battle state (not saved) ----
var current_level_data: Dictionary = {}
var last_battle_won: bool = true

func _ready() -> void:
	load_game()

# ------------------------------------------------------------------ #
#  Scene routing
# ------------------------------------------------------------------ #
func go_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func go_to_level_select() -> void:
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func start_level(level_id: int) -> void:
	player_data["current_level"] = level_id
	player_data["current_health"] = player_data["max_health"]   # full health each level
	current_level_data = LevelDatabase.get_level(level_id)
	get_tree().change_scene_to_file("res://scenes/Story.tscn")

func go_to_battle() -> void:
	get_tree().change_scene_to_file("res://scenes/Battle.tscn")

# ------------------------------------------------------------------ #
#  Level completion / defeat
# ------------------------------------------------------------------ #
func complete_level(level_id: int, remaining_health: int, correct_cards: int) -> void:
	last_battle_won = true
	player_data["current_health"] = remaining_health

	if level_id not in player_data["completed_levels"]:
		player_data["completed_levels"].append(level_id)

	var next_id = level_id + 1
	if next_id <= LevelDatabase.TOTAL_LEVELS and next_id not in player_data["unlocked_levels"]:
		player_data["unlocked_levels"].append(next_id)

	player_data["score"] += remaining_health * 10 + correct_cards * 15
	level_completed.emit(level_id)
	save_game()
	get_tree().change_scene_to_file("res://scenes/Victory.tscn")

func trigger_game_over() -> void:
	last_battle_won = false
	game_over_signal.emit()
	get_tree().change_scene_to_file("res://scenes/Victory.tscn")

# ------------------------------------------------------------------ #
#  Helpers
# ------------------------------------------------------------------ #
func is_level_completed(level_id: int) -> bool:
	return level_id in player_data["completed_levels"]

func is_level_unlocked(level_id: int) -> bool:
	return level_id in player_data["unlocked_levels"]

# ------------------------------------------------------------------ #
#  Save / Load
# ------------------------------------------------------------------ #
func save_game() -> void:
	var f = FileAccess.open("user://netwars_save.dat", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(player_data))
		f.close()

func load_game() -> void:
	if not FileAccess.file_exists("user://netwars_save.dat"):
		return
	var f = FileAccess.open("user://netwars_save.dat", FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		for key in parsed:
			player_data[key] = parsed[key]

func reset_progress() -> void:
	player_data = {
		"max_health": 50,
		"current_health": 50,
		"completed_levels": [],
		"unlocked_levels": [1],
		"score": 0,
		"current_level": 1,
		"player_name": "Defender"
	}
	save_game()

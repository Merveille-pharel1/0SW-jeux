extends Node

const SAVE_PATH := "user://performances.json"
const SETTINGS_PATH := "user://settings.cfg"

var active := false
var elapsed_time: float = 0.0
var enemies_killed: int = 0
var bosses_killed: int = 0
var difficulty: String = "Normal"

var last_result: Dictionary = {}
var history: Array = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_history()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if active:
		elapsed_time += delta


func start_run() -> void:
	elapsed_time = 0.0
	enemies_killed = 0
	bosses_killed = 0
	last_result = {}

	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)

	difficulty = String(config.get_value("game", "difficulty", "Normal"))

	if difficulty not in ["Easy", "Normal", "Difficult"]:
		difficulty = "Normal"

	active = true


func register_kill(is_boss: bool = false) -> void:
	if not active:
		return

	if is_boss:
		bosses_killed += 1
	else:
		enemies_killed += 1 


func finish_run(won: bool, health: int, max_health: int) -> void:
	if not active: 
		return
	
	active = false

	var health_percent := 0.0
	if max_health > 0:
		health_percent = clampf((float(health) / max_health * 100), 0.0, 100.0)

	last_result = {
		"won": won,
		"difficulty": difficulty,
		"time": elapsed_time,
		"enemies": enemies_killed,
		"bosses": bosses_killed,
		"health_percent": health_percent,
		"date": Time.get_datetime_string_from_system()
	}

	print(last_result)

	history.append(last_result.duplicate(true))
	save_history()


func filter(entry: Variant) -> bool:
	if not entry is Dictionary:
		return false

	return entry.has_all(["won", "difficulty", "time","enemies", "bosses", "health_percent", "date"])


func load_history() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return

	var data: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if data is Array:
		history = data.filter(filter)


func save_history() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file == null:
		push_warning("Impossible de sauvegarder les performances.")
		return

	file.store_string(JSON.stringify(history, "\t"))
	file.close()


func get_leaderboard(selected_difficulty: String) -> Array:
	var results: Array = []

	for entry: Dictionary in history:
		if entry["won"] and entry["difficulty"] == selected_difficulty:
			results.append(entry)

	results.sort_custom(_is_better)

	return results.slice(0, mini(results.size(), 3))


func _is_better(a: Dictionary, b: Dictionary) -> bool:
	if a["time"] == b["time"]:
		return a["health_percent"] > b["health_percent"]

	return a["time"] < b["time"]


func format_time(seconds: float) -> String:
	var total := int(seconds)
	var hours := floori(total / 3600.0)
	var minutes := floori(total / 60.0) % 60

	return "%02d:%02d:%02d" % [hours, minutes, total % 60]
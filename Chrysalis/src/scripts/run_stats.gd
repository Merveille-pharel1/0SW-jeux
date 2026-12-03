extends Node

const SAVE_PATH := "user://level_performances.cfg"
const SETTINGS_PATH := "user://settings.cfg"

var active := false
var last_result: Dictionary = {}
var _level_id: StringName
var _difficulty := "Normal"
var _elapsed := 0.0
var _enemies := 0
var _bosses := 0

var current_level_path: String = ""
var next_level_path: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _process(delta: float) -> void:
	if active:
		_elapsed += delta


func start_level(level_id: StringName, level_path: String, next_path: String = "") -> void:
	current_level_path = level_path
	next_level_path = next_path

	_level_id = level_id
	_elapsed = 0.0
	_enemies = 0
	_bosses = 0
	last_result = {}

	var config := ConfigFile.new()
	_difficulty = "Normal"
	if config.load(SETTINGS_PATH) == OK:
		var saved := String(config.get_value("game", "difficulty", "Normal"))
		if saved in ["Easy", "Normal", "Difficult"]:
			_difficulty = saved

	active = true


func register_kill(is_boss: bool = false) -> void:
	if not active:
		return
	if is_boss:
		_bosses += 1
	else:
		_enemies += 1


func finish_level(won: bool, health: int, max_health: int) -> bool:
	if not active:
		return false

	active = false
	var health_percent := 0.0
	if max_health > 0:
		health_percent = clampf(float(health) / max_health * 100.0, 0.0, 100.0)

	last_result = {
		"won": won,
		"level_id": String(_level_id),
		"difficulty": _difficulty,
		"time_ms": roundi(_elapsed * 1000.0),
		"enemies": _enemies,
		"bosses": _bosses,
		"health_percent": health_percent,
	}

	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Impossible de lire les performances (%d)." % error)
		return true

	var section := _section(String(_level_id), _difficulty)
	var attempts := _read_attempts(config, section)

	attempts.append(last_result.duplicate())
	config.set_value(section, "attempts", attempts)
	error = config.save(SAVE_PATH)

	if error != OK:
		push_warning("Impossible de sauvegarder les performances (%d)." % error)

	return true


func get_leaderboard(level_id: String, difficulty: String) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return results

	for entry in _read_attempts(config, _section(level_id, difficulty)):
		if entry["won"]:
			results.append(entry)

	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["time_ms"] == b["time_ms"]:
			return a["health_percent"] > b["health_percent"]
		return a["time_ms"] < b["time_ms"]
	)
	if results.size() > 10:
		results.resize(10)
	return results


func _read_attempts(config: ConfigFile, section: String) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var data: Variant = config.get_value(section, "attempts", [])
	if data is Array:
		for entry: Variant in data:
			if entry is Dictionary and entry.get("won") is bool \
					and entry.get("time_ms") is int and (entry.get("health_percent") is float \
					or entry.get("health_percent") is int):
				entries.append(entry)
	return entries


func _section(level_id: String, difficulty: String) -> String:
	return "%s.%s" % [level_id.uri_encode(), difficulty]


func format_time(milliseconds: int) -> String:
	var seconds := floori(milliseconds / 1000.0)
	return "%02d:%02d.%03d" % [floori(seconds / 60.0), seconds % 60, milliseconds % 1000]


# Lecture du chronomètre existant : aucun second compteur dans le HUD.
func get_elapsed_ms() -> int:
	return roundi(_elapsed * 1000.0)
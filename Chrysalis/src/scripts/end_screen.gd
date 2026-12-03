extends Control

@export var victory := false
@export_file("*.tscn") var main_menu_path := "res://scenes/main_menu.tscn"
@export_file("*.tscn") var first_level_path := "res://scenes/forest_level.tscn"

@onready var buttons: BoxContainer = %Buttons
@onready var next_button: Button = %NextLevelButton
@onready var restart_button: Button = %RestartButton
@onready var menu_button: Button = %MainMenuButton
@onready var quit_button: Button = %QuitButton

var _changing_scene := false
var current_level_path: String
var next_level_path: String


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	current_level_path = RunStats.current_level_path
	next_level_path = RunStats.next_level_path

	%Title.text = "VICTOIRE" if victory else "DÉFAITE"
	%Message.text = "Niveau terminé" if victory else "L’aventure de Noé s’arrête ici."
	%Results.visible = victory
	
	next_button.visible = victory

	if next_level_path.is_empty():
		next_button.text = "Recommencer le jeu"
	else:
		next_button.text = "Niveau suivant"

	if victory:
		Audio.play_music(&"VictoryAudio", 0)
		_show_results()
	else:
		Audio.play_music(&"DefeatAudio", 0)
		# La défaite utilise le même groupe de boutons, dans le panneau.
		buttons.reparent(%Content, false)
		buttons.vertical = true
		%Content.alignment = BoxContainer.ALIGNMENT_CENTER

	var destination := first_level_path if next_level_path.is_empty() else next_level_path
	
	next_button.pressed.connect(_change_scene.bind(destination))
	restart_button.pressed.connect(_change_scene.bind(current_level_path))
	menu_button.pressed.connect(_change_scene.bind(main_menu_path))
	quit_button.pressed.connect(_quit)

	var visible_buttons: Array[Button] = []
	for button: Button in [next_button, restart_button, menu_button, quit_button]:
		if button.visible:
			visible_buttons.append(button)
			button.mouse_entered.connect(button.grab_focus)
			button.focus_entered.connect(Audio.play_sfx.bind(&"navigate"))
			button.pressed.connect(Audio.play_sfx.bind(&"click"))

	for index in range(visible_buttons.size()):
		var button := visible_buttons[index]
		var previous := button.get_path_to(visible_buttons[posmod(index - 1, visible_buttons.size())])
		var next := button.get_path_to(visible_buttons[(index + 1) % visible_buttons.size()])

		button.focus_previous = previous
		button.focus_next = next

		if victory:
			button.focus_neighbor_left = previous
			button.focus_neighbor_right = next
		else:
			button.focus_neighbor_top = previous
			button.focus_neighbor_bottom = next

	visible_buttons[0].grab_focus()


func _show_results() -> void:
	var result := RunStats.last_result

	if result.is_empty() or not result.get("won", false):
		%Message.text = "Aucun résultat disponible."
		return

	%Enemies.text = str(result["enemies"])
	%Bosses.text = str(result["bosses"])
	%TimeValue.text = RunStats.format_time(result["time_ms"])
	%Health.text = "%.0f %%" % result["health_percent"]

	var difficulty: String = result["difficulty"]
	var labels := {"Easy": "Facile", "Normal": "Normal", "Difficult": "Difficile"}

	%RecordTitle.text = "Meilleurs temps · %s" % labels.get(difficulty, difficulty)
	var records := RunStats.get_leaderboard(result["level_id"], difficulty)

	if records.is_empty():
		%Leaderboard.text = "Aucun temps enregistré."
		return

	var lines: PackedStringArray = []

	for index in range(records.size()):
		var record := records[index]
		lines.append("%d.  %s   ·   %.0f %% de vie" % [
			index + 1, RunStats.format_time(record["time_ms"]), record["health_percent"]
		])

	%Leaderboard.text = "\n".join(lines)


func _change_scene(path: String) -> void:
	if _changing_scene:
		return

	if path.is_empty():
		%Message.text = "Scène de destination non assignée."
		return

	if get_tree().change_scene_to_file(path) != OK:
		%Message.text = "Impossible de charger la scène."
		return
		
	_changing_scene = true


func _quit() -> void:
	get_tree().quit()

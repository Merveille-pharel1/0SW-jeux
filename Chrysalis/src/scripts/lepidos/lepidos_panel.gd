extends Control

signal closed

const DEFAULT_TEXT := "[color=#9bdce8][b]DOSSIER LÉPIDOS — RECHERCHES CONFIDENTIELLES[/b][/color]\n\nLa mutation n’est peut-être pas irréversible. Nos recherches ont révélé une piste prometteuse, mais aucun remède n’a encore pu être achevé.\n\nAvant l’évacuation du laboratoire, les derniers échantillons ont été transférés au [color=#a5edff][b]complexe industriel[/b][/color]. S’ils ont été préservés, ils pourraient être la clé pour retrouver ton humanité.\n\n[color=#ffe3a4][b]Noé, tu n’es pas condamné à rester ainsi. Il reste une chance.[/b][/color]\n\nTu quittes ce laboratoire sans remède, mais avec ce que tu croyais avoir perdu : [color=#ffe3a4]l’espoir[/color].\n\n[center][color=#78d9f2]◆  FIN DE CHRYSALIS — PREMIER CHAPITRE  ◆[/color]\n\nMerci d’avoir accompagné Noé jusqu’ici.\nSon aventure s’arrête ici pour cette version du jeu.\n[i]Une prochaine version pourrait poursuivre sa quête du remède.[/i][/center]"

@onready var title_label: Label = $Frame/Margin/Column/Title
@onready var content: RichTextLabel = $Frame/Margin/Column/Content
@onready var close_button: Button = $Frame/Margin/Column/Footer/CloseButton
var _owns_pause := false
var _previous_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_VISIBLE
var _previous_focus: Control


func _ready() -> void:
	hide()
	set_process_input(false)
	close_button.pressed.connect(close)
	close_button.mouse_entered.connect(close_button.grab_focus)
	close_button.focus_entered.connect(_play_sound.bind(&"navigate"))
	content.text = DEFAULT_TEXT


func set_document(title: String, text: String) -> void:
	title_label.text = title
	content.text = DEFAULT_TEXT if text.is_empty() else text


func open(pause_game: bool = true) -> bool:
	if visible or get_tree().paused:
		return false
	_previous_mouse_mode = Input.mouse_mode
	_previous_focus = get_viewport().gui_get_focus_owner()
	_owns_pause = pause_game
	if _owns_pause:
		get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	content.scroll_to_line(0)
	show()
	set_process_input(true)
	close_button.grab_focus()
	return true


func _input(event: InputEvent) -> void:
	if not visible or event.is_echo():
		return
	# Consommer le retour avant que le menu pause ne le reçoive.
	if event.is_action_pressed("ui_cancel") or (
			InputMap.has_action("pause") and event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		close()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_up"):
		var step := 70.0 if event.is_action_pressed("ui_down") else -70.0
		content.get_v_scroll_bar().value += step
		get_viewport().set_input_as_handled()


func close() -> void:
	if not visible:
		return
	_play_sound(&"click")
	hide()
	set_process_input(false)
	close_button.release_focus()
	if _owns_pause:
		get_tree().paused = false
	_owns_pause = false
	Input.mouse_mode = _previous_mouse_mode
	if is_instance_valid(_previous_focus) and _previous_focus.is_visible_in_tree():
		_previous_focus.grab_focus()
	closed.emit()


func _play_sound(sound_name: StringName) -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("play_sfx"):
		audio.play_sfx(sound_name)


func _exit_tree() -> void:
	if _owns_pause:
		get_tree().paused = false
		Input.mouse_mode = _previous_mouse_mode

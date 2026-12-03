extends Node2D

@export_file("*.tscn") var next_level_path: String = ""

@onready var player : Player = $Player
@onready var destination : Marker2D = %EndMarker

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RunStats.start_level(&"Forest", scene_file_path, next_level_path)
	Audio.play_sfx(&"teleport")
	Audio.play_music(&"ForestAudio", 8)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("finish_level") and not event.is_echo():
		player.velocity = Vector2.ZERO
		player.global_position = destination.global_position
		get_viewport().set_input_as_handled()

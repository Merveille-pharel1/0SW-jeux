extends Node2D

@export_file("*.tscn") var next_level_path: String = ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RunStats.start_level(&"Forest", scene_file_path, next_level_path)
	Audio.play_sfx(&"teleport")
	Audio.play_music(&"ForestAudio", 8)



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

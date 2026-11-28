extends Control

@onready var return_button: TextureButton = %ReturnButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	return_button.grab_focus()

func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

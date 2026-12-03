extends Node


func is_on_arcade() -> bool:
    return OS.get_executable_path().to_lower().contains("/home/prof/")


func manage_end_game() -> void:
    if is_on_arcade() :
        if Input.is_action_pressed("hotkey") and Input.is_action_pressed("quit"):
            get_tree().quit()
    else :
        if Input.is_action_just_pressed("quit"):
            get_tree().quit()


func _process(_delta: float) -> void:
    manage_end_game()

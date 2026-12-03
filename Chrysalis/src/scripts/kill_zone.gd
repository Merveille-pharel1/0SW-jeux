extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_body_entered(_body: Node2D) -> void:
	var player = get_tree().get_first_node_in_group("player") as Player
	player.receive_hit(player.max_health)

	if RunStats.finish_level(false, 0, player.max_health):
		get_tree().change_scene_to_file.call_deferred("res://scenes/defeat.tscn")

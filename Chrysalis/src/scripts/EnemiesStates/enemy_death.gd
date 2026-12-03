class_name EnnemyDeath
extends BaseState

@export var ennemy : Ennemy
var anim_ennemy : AnimationPlayer

func enter():
	print("death")
	anim_ennemy = ennemy.get_animation_player()

	ennemy.velocity = Vector2.ZERO

	Audio.play_sfx(&"ennemy_death", 0.1)

	anim_ennemy.play("Death")

	await anim_ennemy.animation_finished

	ennemy.register_death()

	if is_instance_valid(ennemy):
		ennemy.queue_free()


func _input(_event: InputEvent) -> void:
	pass

func handle_inputs(_input_event: InputEvent) -> void :	
	pass

func physics_update(_delta: float) -> void:
	pass


func exit() -> void:
	pass
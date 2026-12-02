class_name PlayerIdle
extends BaseState

@export var player : Player
var anim_player : AnimationPlayer

func enter():
	anim_player = player.get_animation_player()
	print("ici")


func _input(event: InputEvent) -> void:
	handle_inputs(event)

func handle_inputs(input_event: InputEvent) -> void :

	if player._state_machine.current_state != self:
		return

	if input_event.is_echo():
		return

	if Input.is_action_just_pressed("jump") and player.is_on_floor():
		Transitioned.emit(self, "PlayerJump")
	
	if Input.is_action_just_pressed("attack"):
		Transitioned.emit(self, "PlayerAttack")

	if Input.is_action_just_pressed("dash_attack"):
		Transitioned.emit(self, "PlayerDashAttack")

	if Input.is_action_just_pressed("toggle_fly"):
		Transitioned.emit(self, "PlayerFly")

	var dir : float = Input.get_axis("move_left", "move_right")

	if dir != 0:
		if player._state_machine.current_state == self:
			player.change_direction(dir)
			
		Transitioned.emit(self, "PlayerRun")


func physics_update(delta: float) -> void:

	if not anim_player :
		anim_player = player.get_animation_player()

	anim_player.play("Idle")

	if not player.is_on_floor() and not player.in_elevator:
		Transitioned.emit(self, "PlayerFall")

func exit() -> void:
	pass

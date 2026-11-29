extends Node2D

@export var offset = Vector2(350, 0)
@export var duration = 6.0

@onready var anim_body : AnimatableBody2D = $AnimatableBody2D

var movement_tween: Tween

func _ready() -> void:
    start_tween()

func start_tween() -> void:
    if movement_tween != null and movement_tween.is_valid():
        movement_tween.kill()

    var start_position := anim_body.position

    movement_tween = create_tween()
    movement_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
    movement_tween.set_loops()

    movement_tween.tween_property(anim_body, "position", start_position + offset, duration / 2.0)
    movement_tween.tween_property(anim_body, "position", start_position, duration)


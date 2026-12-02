extends Camera2D

@export var reference_height: float = 648.0
@export var large_screen_height: float = 1080.0

@export var window_zoom: float = 1.0
@export var large_screen_zoom: float = 0.8

signal zoom_changed


func _ready() -> void:
	get_window().size_changed.connect(_update_zoom)
	_update_zoom()


func _update_zoom() -> void:
	var progression := clampf(
		(float(get_window().size.y) - reference_height)
		/ maxf(large_screen_height - reference_height, 1.0),
		0.0,
		1.0
	)

	zoom = Vector2.ONE * lerpf(
		window_zoom,
		large_screen_zoom,
		progression
	)
	
	zoom_changed.emit()
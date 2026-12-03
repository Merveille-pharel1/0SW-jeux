extends Node2D

@onready var boss_sprite2D: Sprite2D = $Parallax/Salle11Parallax/Icon
@onready var interaction_box: Area2D = $InteractiveElements/InteractionBox
@onready var cabin: Node2D = %Elevator/Cabin
@onready var place_noe: Marker2D = %Elevator/Cabin/PlacePlayer
@onready var arrival_cabin: Marker2D = %Elevator/ArrivalCabin
@onready var floor_exit: Marker2D = %Elevator/FloorExit
@onready var player: Player = $Player
@onready var destination : Marker2D = %EndMarker

@export var decor_boss_close: Texture2D
@export var decor_boss_open: Texture2D
@export var player_camera: Camera2D
@export_file("*.tscn") var next_level_path: String = ""

var elevator_openned := false
var road_launch := false
var camera_bounds_tween: Tween
var current_camera_zone: Node2D
var original_camera_bounds: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Audio.play_sfx(&"teleport")

	boss_sprite2D.texture = decor_boss_close
	interaction_box.set_label("Ouvrir")

	_save_original_camera_bounds()

	player_camera.connect("zoom_changed", _on_camera_zoom_changed)

	_update_camera_markers()
	set_camera_bounds($CameraBounds/GroundFloor, true)

	cabin.get_node("ForegroundCabin").z_index = -1
	%Elevator/ElevatorLintel.z_index = -1

	RunStats.start_level(&"Laboratory", scene_file_path)
	Audio.play_music(&"ForestAudio", 8)



func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("finish_level") and not event.is_echo():
		player.velocity = Vector2.ZERO
		player.global_position = destination.global_position
		%ExitFloorSprite.visible = false
		%ExitFloorSprite2.visible = false
		_on_upper_area_body_entered(player)
		get_viewport().set_input_as_handled()


func _on_interaction_box_interact() -> void:
	boss_sprite2D.texture = decor_boss_open
	interaction_box.visible = false
	elevator_openned = true
	cabin.get_node("ForegroundCabin").visible = false



func _on_boarding_zone_body_entered(body: Node2D) -> void:
	if body != player or not elevator_openned or road_launch:
		return
	
	road_launch = true
	player.in_elevator = true
	player.velocity = Vector2.ZERO
	AscendPlayer.call_deferred()


func AscendPlayer() -> void :
	var initial_parent: Node = player.get_parent()

	var boarding := create_tween()
	boarding.tween_property(player, "global_position", place_noe.global_position, 1.0)

	await boarding.finished

	cabin.get_node("ForegroundCabin").z_index = 1
	%Elevator/ElevatorLintel.z_index = 2
	cabin.get_node("ForegroundCabin").visible = true

	player.reparent(cabin, true)

	var ascendTween := create_tween()
	ascendTween.set_trans(Tween.TRANS_SINE)
	ascendTween.set_ease(Tween.EASE_IN_OUT)
	ascendTween.tween_property(cabin, "global_position", arrival_cabin.global_position, 3.0)

	await ascendTween.finished

	%ExitFloorSprite.visible = false
	%ExitFloorSprite2.visible = false

	
	player.reparent(initial_parent, true)
	player.global_position = floor_exit.global_position
	player.in_elevator = false

	cabin.get_node("ForegroundCabin").z_index = -1



#region CameraManagement

func set_camera_bounds(zone: Node2D, immediate: bool = false) -> void:

	if zone == current_camera_zone and not immediate:
		return

	current_camera_zone = zone


	var top_left: Marker2D = zone.get_node("TopLeft")
	var bottom_right: Marker2D = zone.get_node("BottomRight")

	var top := floori(top_left.global_position.y)
	var bottom := ceili(bottom_right.global_position.y)

	if zone == $CameraBounds/Shaft:
		top = floori($CameraBounds/GroundFloor/TopLeft.global_position.y)
		bottom = ceili($CameraBounds/Basement/BottomRight.global_position.y)

	if camera_bounds_tween:
		camera_bounds_tween.kill()

	
	var target := Vector4(
		floori(top_left.global_position.x),
		top,
		floori(bottom_right.global_position.x),
		bottom
	)

	if immediate:
		apply_camera_bounds(target)
		return

	var current := Vector4(
		player_camera.limit_left, player_camera.limit_top,
		player_camera.limit_right, player_camera.limit_bottom
	)

	camera_bounds_tween = create_tween()
	camera_bounds_tween.set_trans(Tween.TRANS_SINE)
	camera_bounds_tween.set_ease(Tween.EASE_IN_OUT)
	camera_bounds_tween.tween_method(apply_camera_bounds, current, target, 0.5)


func apply_camera_bounds(bounds: Vector4) -> void:
	player_camera.limit_left = roundi(bounds.x)
	player_camera.limit_top = roundi(bounds.y)
	player_camera.limit_right = roundi(bounds.z)
	player_camera.limit_bottom = roundi(bounds.w)


func _save_original_camera_bounds() -> void:
	for zone_name in ["GroundFloor", "Shaft", "Basement", "UpperFloor"]:
		var zone := $CameraBounds.get_node(zone_name) as Node2D
		var top_left := zone.get_node("TopLeft") as Marker2D
		var bottom_right := zone.get_node("BottomRight") as Marker2D

		original_camera_bounds[zone_name] = Rect2(
			top_left.global_position,
			bottom_right.global_position - top_left.global_position
		)


func _update_camera_markers() -> void:
	var visible_size := (
		player_camera.get_viewport_rect().size
		/ player_camera.zoom
	)

	for zone_name in original_camera_bounds:
		var original: Rect2 = original_camera_bounds[zone_name]
		var zone := $CameraBounds.get_node(zone_name) as Node2D
		var top_left := zone.get_node("TopLeft") as Marker2D
		var bottom_right := zone.get_node("BottomRight") as Marker2D

		# Toujours repartir des positions initiales :
		# les redimensionnements successifs ne s’accumulent pas.
		var required_height := maxf(
			original.size.y,
			visible_size.y + 2.0
		)

		var required_width := maxf(
			original.size.x,
			visible_size.x + 2.0
		)

		var extra_width := required_width - original.size.x

		# Agrandir horizontalement seulement si nécessaire.
		top_left.global_position = Vector2(
			original.position.x - extra_width / 2.0,
			original.end.y - required_height
		)

		# Conserver la hauteur du bord inférieur.
		bottom_right.global_position = Vector2(
			original.end.x + extra_width / 2.0,
			original.end.y
		)
		

func _on_camera_zoom_changed() -> void:
	_update_camera_markers()

	if is_instance_valid(current_camera_zone):
		set_camera_bounds(current_camera_zone, true)

#endregion


func _on_upper_area_body_entered(body: Node2D) -> void:
	if body == player:
		set_camera_bounds($CameraBounds/UpperFloor)

func _on_down_basement_area_body_entered(body: Node2D) -> void:
	if body == player:
		set_camera_bounds($CameraBounds/Shaft)


func _on_shaft_area_body_entered(body: Node2D) -> void:
	if body == player:
		set_camera_bounds($CameraBounds/Shaft)


func _on_shaft_area_body_exited(body: Node2D) -> void:
	if body == player:
		var trigger: CollisionShape2D = %ShaftArea.get_node("CollisionShape2D")

		if player.global_position.y <= trigger.global_position.y:
			set_camera_bounds($CameraBounds/GroundFloor)
		else:
			set_camera_bounds($CameraBounds/Shaft)


func _on_down_basement_area_body_exited(body: Node2D) -> void:
	if body == player:
		var trigger: CollisionShape2D = %DownBasementArea.get_node("CollisionShape2D")

		if player.global_position.y <= trigger.global_position.y:
			set_camera_bounds($CameraBounds/Shaft)
		else:
			set_camera_bounds($CameraBounds/Basement)

class_name Ennemy
extends CharacterBody2D

@onready var _animation_player = $AnimationPlayer
@onready var _sprite = $Icon
@onready var _state_machine = $StateMachine
@onready var _floor_detector = $FloorDectector
@onready var _player_detector = $PlayerDetector
@onready var hitbox: Hitbox = $EnnemyHitbox
@onready var hurtbox: Hurtbox = $EnnemyHurtbox
@onready var health_bar: TextureProgressBar = $HealthBar.health_bar

@export_enum("Ground", "Aerial") var ennemy_type : String = "Ground"
@export var max_health: int = 100
@export var attack_range: float = 100.0
@export var lose_player_distance: float = 350.0
@export_enum("Gauche:-1", "Droite:1") var direction := -1 
@export var patrol_radius: float = 300.0
@export_range(50.0, 1000.0, 10.0) var detection_radius: float = 300.0
@export var is_boss: bool = false

@export_group("Taille des ennemis")
@export_range(1.0, 3.0, 0.05) var enemy_size_multiplier: float = 1.35
@export_range(1.0, 3.0, 0.05) var boss_size_multiplier: float = 1.8
@export_group("")


signal hit_received(amount: int)


var player: Player
var health: int
var pending_damage: int = 0
var hitbox_offset_x: float
var hit_material: ShaderMaterial
var hit_tween: Tween
var patrol_origin: Vector2
var left_limit := 0.0
var right_limit := 0.0
var death_counted := false


func _ready() -> void:
	_apply_enemy_size()
	# Portée indépendante de la taille et du rayon de patrouille.
	if _player_detector != null:
		_player_detector.target_position = Vector2(detection_radius * direction, 0.0)
	health = max_health
	health_bar.max_value = max_health
	health_bar.value = health

	hitbox_offset_x = absf(hitbox.position.x)

	hit_material = _sprite.material as ShaderMaterial

	hurtbox.damage_received.connect(receive_hit)
	player = get_tree().get_first_node_in_group("player") as Player

	if _floor_detector != null:
		_floor_detector.enabled = not is_aerial()

	patrol_origin = global_position

	left_limit = patrol_origin.x - patrol_radius
	right_limit = patrol_origin.x + patrol_radius



func _physics_process(delta: float) -> void:

	if not is_aerial() and not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()
	

func get_animation_player() -> AnimationPlayer:
	return _animation_player


func get_player() -> Player:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Player

	return player


func get_distance_to_player() -> float:
	if not is_instance_valid(player):
		return INF

	return global_position.distance_to(player.global_position)


func get_direction_to_player() -> Vector2:
	if not is_instance_valid(player):
		return Vector2.ZERO

	return global_position.direction_to(player.global_position)


func is_aerial() -> bool:
	return ennemy_type == "Aerial"

func sees_player() -> bool:
	var target := get_player()
	if target == null:
		return false

	var collider := _player_detector.get_collider() as Node
	
	if not is_aerial():
		return collider != null and (collider == target or target.is_ancestor_of(collider))
	else: 
		
		return get_distance_to_player() < detection_radius



func can_attack_player() -> bool:
	var target := get_player()
	if target == null:
		return false

	var offset := target.global_position - global_position
	var player_is_in_front := offset.x * direction >= 0.0
	
	if is_boss:
		print("off ", offset.length())
		print("rang ", attack_range)
	return (
		player_is_in_front
		and offset.length() <= attack_range
		and sees_player()
	)


func face_player() -> void:
	var target := get_player()
	if target == null:
		return

	var offset_x := target.global_position.x - global_position.x

	if not is_zero_approx(offset_x) and signf(offset_x) != direction:
		change_direction()


func has_ground_ahead() -> bool:
	if is_aerial():
		return true

	if _floor_detector == null:
		return true

	return _floor_detector.is_colliding()


func get_wall() -> Node2D:
	if not is_on_wall():
		return null

	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)

		# Une normale principalement horizontale indique un mur.
		if absf(collision.get_normal().x) > 0.7:
			return collision.get_collider() as Node2D

	return null


func change_direction() -> void:
	direction *= -1
	_sprite.flip_h = !_sprite.flip_h 

	hitbox.position.x = hitbox_offset_x * direction

	_player_detector.target_position.x *= -1
	_player_detector.force_raycast_update()

	if _floor_detector != null and _floor_detector.enabled:
		_floor_detector.target_position.x *= -1
		_floor_detector.force_raycast_update()



func get_type() -> StringName:
	return ennemy_type

func receive_hit(amount: int) -> void:
	if health <= 0 or amount <= 0:
		return

	health = maxi(health - amount, 0)
	health_bar.value = health


	if health == 0:
		health_bar.hide()

		if hit_tween:
			hit_tween.kill()

		if hit_material:
			hit_material.set_shader_parameter("hit_strength", 0.0)

		_state_machine.on_child_transition(_state_machine.current_state, "EnnemyDeath")
	else:
		play_damage_flash()

	if not sees_player():
		print(_state_machine.current_state.name)
		change_direction()

	hit_received.emit(amount)


func play_damage_flash() -> void:
	if hit_material == null:
		push_warning("Flash impossible : hit_material est null sur " + str(name))
		return

	if hit_tween:
		hit_tween.kill()

	hit_material.set_shader_parameter("hit_strength", 0.85)

	hit_tween = create_tween()
	hit_tween.tween_interval(0.04)
	hit_tween.tween_property(hit_material, "shader_parameter/hit_strength", 0.0, 0.11)


func register_death() -> void:
	if death_counted:
		return

	death_counted = true
	RunStats.register_kill(is_boss)

# Appliqué une seule fois au démarrage, sans agrandir le CharacterBody2D.
func _apply_enemy_size() -> void:
	var factor := boss_size_multiplier if is_boss else enemy_size_multiplier
	var pivot := Vector2.ZERO
	var body_shape := $CollisionShape2D as CollisionShape2D
	if not is_aerial() and body_shape.shape != null:
		var body_rect: Rect2 = body_shape.transform * body_shape.shape.get_rect()
		# Garder les pieds à leur hauteur initiale dans le niveau.
		pivot.y = body_rect.end.y

	for node: Node2D in [_sprite, body_shape, hitbox, hurtbox,
			_player_detector, _floor_detector]:
		if node == null:
			continue
		node.position = pivot + (node.position - pivot) * factor
		_resize_enemy_part(node, factor)

	# La barre garde sa taille lisible et suit le haut du sprite agrandi.
	$HealthBar._update_position()


func _resize_enemy_part(node: Node, factor: float) -> void:
	if node is Sprite2D:
		node.scale *= factor
	elif node is CollisionShape2D and node.shape != null:
		# Chaque instance garde sa propre forme, même si la scène la partage.
		var shape: Shape2D = node.shape.duplicate()
		if shape is RectangleShape2D:
			shape.size *= factor
		elif shape is CapsuleShape2D:
			shape.height *= factor
			shape.radius *= factor
		elif shape is CircleShape2D:
			shape.radius *= factor
		node.shape = shape
	elif node is RayCast2D:
		node.target_position *= factor

	for child in node.get_children():
		if child is Node2D:
			child.position *= factor
		_resize_enemy_part(child, factor)

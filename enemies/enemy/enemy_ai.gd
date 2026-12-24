extends CharacterBody3D


enum EnemyState {
	idle,
	chase,
	attack
}

@export_group('Movement')
@export var move_speed := 3.0
@export var prefered_distance := 8.0
@export var min_distance := 5.0

@export_group('Combat')
@export var attack_range := 12.
@export var fire_rate := 2.

var current_state := EnemyState.idle

var player: Node3D = null

var attack_timer := 0.

@onready var detection_area: Area3D = $DetectionArea
@onready var muzzle: Node3D = $Muzzle
var gravity: float = ProjectSettings.get_setting(
    "physics/3d/default_gravity"
)


@export var projectile_scene: PackedScene
@export var projectile_speed := 25

@export var projectile_damage := 1


@onready var nav: NavigationAgent3D = $NavigationAgent3D

@onready var vision: ShapeCast3D = $Muzzle/Vision

func _ready() -> void:
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.

	if player == null or not is_instance_valid(player):
		current_state = EnemyState.idle
		velocity.x = 0.
		velocity.z = 0.
		move_and_slide()
		return


	var distance := global_position.distance_to(
		player.global_position
	)

	if distance > attack_range:
		current_state = EnemyState.chase
	# elif can_see_player():
	elif vision.can_see_player:
		current_state = EnemyState.attack
	else:
		current_state = EnemyState.chase

	match current_state:
		EnemyState.chase:
			chase_player()
		EnemyState.attack:
			attack_player(delta)
			
	move_and_slide()

	# DEBUG
	# if Engine.get_physics_frames() % 30 ==0:
	# 	print(global_position.distance_to(player.global_position))
		# print(current_state)

#


func chase_player() -> void:
	# var direction := player.global_position - global_position
	# direction.y = 0.
	# direction = direction.normalized()
	# velocity.x = direction.x * move_speed
	# velocity.z = direction.z * move_speed
	if Engine.get_physics_frames() % 4 == 0:
	# 	return
		nav.target_position = player.global_position

	var next_pos = nav.get_next_path_position()

	var direction = next_pos - global_position
	direction.y = 0.0
	direction = direction.normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

	face_player()


func attack_player(delta: float) -> void:
	var distance := global_position.distance_to(player.global_position)

	var direction := player.global_position - global_position
	direction.y = 0.0
	direction = direction.normalized()

	# retrocede si jugador se hacerca demasiado
	if distance < min_distance:
		velocity.x = - direction.x * move_speed
		velocity.z = - direction.z * move_speed

	# se4 hacerca si esta demasiado lejos
	elif distance > prefered_distance:
		# velocity.x = direction.x * move_speed
		# velocity.z = direction.z * move_speed
		chase_player()
	else:
		velocity.x = 0.
		velocity.z = 0.

		face_player()

	attack_timer -= delta

	if attack_timer <= 0.0:
		shoot()
		attack_timer = fire_rate


func face_player() -> void:
	# if Engine.get_physics_frames() % 30 !=0:
	# 	return
	var target := player.global_position
	target.y = global_position.y

	look_at(target, Vector3.UP)
	var player_pos := player.global_position
	muzzle.look_at(
		Vector3(
			player_pos.x,
			player_pos.y + 1.,
			player_pos.z
		),
	Vector3.UP)


func shoot() -> void:
	#sistema de proyectiles
	if player == null or not is_instance_valid(player):
		return
	
	var p: BaseProjectile = projectile_scene.instantiate()
	var enemy_attacks_layer = 32
	p.collision_layer = enemy_attacks_layer

	muzzle.add_child(p)
	
	p.launch(-muzzle.global_transform.basis.z)
	p.damage = projectile_damage
	p.speed = projectile_speed
	p.gravity_strenght = 0.
	

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group('player'):
		player = body


func _on_body_exited(body: Node3D) -> void:
	if body == player:
		player = null

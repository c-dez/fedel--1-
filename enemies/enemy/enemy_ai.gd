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
var _gravity: float = ProjectSettings.get_setting(
    "physics/3d/default_gravity"
)


@export var projectile_scene: PackedScene
@export var projectile_speed := 25

@export var atk_damage := 1


@onready var nav: NavigationAgent3D = $NavigationEnemy

@onready var vision: ShapeCast3D = $Muzzle/Vision

# healthComponent

@onready var health: HealthComponent = $HealthComponent
@onready var head_target:Marker3D = $HeadTarget


# multipliers
var damage_mult := 1.
var defense_mult := 1.
var attack_speed_mult := 1.


func _ready() -> void:
    detection_area.body_entered.connect(_on_body_entered)
    detection_area.body_exited.connect(_on_body_exited)


func _physics_process(delta: float) -> void:
    gravity(delta)

    # Idle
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
    elif vision.can_see_player:
        current_state = EnemyState.attack
    else:
        current_state = EnemyState.chase

    match current_state:
        EnemyState.chase:
            nav.chase_player()
        EnemyState.attack:
            attack_player(delta)
            
    move_and_slide()

    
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
        nav.chase_player()
    else:
        velocity.x = 0.
        velocity.z = 0.

        face_player()

    attack_timer -= delta

    if attack_timer <= 0.0:
        shoot()
        attack_timer = fire_rate / attack_speed_mult


func face_player() -> void:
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
    
    p.damage = roundi(atk_damage * damage_mult)
    p.speed = projectile_speed
    p.gravity_strenght = 0.
    
    p.launch(-muzzle.global_transform.basis.z)
    

func apply_support_buff() -> void:
    damage_mult = 2
    defense_mult = 2
    attack_speed_mult = 1.5

func remove_support_buff() -> void:
    damage_mult = 1.0
    defense_mult = 1.0
    attack_speed_mult = 1.0
    

func _on_body_entered(body: Node3D) -> void:
    if body.is_in_group('player'):
        player = body


func _on_body_exited(body: Node3D) -> void:
    if body == player:
        player = null

func gravity(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= _gravity * delta
    else:
        velocity.y = 0.

extends CharacterBody3D
class_name BaseEnemyBody

signal gravity_pulled(value)

@export_group('basic stats')
@export var move_speed: float = 3.0
@export var max_health: float = 100.0
@export var atk_damage: float = 1.0
@export var atk_speed: float = 2.0
@export var atk_range: float = 10.0
@export var rotation_speed: float = 8.0

@export_group('On ready nodes')
@export var detection_area: Area3D
@export var health: HealthComponent
@export var navigation: NavigationAgent3D
@export var state_machine: StateMachine

#stats mult
var damage_mult: float = 1.0
var defense_mult: float = 1.0
var attack_speed_mult: float = 1.
var player: CharacterBody3D = null


func _ready() -> void:
    _set_max_health()
    _set_signals()


    pass
    

func _physics_process(_delta: float) -> void:
    # gravity(delta)
    move_and_slide()

    pass
## forza a player a entrar a un state especial, como al ser golpeado por alguna habilidad enemiga
func enter_special_state(pulled_towards)->void:
    gravity_pulled.emit(pulled_towards)
    pass


# geters
func get_player_position() -> Vector3:
    if player == null or not is_instance_valid(player):
        return Vector3.ZERO

    return player.global_position
    

## Usada para rotar en direccion de player,default es player, se puede cambiar a cualquier CharacterBody
func face_target(delta: float, _player: CharacterBody3D = player, ) -> void:
    if _player == null or not is_instance_valid(_player):
        return

    var direction: Vector3 = _player.global_position - global_position
    direction.y = 0.0
    direction = direction.normalized()

    var target_angle := atan2(
        direction.x,
        direction.z
    )

    rotation.y = lerp_angle(
        rotation.y,
        target_angle,
        rotation_speed * delta
    )


# health
func _set_max_health() -> void:
    health.max_health = max_health
    health.current_health = max_health

# gravity
func gravity(delta: float) -> void:
    if not is_on_floor():
        velocity += get_gravity() * delta

    


# multipliers
func apply_support_buff() -> void:
    damage_mult = 2.
    defense_mult = 2.
    attack_speed_mult = 2.

func remove_support_buff() -> void:
    damage_mult = 1.
    defense_mult = 1.
    attack_speed_mult = 1.

# signals 
func _set_signals() -> void:
    detection_area.connect('body_entered', _on_detection_area_body_entered)
    detection_area.connect('body_exited', _on_detection_area_body_exited)

func _on_detection_area_body_entered(body: Node3D) -> void:
    if body.is_in_group('player'):
        player = body


func _on_detection_area_body_exited(body: Node3D) -> void:
    if body == player:
        player = null

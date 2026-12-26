extends CharacterBody3D
class_name BaseEnemyBody

signal attack_player
@export_group('basic stats')
@export var move_speed: float = 3.0
@export var max_health: float = 100.0
@export var atk_damage: float = 1.0
@export var atk_speed: float = 2.0
@export var atk_range: float = 10.0
@export var rotation_speed :float = 8.0

@export_group('onready nodes')
@export var detection_area: Area3D
@export var health: HealthComponent
@export var navigation: NavigationAgent3D

#stats mult
var damage_mult: float = 1.0
var defense_mult: float = 1.0
var attack_speed_mult: float = 1.
var player: CharacterBody3D = null

enum State {
    idle,
    chase,
    attack

}
var state:= State.idle

func _ready() -> void:
    _set_max_health()
    _set_collision_layers()
    _set_signals()
    connect('attack_player', on_attack_player)

    pass
    

func _physics_process(delta: float) -> void:
    gravity(delta)
    idle()
    chase_player(delta)
    move_and_slide()

    pass


# idle
func idle()->void:
    if player == null or not is_instance_valid(player):
        velocity.x = 0.
        velocity.z = 0.

        if state != State.idle:
            state = State.idle


func on_attack_player(target:Node3D)->void:
    print(name,' attacks ', target.name)


 # chase player
const CHASE_FRAMES:int = 15
var _chase_frames: int = 0
func chase_player(delta:float)->void:
    if player == null:
        return

    if global_position.distance_to(player.global_position) <= atk_range:
        velocity.x = 0.
        velocity.z = 0.
        if state != State.attack:
            state = State.attack
            attack_player.emit(player)
        return

    _chase_frames += 1

    if _chase_frames >= CHASE_FRAMES:
      

        if state == State.attack:
            # se queda en ataque, al finalizar el ataque regresar a idle
            velocity.x = 0.0
            velocity.z = 0.0
            return

        navigation.target_position = player.global_position

        var next_position = navigation.get_next_path_position()
        var direction: Vector3 = (next_position - global_position)
        direction.y = .0
        direction = direction.normalized()

       

        if direction.length_squared() > .1:
            velocity.x = direction.x * move_speed
            velocity.z = direction.z * move_speed

            var target_angle := atan2(direction.x, direction.z)

            rotation.y = lerp_angle(
                rotation.y,
                target_angle,
                rotation_speed * delta
            )

        else:
            velocity.x = 0.
            velocity.z = 0.

        _chase_frames = CHASE_FRAMES  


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


#layers
func _set_collision_layers() -> void:
    collision_layer = 4
    collision_mask = 1 | 2 | 4 | 16
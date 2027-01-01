extends CharacterBody3D
class_name Player


signal gravity_pulled


@export_category('camera_sens')
@export var mouse_sens: float = .2
@export_category('jump')
@export var jump_height: float = 2.0
@export var jump_time_to_peak: float = 0.5
@export var jump_time_to_descend: float = 0.3

@export_category('Health')
@export var max_health:int = 100


# gravity fields
var _jump_velocity: float
var _jump_gravity: float
var _jump_fall_gravity: float

@onready var camera = get_node('FPCamera')
@onready var skin: Node3D = %Skin
@onready var health: HealthPlayer = $Health


func _ready() -> void:
    _calculate_gravity()
    skin.top_level = true


func _process(_delta: float) -> void:
    skin.global_position = global_position
    if Input.is_action_just_pressed('exit'):
        get_tree().quit()
    pass


func _physics_process(_delta: float) -> void:
    move_and_slide()

## forza a player a entrar a un state especial, como al ser golpeado por alguna habilidad enemiga
func enter_special_state()->void:
    gravity_pulled.emit()
    pass


func gravity(delta: float) -> void:
    if not is_on_floor():
        if velocity.y < 0.0:
            velocity.y -= _jump_fall_gravity * delta

        else:
            velocity.y -= _jump_gravity * delta


func move(_max_speed: float, _acceleration: float, _delta: float) -> void:
    var direction := get_direction()
    if direction.length() > 0.1:
        var target_velocity := direction * _max_speed

        velocity.x = move_toward(
            velocity.x,
            target_velocity.x,
            _delta * _acceleration
        )

        velocity.z = move_toward(
            velocity.z,
            target_velocity.z,
            _delta * _acceleration
        )

    rotate_skin_towards_direction(direction, 10, _delta)

    
func get_input() -> Vector2:
    var input := Input.get_vector(
        'left', 'right',
        'up', 'down'
    )

    return input


func get_direction() -> Vector3:
    var input := get_input()
    var direction := transform.basis * Vector3(
        input.x,
        0.,
        input.y
    )

    return direction


func _calculate_gravity() -> void:
    _jump_velocity = 2.0 * jump_height / jump_time_to_peak
    _jump_gravity = 2.0 * jump_height / (jump_time_to_peak * jump_time_to_peak)
    _jump_fall_gravity = 2.0 * jump_height / (jump_time_to_descend * jump_time_to_descend)


func rotate_skin_towards_direction(
    direction: Vector3,
    speed: float,
    delta: float
) -> void:
    if direction.length_squared() < 0.1:
        return

    var target_angle := atan2(direction.x, direction.z) + PI

    skin.global_rotation.y = lerp_angle(
        skin.global_rotation.y,
        target_angle,
        speed * delta
    )

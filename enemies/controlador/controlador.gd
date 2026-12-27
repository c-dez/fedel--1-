extends BaseEnemyBody
class_name Controlador

@export var acceleration := 8.
@export var air_speed := 6.

var movement_target := Vector3.ZERO

@onready var head_target: Marker3D = $HeadTarget
func _physics_process(_delta: float) -> void:
    move_and_slide()





func update_air_movement(delta:float)->void:
    movement_target = get_player_position()
    var direction := movement_target - global_position

    if direction.length_squared() < 0.1:
        velocity = velocity.move_toward(
            Vector3.ZERO,
            acceleration * delta
        )
        return

    direction = direction.normalized()

    velocity = velocity.move_toward(
        direction * air_speed,
        acceleration * delta
    )
    

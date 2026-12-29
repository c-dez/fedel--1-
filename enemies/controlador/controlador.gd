extends BaseEnemyBody
class_name Controlador

@export var acceleration := 8.
@export var air_speed := 6.

@export_group('Air positioning')
@export var prefered_distance := 12.
@export var min_distance := 7.
@export var max_distance := 17.

@export var min_height := 3.
@export var max_height := 7.

@export var min_reposition_time := 2.
@export var max_reposition_time := 4.

var reposition_timer := 0.
var orbit_direction : =1.





var movement_target := Vector3.ZERO

@onready var head_target: Marker3D = $HeadTarget
func _physics_process(_delta: float) -> void:
    move_and_slide()





func update_air_movement(delta:float)->void:
    var player_position := get_player_position()
    if player_position == Vector3.ZERO:
        return
        
    var direction := player_position - global_position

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
    

extends RayCast3D

@onready var camera: Camera3D = get_node('../FPCamera')
@onready var muzzle: Node3D = $'../Muzzle'
# @onready var muzzle: Node3D = get_node('../Muzzle')
var collision_point := Vector3.ZERO

func _process(_delta: float) -> void:
    global_position = camera.global_position
    global_rotation = camera.global_rotation

    if is_colliding():
        collision_point = get_collision_point()
        muzzle.look_at(collision_point, Vector3.UP)
    pass

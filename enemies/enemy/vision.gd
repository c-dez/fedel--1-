extends ShapeCast3D


var can_see_player: bool = false


func _physics_process(_delta: float) -> void:
    if Engine.get_physics_frames() % 30 == 0:
        set_can_see_player()


func set_can_see_player() -> void:
    if not is_colliding():
        can_see_player = false
        return
        
    var target: Node3D = get_collider(0)

    if target.is_in_group('player'):
        can_see_player = true
    else:
        can_see_player = false

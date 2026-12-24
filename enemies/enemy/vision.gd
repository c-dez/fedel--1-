extends ShapeCast3D


var can_see_player: bool = false


func _physics_process(_delta: float) -> void:
	# print(_can_see_player())
	if Engine.get_physics_frames() % 30 == 0:
		can_see_player = _can_see_player()


func _can_see_player() -> bool:
	var result: bool

	if not is_colliding():
		return false
		
	var target: Node3D = get_collider(0)

	if target.is_in_group('player'):
		result = true
	else:
		result = false

	return result

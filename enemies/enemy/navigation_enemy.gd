extends NavigationAgent3D

func chase_player() -> void:
	if Engine.get_physics_frames() % 4 == 0:
		target_position = owner.player.global_position

		var next_pos = get_next_path_position()

		var direction: Vector3 = next_pos - owner.global_position
		direction.y = 0.0
		direction = direction.normalized()

		owner.velocity.x = direction.x * owner.move_speed
		owner.velocity.z = direction.z * owner.move_speed

	owner.face_player()
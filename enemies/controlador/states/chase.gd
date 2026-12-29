extends State


@onready var sm: ControladorStateMachine = get_parent()

func enter() -> void:
    choose_new_position()
    sm.controlador.reposition_timer = randf_range(
        sm.controlador.min_reposition_time,
        sm.controlador.max_reposition_time
    )

func physics_process(_delta: float) -> void:
    var controlador := sm.controlador
    var reposition_timer = controlador.reposition_timer

    if not is_instance_valid(controlador.player):
        change_state_to.emit(self, 'idle')
        return

    reposition_timer -= _delta

    if reposition_timer <= 0.:
        if randf() < .35:
            controlador.orbit_direction *= -1.

        choose_new_position()

        reposition_timer = randf_range(
            controlador.min_reposition_time,
            controlador.max_reposition_time
        )

    controlador.face_target(_delta)
    var direction = controlador.movement_target - controlador.global_position

    if direction.length_squared() > .1:
        direction = direction.normalized()

        controlador.velocity = controlador.velocity.move_toward(
            direction * controlador.air_speed,
            controlador.acceleration * _delta
        )


func choose_new_position() -> void:
    var controlador := sm.controlador as Controlador

    if not is_instance_valid(controlador.player):
        return

    var direction: Vector3 = controlador.global_position - controlador.get_player_position()
    direction.y = 0.0
    direction = direction.normalized()

    var angle = deg_to_rad(randf_range(35., 100.))
    direction = direction.rotated(Vector3.UP, angle * controlador.orbit_direction)

    var distance = randf_range(controlador.min_distance, controlador.max_distance)
    var height = randf_range(controlador.min_height, controlador.max_height)

    controlador.movement_target = controlador.get_player_position() + direction * distance
    controlador.movement_target.y += height

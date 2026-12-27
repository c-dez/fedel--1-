extends State


@onready var sm: ControladorStateMachine = get_parent()



func process(_delta: float) -> void:
    if sm.controlador.get_player_position() == Vector3.ZERO:
        return

    # sm.controlador.update_air_movement(_delta)

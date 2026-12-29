extends State


@onready var sm: ControladorStateMachine = get_parent()



func process(_delta: float) -> void:
    if sm.controlador.player == null or not is_instance_valid(sm.controlador.player):
        return

    else:
        change_state_to.emit(self, 'chase')
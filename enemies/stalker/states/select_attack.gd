extends State


@onready var sm:StalkerStateMachine = get_parent()


func enter() -> void:

    print(self)
    #seleccionar ataque
    pass


func process(_delta: float) -> void:
    change_state_to.emit(self, 'chargeattack')
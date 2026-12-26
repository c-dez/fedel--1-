extends State

@onready var sm:StateMachine = get_parent()



        



func enter() -> void:
    sm.current_state = sm.states['idle']

func process(_delta: float) -> void:
    if owner.player == null or not is_instance_valid(owner.player):
        owner.velocity.x = 0.0
        owner.velocity.z = 0.0
    else:
        change_state_to.emit(self, 'chase')
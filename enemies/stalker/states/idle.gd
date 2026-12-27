extends State

@onready var sm: StalkerStateMachine = get_parent()


func enter() -> void:
    # print(self)
    pass

func process(_delta: float) -> void:
    if owner.player == null or not is_instance_valid(owner.player):
        sm.stalker.velocity.x = 0.0
        sm.stalker.velocity.z = 0.0
    else:
        change_state_to.emit(self, 'chase')
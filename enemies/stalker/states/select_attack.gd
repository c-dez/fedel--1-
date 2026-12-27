extends State


@onready var sm: StalkerStateMachine = get_parent()

@export var charge_weight: int = 1
@export var close_weight: int = 3

var attacks:Array[String] = []
func _ready() -> void:
    for i in range(charge_weight):
        attacks.append('chargeattack')

    for i in range(close_weight):
        attacks.append('closeattack')


func enter() -> void:
    if attacks.is_empty():
        change_state_to.emit(self, 'idle')
        return


func process(_delta: float) -> void:
    var selected_attack = attacks.pick_random()
    change_state_to.emit(self, selected_attack)
    # print(selected_attack)

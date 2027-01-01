extends State
class_name GravityPullState

@onready var sm:StateMachine = get_parent()

var pulled_towards

func _ready() -> void:
    await owner.ready
    sm.owner.gravity_pulled.connect(_on_gravity_pulled)

func enter() -> void:
    print(pulled_towards)



func _on_gravity_pulled(value)->void:
    pulled_towards = value
    change_state_to.emit(sm.current_state, self.name.to_lower())
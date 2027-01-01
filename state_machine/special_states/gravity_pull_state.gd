extends State
class_name GravityPullState


@export var pull_speed := 12.0
@export var pull_duration := 0.8

# var attacker: Node3D
var timer := 0.0
var pulled_towards := Vector3.ZERO

@onready var sm: StateMachine = get_parent()


func _ready() -> void:
    await owner.ready
    sm.owner.gravity_pulled.connect(_on_gravity_pulled)


func enter() -> void:

    # print(pulled_towards)
    pass


func physics_process(_delta: float) -> void:
    var direction: Vector3 = pulled_towards - sm.owner.global_position

    # direction.y = 0.
    direction = direction.normalized()

    owner.velocity.x = direction.x * pull_speed
    owner.velocity.z = direction.z * pull_speed
    owner.velocity.y = direction.y * pull_speed


func _on_gravity_pulled(value) -> void:
    pulled_towards = value.global_position
    change_state_to.emit(sm.current_state, self.name.to_lower())
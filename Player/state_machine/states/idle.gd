extends State

# Idle

var deceleration: float = 70.0 
@onready var player: Player = owner

func process(_delta: float) -> void:
	transition_to_state()


func physics_process(_delta: float) -> void:
	player.velocity.x = move_toward(
		player.velocity.x,
		0.0,
		_delta * deceleration
	)

	player.velocity.z = move_toward(
		player.velocity.z,
		0.0,
		_delta * deceleration
	)
	player.gravity(_delta)


func transition_to_state() -> void:
	if player.get_input().length_squared() > 0.1:
		emit_signal('change_state_to', self, 'move')

extends State
# class_name OnAirState 

## Esta clase se encarga de movimiento en el aire y de vigilar si player solicita un siguiente salto y toma la desicion de cambiar al siguiente estado idle o jump 


@export var max_speed: float = 13.0
@export var acceleration: float = 30.0
var request_next_jump: bool = false
var jump_time: float = 0.0
const JUMP_TIME: float = 0.5
@onready var sm: PlayerStateMachine = get_parent()


func enter() -> void:
	request_next_jump = false
	jump_time = 0.0


func process(delta: float) -> void:
	request_jump()
	check_request_jump(delta)


func physics_process(delta: float) -> void:
	if sm.shield_state == sm.SHIELD_STATE.overcharge:
		if Input.is_action_pressed("space"):
			var levitation_speed := 3.0

			sm.player.velocity.y = move_toward(
            sm.player.velocity.y,
            levitation_speed,
            10.0 * delta
			)
		else:
			levitate_gravity(delta)
	else:
		sm.player.gravity(delta)

	sm.player.move(max_speed, acceleration, delta)
	transition_to_state()


func request_jump() -> void:
	if Input.is_action_just_pressed('space'):
		request_next_jump = true


func check_request_jump(delta: float) -> void:
	if request_next_jump:
		jump_time += delta

	if jump_time >= JUMP_TIME:
		jump_time = 0.0
		request_next_jump = false


func transition_to_state() -> void:
	# cambia a idle o jump
	if sm.player.is_on_floor():
		if request_next_jump:
			emit_signal('change_state_to', self, 'jump')
		else:
			emit_signal('change_state_to', self, 'idle')


func levitate_gravity(delta: float) -> void:
	var gravity := 3.0
	var terminal_velocity := -3.

	sm.player.velocity.y -= gravity * delta
	sm.player.velocity.y = maxf(sm.player.velocity.y, terminal_velocity)

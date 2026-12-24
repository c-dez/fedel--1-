extends Camera3D


@onready var player: Player = owner
@onready var max_rad := deg_to_rad(50)
@onready var min_rad := deg_to_rad(-70)
# var mouse_sens = 00.9
@export var joy_dead_zone: float = 0.1
@export var joy_sens: float = 2.0

@onready var muzzle: Node3D = owner.get_node('Muzzle')

# camera change
@export var normal_camera_position := Vector3(0, 1.5, 0)
@export var overcharge_camera_position := Vector3(0, 5, 4)

func _ready() -> void:
	position = normal_camera_position
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	var center := get_viewport().get_visible_rect().size / 2.0
	get_viewport().warp_mouse(center)

	player.get_node('StateMachine').connect('shield_state_changed', _on_shield_state_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.relative:
			player.rotate_y(deg_to_rad(-event.relative.x * player.mouse_sens))

			# rotates vertical
			rotate_x(deg_to_rad(-event.relative.y * player.mouse_sens))
			rotation.x = clamp(rotation.x, min_rad, max_rad)

			rotation.z = clamp(rotation.z, 0, 0)
		
					
func _process(_delta: float) -> void:
	var joy_x := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var joy_y := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)

	if abs(joy_x) < joy_dead_zone:
		joy_x = 0.0

	if abs(joy_y) < joy_dead_zone:
		joy_y = 0.0

	rotate_camera(
		joy_x,
		joy_y,
		joy_sens * 1
	)

	muzzle.rotation.x = rotation.x
func rotate_camera(x: float, y: float, sensitivity: float) -> void:
	# Rotación horizontal: Player
	player.rotate_y(deg_to_rad(-x * sensitivity))

	# Rotación vertical: SpringArm
	rotate_x(deg_to_rad(-y * sensitivity))

	rotation.x = clamp(
		rotation.x,
		min_rad,
		max_rad
	)


func _on_shield_state_changed(_shield_state: int) -> void:
	change_camera(_shield_state)
			
	pass


func change_camera(shield_state: int) -> void:
	var camera_distance := Vector3.ZERO
	match shield_state:
		0:
			camera_distance = normal_camera_position
		1:
			camera_distance = overcharge_camera_position

	var tween := create_tween()

	tween.tween_property(
		self,
		'position',
		camera_distance,
		.8
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
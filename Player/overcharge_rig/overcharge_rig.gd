extends Node3D


@export var side_distance := 3.0
@export var rock_height := 1.2
@export var rise_distance := 1.5
@export var rise_duration := 0.65
@export var float_amplitude := 0.08
@export var float_speed := 4.0
@export var rotation_speed := 0.5

@onready var left_rock: Node3D = $LeftRock
@onready var right_rock: Node3D = $RightRock

@onready var left_mesh:MeshInstance3D = $LeftRock/Mesh
@onready var right_mesh:MeshInstance3D = $RightRock/Mesh

@onready var camera :Camera3D = owner.get_node('FPCamera')
var floating := false
var float_time := 0.0

func _ready() -> void:
	visible = false
	owner.get_node('StateMachine').connect('shield_state_changed', _on_shield_state_changed)



func _process(delta: float) -> void:
	if not floating:
		return

	float_time += delta

	left_rock.position.y = rock_height + sin(float_time * float_speed) * float_amplitude

	right_rock.position.y = rock_height + sin(float_time * float_speed + 1.0) * float_amplitude

	left_mesh.rotate_y(rotation_speed * delta)
	right_mesh.rotate_y(-rotation_speed * delta)

	# rotate muzzles vertical
	left_rock.rotation.x = camera.rotation.x
	right_rock.rotation.x = camera.rotation.x



func enter_overcharge() -> void:
	visible = true
	floating = false

	# Pos iniciales
	left_rock.position = Vector3(
		- side_distance,
		rock_height - rise_distance,
		-0.5
	)

	right_rock.position = Vector3(
		side_distance,
		rock_height - rise_distance,
		-0.5
	)

	# Subida de la primera roca.
	var left_tween = create_tween()
	left_tween.tween_property(
		left_rock,
		"position:y",
		rock_height,
		rise_duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


	# La segunda roca sube ligeramente después.
	var right_tween = create_tween()
	right_tween.tween_interval(0.12)
	right_tween.tween_property(
		right_rock,
		"position:y",
		rock_height,
		rise_duration
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await right_tween.finished
	floating = true

func exit_overcharge() -> void:
	floating = false

	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		left_rock,
		"position:y",
		rock_height - rise_distance,
		rise_duration
	)

	tween.tween_property(
		right_rock,
		"position:y",
		rock_height - rise_distance,
		rise_duration
	)

	await tween.finished
	visible = false

	
func _on_shield_state_changed(value) -> void:
	if value == 0:
		exit_overcharge()
	elif value == 1:
		enter_overcharge()

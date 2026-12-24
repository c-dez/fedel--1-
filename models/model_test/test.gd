extends Node3D

@onready var face_material: StandardMaterial3D = $test/rig/Skeleton3D/head.get_surface_override_material(1)
var faces: Dictionary = {
	'idle': Vector3.ZERO,
	'happy': Vector3(.25, 0, 0),
	'mad': Vector3(.5, 0, 0),
	'wink': Vector3(.75, 0, 0)
	
}
func face_wink(value):
	face_material.uv1_offset = value


var faces_array: Array = [
	.0, 0.25, .5, .75
]

func _ready() -> void:
	# change_face_test(faces['idle'])
	pass
var index = 0
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed('lmb'):
		if index > faces_array.size() - 1:
			index = 0
		
		change_face_test(faces_array[index])
		index += 1


	pass


func change_face_test(value):
	# face_material.uv1_offset = value
	face_material.uv1_offset = Vector3(value, 0, 0)

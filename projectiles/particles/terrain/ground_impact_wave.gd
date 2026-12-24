extends Node3D


@onready var ring: MeshInstance3D = $MeshInstance3D

var duration := 0.35
var elapsed := 0.0

func _ready() -> void:
	ring.scale = Vector3(.2, .2, .2)


func _process(delta: float) -> void:
	elapsed += delta

	var t := clampf(elapsed / duration, 0.0, 1.0)

	ring.scale = Vector3.ONE * lerpf(.2, 2.5, t)

	var material:= ring.get_active_material(0) as StandardMaterial3D

	if material:
		material.albedo_color.a = 1.0 - t

	if t >= 1.0:
		queue_free() 
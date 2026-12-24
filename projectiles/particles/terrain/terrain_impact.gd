extends Node3D


@onready var particles :GPUParticles3D = $GPUParticles3D

func _ready() -> void:
	particles.finished.connect(queue_free)
	particles.emitting = true

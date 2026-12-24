extends CharacterBody3D


# @onready var fireball:PackedScene = preload('res://projectiles/fireball/fireball.tscn')
@onready var base: PackedScene = preload('res://projectiles/base_projectile/base_projectile.tscn')

@onready var timer = $Timer
@onready var origin = $Origin

@export var activated := false


func _ready() -> void:
	timer.connect('timeout', _on_timer_timeout)
	# timer.autostart = activated


func _process(_delta: float) -> void:
	pass

func _on_timer_timeout():
	timer.start()
	var f :BaseProjectile= base.instantiate()
	origin.add_child(f)
	f.speed = 20
	f.damage = 1
	f.launch(-origin.global_transform.basis.z)

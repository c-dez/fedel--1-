extends BaseEnemyBody

@export_group('unique stats')
@export var charge_speed := 18.
@export var charge_duration := .5
@export var charge_cooldown := 2.
@export var charge_range := 7.

# var attack_range = 10.

var is_charging := false
var charge_timer := 0.
var cooldown_timer := 0.
var charge_dir := Vector3.ZERO


func _ready() -> void:
    super._ready()
  


func _physics_process(delta: float) -> void:
    super._physics_process(delta)


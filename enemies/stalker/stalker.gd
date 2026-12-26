extends BaseEnemyBody

@export_group('Charge attack')
@export var charge_speed := 18.
@export var charge_range := 7.
@export var charge_perpare_time := 0.6
@export var charge_duration := .5
@export var charge_recovery := 2.

var charge_direction := Vector3.ZERO
var charge_timer := 0.0

enum ChargeState {
    none,
    preparing,
    charging,
    recovery
}

var charge_state := ChargeState.none


func _ready() -> void:
    super._ready()
  

func _physics_process(delta: float) -> void:
    super._physics_process(delta)

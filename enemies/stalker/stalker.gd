extends BaseEnemyBody

@export_group('Charge attack')
@export var charge_speed := 18.
@export var charge_range := 7.
@export var charge_prepare_time := 0.6
@export var charge_duration := .5
@export var charge_recovery := 2.

@export var recovery_time := 2.0

var charge_direction := Vector3.ZERO
var charge_timer := 0.0

enum ChargeState {
    none,
    preparing,
    charging,
    recovery
}

var charge_state := ChargeState.none

func on_attack_player(target: Node3D) -> void:
    if charge_state != ChargeState.none:
        return


    charge_direction = target.global_position - global_position
    charge_direction.y = 0.0
    charge_direction = charge_direction.normalized()

    charge_timer = charge_prepare_time
    charge_state = ChargeState.preparing


func _ready() -> void:
    super._ready()
  

func _physics_process(delta: float) -> void:
    super._physics_process(delta)

    if charge_state == ChargeState.none:
        return

    charge_timer -= delta

    match charge_state:
        ChargeState.preparing:
            velocity.x = 0.0
            velocity.z = 0.0
            
            if charge_timer <= 0.0:
                charge_state = ChargeState.charging

                charge_timer = charge_duration
        ChargeState.charging:
            velocity.x = charge_direction.x * charge_speed
            velocity.z = charge_direction.z * charge_speed
            if charge_timer <= 0.0:
                charge_state = ChargeState.recovery
                charge_timer = recovery_time
        ChargeState.recovery:
                velocity.x = 0.0
                velocity.z = 0.0

                if charge_timer <= 0.0:
                    charge_state = ChargeState.none
                    state = State.idle
                
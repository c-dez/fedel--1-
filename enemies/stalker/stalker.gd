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

@onready var attack_area: Area3D = $AttackArea
var has_hit_player: bool = false


func _ready() -> void:
    super._ready()
    attack_area.body_entered.connect(_on_attack_area_body_entered)
  

func _physics_process(delta: float) -> void:
    super._physics_process(delta)

    if charge_state == ChargeState.none:
        return

    charge_timer -= delta

    match charge_state:
        ChargeState.preparing:
            velocity.x = 0.0
            velocity.z = 0.0

            if is_instance_valid(player):
                set_charge_direction(delta, 0.5)

            if charge_timer <= 0.0:
                charge_state = ChargeState.charging
                charge_duration = randf_range(charge_duration,charge_duration + 1.)
                charge_timer = charge_duration

                has_hit_player = false
                attack_area.monitoring = true
        ChargeState.charging:
            velocity.x = charge_direction.x * charge_speed
            velocity.z = charge_direction.z * charge_speed
            if charge_timer <= 0.0:
                charge_state = ChargeState.recovery
                charge_timer = recovery_time

                attack_area.monitoring = false
                defense_mult = 0.5
        ChargeState.recovery:
                velocity.x = 0.0
                velocity.z = 0.0


                if charge_timer <= 0.0:
                    defense_mult = 1.0
                    charge_state = ChargeState.none
                    state = State.idle


func _on_attack_area_body_entered(body: Player) -> void:
    if charge_state != ChargeState.charging:
        return

    if has_hit_player:
        return

    if body.is_in_group('player'):
        body.health.take_damage(
            roundi(atk_damage * damage_mult)
        )
        has_hit_player = true


func on_attack_player(_target: Node3D) -> void:
    if charge_state != ChargeState.none:
        return


    # charge_direction = target.global_position - global_position
    # charge_direction.y = 0.0
    # charge_direction = charge_direction.normalized()

    charge_timer = charge_prepare_time
    charge_state = ChargeState.preparing

func set_charge_direction(delta: float, overshoot_distance: float = 0.0) -> void:
    var direction
    var player_forward := -player.global_transform.basis.z
    var target_position := player.global_position + player_forward * overshoot_distance

    direction = target_position - global_position
    direction.y = 0.0

    if direction.length_squared() > 0.1:
        charge_direction = direction.normalized()

        var target_angle = atan2(
            charge_direction.x,
            charge_direction.z
        )

        rotation.y = lerp_angle(
            rotation.y,
            target_angle,
            rotation_speed * 2 * delta
        )

  

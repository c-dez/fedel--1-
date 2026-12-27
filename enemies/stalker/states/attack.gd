extends State

@onready var sm: StalkerStateMachine = get_parent()

enum ChargeState {
    none,
    preparing,
    charging,
    recovery
}

var charge_state := ChargeState.none
var player_direction: Vector3
var charge_timer: float = 0.

func enter() -> void:
    print(self)
    charge_timer = sm.stalker.charge_prepare_time
    set_player_direction()
    charge_state = ChargeState.preparing


func physics_process(_delta: float) -> void:
    charge_attack(_delta)


func charge_attack(delta: float) -> void:
    if charge_state == ChargeState.none:
        return

    charge_timer -= delta
    print(charge_state)
    match charge_state:
        ChargeState.preparing:
            sm.stalker.velocity.x = 0.
            sm.stalker.velocity.z = 0.
            set_player_direction()
            sm.stalker.face_target(delta)

            if charge_timer <= 0.:
                charge_state = ChargeState.charging

                sm.stalker.has_hit_player = false
                sm.stalker.attack_area.monitoring = true

                charge_timer = randf_range(sm.stalker.charge_duration, 1.5)

        ChargeState.charging:
            sm.stalker.velocity.x = player_direction.x * sm.stalker.charge_speed
            sm.stalker.velocity.z = player_direction.z * sm.stalker.charge_speed

            if charge_timer <= 0.:
                charge_state = ChargeState.recovery

                sm.stalker.attack_area.monitoring = false
                sm.stalker.defense_mult = 0.8
                charge_timer = sm.stalker.recovery_time

        ChargeState.recovery:
            sm.stalker.velocity.x = 0.
            sm.stalker.velocity.z = 0.

            if charge_timer <= 0.:
                sm.stalker.defense_mult = 1.
                charge_state = ChargeState.none
                change_state_to.emit(self, 'idle')
        

func set_player_direction() -> void:
    player_direction = sm.stalker.player.global_position - sm.stalker.global_position
    player_direction = player_direction.normalized()

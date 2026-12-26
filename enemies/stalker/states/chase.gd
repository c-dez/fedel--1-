extends State
# Chase state


@onready var sm:StalkerStateMachine = get_parent()

const CHASE_FRAMES:= 15.0
var _chase_frames := 0.0

func enter() -> void:
    # print(self)
    pass


func physics_process(_delta: float) -> void:
    if sm.stalker.player == null:
        change_state_to.emit(self, 'idle')

    
    if sm.stalker.global_position.distance_to(sm.stalker.player.global_position) <= sm.stalker.atk_range:
        change_state_to.emit(self, 'attack')
        return

    _chase_frames += 1

    if _chase_frames >= CHASE_FRAMES:

        sm.stalker.navigation.target_position = sm.stalker.player.global_position

        var next_position = sm.stalker.navigation.get_next_path_position()

        var direction :Vector3= next_position - sm.stalker.global_position
        direction.y = 0.0
        direction = direction.normalized()

        if direction.length_squared() >= 0.1:
            sm.stalker.velocity.x = direction.x * sm.stalker.move_speed
            sm.stalker.velocity.z = direction.z * sm.stalker.move_speed

            var target_angle := atan2(
                direction.x,
                direction.z
            )

            sm.stalker.rotation.y = lerp_angle(
                sm.stalker.rotation.y,
                target_angle,
                sm.stalker.rotation_speed * _delta
            )

        _chase_frames = CHASE_FRAMES


func exit() ->void:
    sm.stalker.velocity.x = 0.
    sm.stalker.velocity.z = 0.

    sm.stalker.navigation.target_position = sm.stalker.global_position

    _chase_frames = 0.
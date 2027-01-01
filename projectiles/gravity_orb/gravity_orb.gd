extends Area3D
class_name GravityOrb

@export_group("Stats")
@export var damage: int = 10
@export var speed: float = 12.0
@export var lifetime: float = 8.0

@export_group("Homing")
@export var homing_strength: float = 2.0
@export var homing_duration: float = 4.0

var velocity := Vector3.ZERO
var shooter: Node3D = null
var target: Node3D = null
var launched := false
var homing_timer := 0.0
# #----
# @export_group('Gravity Pull')
# @export var pull_duration := .08
# @export var pull_speed := 12.
# #------
# @export_group('gravity Launch')
# @export var launch_force := 18.
# @export var launch_up_force := 7.

# var affected_body: CharacterBody3D = null
# var effect_active := false
# var effect_timer := 0.
# var controlador: Node3D = null
#-----


func _ready() -> void:
    top_level = true

    body_entered.connect(_on_body_entered)

    get_tree().create_timer(lifetime).timeout.connect(
        _on_lifetime_timeout
    )

func launch(
    direction: Vector3,
    source: Node3D = null,
    target_node: Node3D = null
) -> void:
    shooter = source
    target = target_node

    velocity = direction.normalized() * speed
    homing_timer = homing_duration

    launched = true


func _physics_process(delta: float) -> void:
    # if effect_active:
    #     apply_gravity_pull(delta)
    #     return

    if not launched:
        return

    if homing_timer > 0.0 and is_instance_valid(target):
        homing_timer -= delta

        var desired_direction = (
            target.global_position - global_position
        ).normalized()

        var current_direction = velocity.normalized()

        var new_direction = current_direction.slerp(
            desired_direction,
            homing_strength * delta
        ).normalized()

        velocity = new_direction * speed

    global_position += velocity * delta


# func apply_gravity_pull(delta: float) -> void:
#     if not is_instance_valid(affected_body):
#         queue_free()
#         return

#     effect_timer -= delta

#     var direction := (
#         global_position - affected_body.global_position
#     ).normalized()

#     affected_body.velocity = direction * pull_speed
#     affected_body.move_and_slide()

#     if effect_timer <= 0.:
#         launch_player()

        
# func launch_player() -> void:
#     effect_active = false

#     if not is_instance_valid(affected_body):
#         queue_free()
#         return

#     var direction := (
#         affected_body.global_position - global_position
#     ).normalized()

#     affected_body.velocity = (
#         direction * launch_force + Vector3.UP * launch_up_force
#     )

#     queue_free()

    
func _on_body_entered(body: Node3D) -> void:
    if body == shooter:
        return

    if body.is_in_group("player"):
        body.health.take_damage(damage)
        body.enter_special_state()

        # affected_body = body
        # effect_active = true
        # effect_timer = pull_duration

        # launched = false
        queue_free()
        return
       

    if body.is_in_group("terrain"):
        # que se mantenga por un tiempo
        queue_free()
        return

    if body.is_in_group("enemy"):
        body.health.take_damage(damage)
        # affected_body = body
        # effect_active = true
        # effect_timer = pull_duration

        # launched = false
        if body.has_method('enter_special_state'):
            body.enter_special_state(shooter)

        queue_free()
        return

func _on_lifetime_timeout() -> void:
    queue_free()

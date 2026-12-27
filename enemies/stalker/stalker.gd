extends BaseEnemyBody
class_name Stalker

@export_group('Charge attack')
@export var charge_speed := 18.
@export var charge_range := 7.
@export var charge_prepare_time := 0.6
@export var charge_duration := .5
@export var charge_recovery := 2.

@export var recovery_time := 2.0


@onready var attack_area: Area3D = $AttackArea
var has_hit_player: bool = false


func _ready() -> void:
    super._ready()
    attack_area.body_entered.connect(_on_attack_area_body_entered)
  

func _physics_process(delta: float) -> void:
    super._physics_process(delta)

    
func _on_attack_area_body_entered(body: Player) -> void:
    if has_hit_player:
        return

    if body.is_in_group('player'):
        body.health.take_damage(
            roundi(atk_damage * damage_mult)
        )
        has_hit_player = true


# func set_charge_direction(delta: float, overshoot_distance: float = 0.0) -> void:
#     var direction
#     var player_forward := -player.global_transform.basis.z
#     var target_position := player.global_position + player_forward * overshoot_distance

#     direction = target_position - global_position
#     direction.y = 0.0

#     if direction.length_squared() > 0.1:
#         charge_direction = direction.normalized()

#         var target_angle = atan2(
#             charge_direction.x,
#             charge_direction.z
#         )

#         rotation.y = lerp_angle(
#             rotation.y,
#             target_angle,
#             rotation_speed * 2 * delta
#         )

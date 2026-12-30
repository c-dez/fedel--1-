extends Area3D
class_name BaseProjectile


@export_group('Stats')
@export var damage: int = 10
@export var speed: float = 25
@export var lifetime: float = 5.0

@export_group('physics')
@export var use_gravity: bool = true
@export var gravity_strenght: float = 10.0
@export var initial_vertical_velocity: float = 0.0

var velocity := Vector3.ZERO
var shooter: Node = null
var launched: bool = false
# particles
const TERRAIN_IMPACT: PackedScene = preload('res://projectiles/particles/terrain/terrain_impact.tscn')

const IMPACT_WAVE: PackedScene = preload('res://projectiles/particles/terrain/ground_impact_wave.tscn')

# var collision_mask = 

func _ready() -> void:
    top_level = true
    body_entered.connect(_on_body_entered)
    area_entered.connect(_on_area_entered)
    get_tree().create_timer(lifetime).timeout.connect(_on_lifetime_timeout)


func _physics_process(delta: float) -> void:
    if not launched:
        return

    if use_gravity:
        velocity.y -= gravity_strenght * delta

    global_position += velocity * delta

    pass
   
    
func launch(
    direction: Vector3,
    _gravity:bool = true,
    source: Node3D = null,
    speed_override: float = -1.0,
) -> void:
    shooter = source
    use_gravity = _gravity

    var projectile_speed = speed if speed_override < 0.0 else speed_override

    velocity = direction.normalized() * projectile_speed

    velocity.y += initial_vertical_velocity

    launched = true

    
func _on_body_entered(body: Node3D) -> void:

    if body == shooter:
        return


    if body.is_in_group('enemy'):
        if is_instance_valid(body.health) :

            body.health.take_damage(damage)
            spawn_terrain_impact()

            queue_free()

    if body.is_in_group('player'):
        # print('player hit')
        body.health.take_damage(damage)
        spawn_terrain_impact()
        queue_free()


    if body.is_in_group('terrain'):
        spawn_terrain_impact()
        spawn_wave_impact()
        queue_free()


func spawn_terrain_impact() -> void:
    var impact = TERRAIN_IMPACT.instantiate()
    get_tree().current_scene.add_child(impact)
    impact.global_position = global_position


func spawn_wave_impact() -> void:
    var wave: Node3D = IMPACT_WAVE.instantiate()
    get_tree().current_scene.add_child(wave)
    wave.global_position = global_position


func _on_area_entered(area: Area3D):
    if area.is_in_group('enemy'):
        print('area entered: ', area.name)

    spawn_terrain_impact()

    pass

func _on_lifetime_timeout():
    # call_deferred('queue_free')
    queue_free()
    pass

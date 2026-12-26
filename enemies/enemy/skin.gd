extends MeshInstance3D
class_name SkinEnemy


@export_group('Hit flash')
@export var flash_duration := 0.2
@export var flash_color := Color.RED

@export var original_material: Material
var flash_material: StandardMaterial3D
var flash_tween: Tween

@onready var health:HealthComponent = owner.get_node('HealthComponent')


func _ready() -> void:
    original_material = get_active_material(0)
    flash_material = original_material.duplicate() as StandardMaterial3D
    set_surface_override_material(0, flash_material)

    health.connect('took_damage', _on_took_damage)


func play_hit_flash() -> void:
    if flash_tween and flash_tween.is_running():
        flash_tween.kill()

    flash_material.albedo_color = flash_color

    flash_tween = create_tween()

    flash_tween.tween_property(
        flash_material,
        'albedo_color',
        original_material.albedo_color,
        flash_duration
    )

func _on_took_damage()->void:
    play_hit_flash()

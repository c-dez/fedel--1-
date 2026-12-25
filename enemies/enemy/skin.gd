extends MeshInstance3D


@export_group('Hit flash')
@export var flash_duration := 0.2
@export var flash_color := Color.WHITE

@export var original_material: Material
var flash_material: StandardMaterial3D
var flash_tween: Tween


func _ready() -> void:
	original_material = get_active_material(0)
	flash_material = original_material.duplicate() as StandardMaterial3D
	set_surface_override_material(0, flash_material)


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

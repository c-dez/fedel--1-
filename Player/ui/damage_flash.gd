extends ColorRect

var flash_tween: Tween


func _ready() -> void:
	owner.get_node('Health').took_damage.connect(_on_took_damage)


func _on_took_damage() -> void:
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()

	color.a = .35

	flash_tween = create_tween()

	flash_tween.tween_property(
		self,
		'color:a',
		0.0,
		0.3
	)

extends Control


@onready var health_label: Label = $HealthLabel


func _ready() -> void:
	owner.get_node('Health').health_changed.connect(_on_health_changed)


func update_health(current: int, _max: int) -> void:
	health_label.text = str(roundi(current))


func _on_health_changed(current: int, maximum: int) -> void:
	update_health(current, maximum)
	pass

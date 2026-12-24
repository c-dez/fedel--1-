extends Node
class_name ShieldControl


@onready var shield_component :Node3D = owner.get_node('ShieldComponent')


func _process(_delta: float) -> void:
	if Input.is_action_pressed('e'):
		shield_component.activate_shield_overcharge()

	shield_component.activate_shield()

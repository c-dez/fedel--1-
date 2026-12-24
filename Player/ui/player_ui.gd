extends CanvasLayer


@onready var power_label :Label = $MarginContainer/VBoxContainer/PowerLabel
@onready var power_bar: ProgressBar = $MarginContainer/VBoxContainer/ProgressBar
@onready var max_charge: float = owner.get_node('ShieldComponent').max_charge

func _ready() -> void:
	owner.get_node('ShieldComponent').connect('energy_changed', update_power)
	power_bar.max_value = max_charge
	power_label.text = str(0)


	
func update_power(value: int) -> void:
	power_bar.value = clampi(value, 0, int(max_charge))
	power_label.text = str(roundi(power_bar.value))
	if power_bar.value < 100:
		power_bar.modulate = Color.WHITE
		power_label.modulate = Color.WHITE
	elif power_bar.value < 150.:
		power_bar.modulate = Color.ORANGE
		power_label.modulate = Color.ORANGE

	# print(power_bar.value)

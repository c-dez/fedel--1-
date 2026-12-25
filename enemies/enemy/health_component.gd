extends Node
class_name HealthComponent

#usado para enemigos, player usa uno independiente
signal took_damage
signal died

@export var max_health: int = 100
var current_health: int = 0

func _ready() -> void:
	current_health = max_health

	# took_damage.connect(_on_took_damage)
	died.connect(_on_died)

func take_damage(ammount: int) -> void:
	# if current_health <= 0:
	# 	return
	took_damage.emit()
	var new_amount = ammount * owner.defense_mult
	current_health = maxi(current_health - new_amount, 0)

	if current_health <= 0:
		died.emit()


# func _on_took_damage() -> void:
# 	pass

	
func _on_died() -> void:
	owner.queue_free()
	pass
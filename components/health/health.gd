extends Node
class_name HealthPlayer


signal health_changed(current: int, maximum: int)
signal died
signal took_damage

@onready var timer := Timer.new()
var timer_duration: float = 1
var is_invincible: bool = false


@onready var max_health: int = owner.max_health
var current_health: int = 0

func _ready() -> void:
    current_health = max_health
    health_changed.emit(current_health, max_health)

    died.connect(_on_died)


    add_child(timer)
    timer.autostart = false
    timer.one_shot = true
    timer.timeout.connect(_on_timeout)

    took_damage.connect(_on_took_damage)


func take_damage(ammount: int) -> void:
    if is_invincible:
        return

    current_health = maxi(current_health - ammount, 0)

    health_changed.emit(current_health, max_health)

    took_damage.emit()

    if current_health <= 0:
        died.emit()


func _on_died() -> void:
    print(owner.name, ' died')


func _on_timeout() -> void:
    is_invincible = false
    pass

func _on_took_damage() -> void:
    if is_invincible:
        return

    is_invincible = true
    timer.start(timer_duration)

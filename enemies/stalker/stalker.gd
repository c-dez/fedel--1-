extends BaseEnemyBody


func _ready() -> void:
    super._ready()
    print(health.max_health)


func _physics_process(delta: float) -> void:
    super._physics_process(delta)
extends RayCast3D
class_name ShootController

signal ammo_changed(_current_ammo:int)
# TODO: mostrar ammo en UI
@export var magazine_capacity: int = 15
@export var fire_rate: float = .5
@export var reload_time: float = 1.5

var current_ammo: int = 0
var can_shoot: bool = true
var is_reloading: bool = false

var collision_point := Vector3.ZERO

@onready var camera: Camera3D = $'../FPCamera'
@onready var muzzle: Node3D = $'../Muzzle'

func _ready() -> void:
    current_ammo = magazine_capacity


func _process(_delta: float) -> void:
    global_position = camera.global_position
    global_rotation = camera.global_rotation

    if is_colliding():
        collision_point = get_collision_point()
        muzzle.look_at(collision_point, Vector3.UP)


func try_shoot() -> bool:
    if is_reloading:
        return false
    
    if not can_shoot:
        return false

    if current_ammo <= 0:
        reload()
        return false

    current_ammo -= 1
    ammo_changed.emit(current_ammo)
    can_shoot = false
    get_tree().create_timer(fire_rate).timeout.connect(
        func():
            can_shoot = true
    )

    return true


func reload() -> void:
    if is_reloading:
        return
    
    is_reloading = true
    can_shoot = false

    await get_tree().create_timer(reload_time).timeout

    current_ammo = magazine_capacity
    ammo_changed.emit(current_ammo)
    is_reloading = false
    can_shoot = true


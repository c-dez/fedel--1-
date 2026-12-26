extends CharacterBody3D

# BORRAR
@export_group('Move')
@export var move_speed := 6.
@export var rotation_speed := 8.

@export_group('Charge')
@export var charge_speed := 18.
@export var charge_duration := .5
@export var charge_cooldown := 2.
@export var charge_range := 7.

var is_charging := false
var charge_timer := 0.
var cooldown_timer := 0.
var charge_dir := Vector3.ZERO

var player: CharacterBody3D = null

@onready var nav: NavigationAgent3D = $NavigationAgent3D
@onready var detection_area: Area3D = $DetectionArea
@onready var health:HealthComponent = $HealthComponent


func _ready() -> void:
    detection_area.connect('body_entered', _on_detection_area_body_entered)
    detection_area.connect('body_exited', _on_detection_area_body_exited)

func _physics_process(_delta: float) -> void:
    idle()

    move_and_slide()
    pass


func idle() -> void:
    if player == null or not is_instance_valid(player):
        velocity.x = 0.
        velocity.z = 0.

        return


func chase_player(delta: float) -> void:
    nav.target_position = player.global_position

    var next_position = nav.get_next_path_position()
    var direction: Vector3 = (next_position - global_position).normalized()
    direction.y = .0

    if direction.length_squared() > .1:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed

        var target_angle := atan2(direction.x, direction.z)

        rotation.y = lerp_angle(
            rotation.y,
            target_angle,
            rotation_speed * delta
        )

    else:
        velocity.x = 0.
        velocity.z = 0.


#signals
func _on_detection_area_body_entered(body:Node3D)->void:
    if body.is_in_group('player'):
        player = body
    pass


func _on_detection_area_body_exited(body:Node3D)->void:
    if body.is_in_group('player'):
        player = null
    pass
extends CharacterBody3D

@export var follow_distance := 3.
@export var support_range := 12.
@export var move_speed := 4.

var player: CharacterBody3D = null
var current_ally: CharacterBody3D = null

@onready var nav: NavigationAgent3D = $NavigationAgent3D
@onready var detection_area: Area3D = $DetectionArea

func _ready() -> void:
	detection_area.connect("body_entered", _on_detection_area_body_entered)
	detection_area.connect("body_exited", _on_detection_area_body_exited)


func follow_ally() -> void:
	nav.target_position = get_support_position()

	if not nav.is_navigation_finished():
		var next_position = nav.get_next_path_position()
		var direction: Vector3 = next_position - global_position
		direction.y = 0.0
		direction = direction.normalized()
		
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed

	move_and_slide()


func get_support_position() -> Vector3:
	var direction = current_ally.global_position - player.global_position
	direction.y = 0.0
	direction = direction.normalized()

	return current_ally.global_position + direction * follow_distance


#------
func _on_detection_area_body_entered(body: Node3D) -> void:
	if body.is_in_group('player'):
		player = body
		return

	if body.is_in_group('enemy') and body != self:
		if body.has_method('apply_suport_buff'):
			if current_ally == null:
				select_ally(body)

				
func _on_detection_area_body_exited(body: Node3D) -> void:
	if body == player:
		player = null

func select_ally(ally: CharacterBody3D) -> void:
	if not is_instance_valid(ally):
		return

	current_ally = ally
	current_ally.apply_suport_buff()

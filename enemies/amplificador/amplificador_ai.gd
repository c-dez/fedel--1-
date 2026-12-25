extends CharacterBody3D

@export var follow_distance := 3.
@export var support_range := 12.
@export var move_speed := 4.

var defense_mult :=1.
var player: CharacterBody3D = null
var current_ally: CharacterBody3D = null

@onready var nav: NavigationAgent3D = $NavigationAgent3D
@onready var detection_area: Area3D = $DetectionArea
@onready var health:HealthComponent = $HealthComponent

var ally_search_frames: int = 15
var ally_search_counter: int = 0
func _ready() -> void:
	detection_area.connect("body_entered", _on_detection_area_body_entered)
	detection_area.connect("body_exited", _on_detection_area_body_exited)


func _physics_process(_delta: float) -> void:
	validate_ally()
	follow_ally()
	# ejecuta cada ally_search_frames
	if current_ally == null:
		ally_search_counter += 1
		if ally_search_counter >= ally_search_frames:
			ally_search_counter = 0
			find_new_ally()


	move_and_slide()
	

#-------------



func follow_ally() -> void:
	if not is_instance_valid(current_ally):
		return

	if not is_instance_valid(player):
		return

	nav.target_position = get_support_position()

	if nav.is_navigation_finished():
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
		return

	var next_position = nav.get_next_path_position()
	var direction: Vector3 = next_position - global_position
	direction.y = 0.0
	direction = direction.normalized()
	
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed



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

#----------------------

func find_new_ally() -> void:
	for body in detection_area.get_overlapping_bodies():
		if body == self:
			continue

		# if not body.is_in_group('enemy'):
		# 	continue

		# if not body.has_method('apply_support_buff'):
		# 	continue

		# if body.health.current_health <= 0:
		# 	continue
			
		if body.is_in_group('enemy'):
			select_ally(body)
			return
		

func select_ally(ally: CharacterBody3D) -> void:
	print('select')
	if not is_instance_valid(ally):
		return


	if not ally.has_method('apply_support_buff'):
		return

	if ally.health.current_health <= 0:
		return

	current_ally = ally
	current_ally.apply_suport_buff()
	
func validate_ally() -> void:
	if not is_instance_valid(current_ally):
		current_ally = null
		return

	if current_ally.health.current_health <= 0:
		current_ally.remove_support()
		current_ally = null
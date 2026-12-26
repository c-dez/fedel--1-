extends CharacterBody3D

@export var follow_distance := 5.
@export var support_range := 12.
@export var move_speed := 4.

var defense_mult := 1.
var player: CharacterBody3D = null
var current_ally: CharacterBody3D = null

@onready var nav: NavigationAgent3D = $NavigationAgent3D
@onready var detection_area: Area3D = $DetectionArea
@onready var health: HealthComponent = $HealthComponent

@onready var support_visual: MeshInstance3D = $SupportVisual
var ally_search_frames: int = 15
var ally_search_counter: int = 0
func _ready() -> void:
    detection_area.connect("body_entered", _on_detection_area_body_entered)
    detection_area.connect("body_exited", _on_detection_area_body_exited)
    health.died.connect(_on_died)


func _physics_process(delta: float) -> void:
    # ejecuta cada ally_search_frames
    validate_ally()
    update_reposition(delta)
    follow_ally()
    # support_visual.target = current_ally.head_marker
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

#-----------------
var lateral_offset := 5.
var min_reposition_time := 2.0
var max_reposition_time := 4.0

var reposition_timer := 0.
var current_lateral_offset := 0.
func get_support_position() -> Vector3:
    support_visual.target = current_ally.head_target
    var direction = current_ally.global_position - player.global_position
    direction.y = 0.0
    direction = direction.normalized()

    # return current_ally.global_position + direction * follow_distance

    var lateral = Vector3(-direction.z, 0., direction.x)
    return current_ally.global_position + direction * follow_distance + lateral * current_lateral_offset

func update_reposition(delta: float) -> void:
    reposition_timer -= delta

    if reposition_timer <= 0.:
        current_lateral_offset = randf_range(
            - lateral_offset,
            lateral_offset
        )

        reposition_timer = randf_range(
            min_reposition_time,
            max_reposition_time
        )
        
#------
func _on_detection_area_body_entered(body: Node3D) -> void:
    if body.is_in_group('player'):
        player = body
        return

    if body.is_in_group('enemy') and body != self:
        if body.has_method('apply_suport_buff'):
            if current_ally == null:
                select_ally(body)

                
func _on_detection_area_body_exited(_body: Node3D) -> void:
    # if body == player:
    # 	player = null
    pass

#----------------------

func find_new_ally() -> void:
    for body in detection_area.get_overlapping_bodies():
        if body == self:
            continue

        if not body.is_in_group('enemy'):
            continue

        if not body.has_method('apply_support_buff'):
            continue

        if body.health.current_health <= 0:
            continue
            
        select_ally(body)
        return
        
    
func select_ally(ally: CharacterBody3D) -> void:
    if not is_instance_valid(ally):
        return


    if not ally.has_method('apply_support_buff'):
        return

    if ally.health.current_health <= 0:
        return

    current_ally = ally
    current_ally.apply_support_buff()
    player = current_ally.player
    
func validate_ally() -> void:
    if not is_instance_valid(current_ally):
        current_ally = null
        return

    if current_ally.health.current_health <= 10.:
        current_ally = null

func _on_died() -> void:
    if current_ally == null:
        return
    current_ally.remove_support_buff()

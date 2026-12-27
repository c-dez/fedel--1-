extends State

@onready var sm: StalkerStateMachine = get_parent()

# @export var approach_distance := 2.
@export var attack_distance := 5
@export var approach_speed := 5.
@export var attack_duration := 0.35
@export var recovery_duration := .8

@export var retreat_speed := 3.5
@export var retreat_distance := 1.5

var retreat_direction := Vector3.ZERO
var retreat_start_position := Vector3.ZERO


var attack_area: Area3D
var has_hit_player: bool
    
enum AttackPhase {
    approach,
    attack,
    recovery
}

var phase := AttackPhase.approach
var timer := 0.


func _ready() -> void:
    await get_tree().process_frame
    attack_area = sm.stalker.close_attack_area
    has_hit_player = sm.stalker.has_hit_player
    pass


func enter() -> void:
    phase = AttackPhase.approach
    timer = .0
    sm.stalker.has_hit_player = false
    sm.stalker.close_attack_area.monitoring = false

func exit() -> void:
    attack_area.monitoring = false
    sm.stalker.velocity.x = .0
    sm.stalker.velocity.z = .0


func physics_process(_delta: float) -> void:
    if not is_instance_valid(sm.stalker.player):
        change_state_to.emit(self, 'idle')
        return

    
    match phase:
        AttackPhase.approach:
            approach_player(_delta)

        AttackPhase.attack:
            execute_attack(_delta)

        AttackPhase.recovery:
            recovery(_delta)


func recovery(delta: float) -> void:
    var stalker := sm.stalker

    var distance := stalker.global_position.distance_to(retreat_start_position)

    if distance < retreat_distance:
        stalker.velocity.x = retreat_direction.x * retreat_speed
        stalker.velocity.z = retreat_direction.z * retreat_speed
    else:
        stalker.velocity.x = .0
        stalker.velocity.z = .0
        
    timer -= delta

    if timer <= .0:
        change_state_to.emit(self, 'idle')


func execute_attack(delta: float) -> void:
    timer -= delta
    sm.stalker.face_target(delta)
    if timer <= .0:
        attack_area.monitoring = false
        phase = AttackPhase.recovery
        timer = recovery_duration

        var direction := sm.stalker.global_position - sm.stalker.player.global_position
        direction.y = .0
        retreat_direction = direction.normalized()
        retreat_start_position = sm.stalker.global_position


func approach_player(delta: float) -> void:
    var stalker := sm.stalker
    var direction := stalker.player.global_position - stalker.global_position

    direction.y = .0
    
    var distance := direction.length()

    if distance <= attack_distance:
        stalker.velocity.x = .0
        stalker.velocity.z = .0
        phase = AttackPhase.attack
        timer = attack_duration
        attack_area.monitoring = true
        return

    direction = direction.normalized()

    stalker.velocity.x = direction.x * approach_speed
    stalker.velocity.z = direction.z * approach_speed

    stalker.face_target(delta)

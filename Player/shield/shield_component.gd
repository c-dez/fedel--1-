extends Node3D


signal energy_changed(value: float)
# signal shield_fully_charged

@export_group('Impact effect')
## mismo radio que ShieldArea
@export var shield_radius: float = 2.1
@export var impact_duration: float = .3
@export_group('shield charge')
@export var max_charge: float = 150
@export var overcharge_threshold: float = 100
@export var charge_per_hit: float = 20
@export_category('shield decay')
@export var overcharge_drain: float = 5.0

var charge: float = 0
var shield_active: bool = false

@onready var shield_visual: MeshInstance3D = $ShieldVisual
@onready var shield_area: Area3D = $ShieldArea
@onready var shield_material: ShaderMaterial = $ShieldVisual.get_active_material(0) as ShaderMaterial

@onready var sm: PlayerStateMachine = owner.get_node('StateMachine')


func _ready() -> void:
	shield_area.connect('area_entered', _on_shield_area_enter)

	
func _process(_delta: float) -> void:
	shield_visual.visible = shield_active
	shield_area.monitoring = shield_active
	shield_area.monitorable = shield_active

	
func _physics_process(delta: float) -> void:
	update_overcharge(delta)

	
func update_overcharge(delta: float) -> void:
	if sm.shield_state != sm.SHIELD_STATE.overcharge:
		return

	charge -= overcharge_drain * delta
	# charge = maxf(charge, 0.0)
	energy_changed.emit(charge)

	if charge <= 0.0:
		end_overcharge()
	

func end_overcharge() -> void:
	if sm.shield_state != sm.SHIELD_STATE.overcharge:
		return

	charge = 0.0
	# sm.shield_state = sm.SHIELD_STATE.normal
	sm.change_shield_state(sm.SHIELD_STATE.normal)
	create_overcharge_explosion()
	

func create_overcharge_explosion() -> void:
	print('shield component create_overcharge_explosion() ')

	
func activate_shield() -> void:
	if sm.shield_state == sm.SHIELD_STATE.normal:
		shield_active = Input.is_action_pressed('rmb')
	elif sm.shield_state == sm.SHIELD_STATE.overcharge:
		shield_active = true
	

func activate_shield_overcharge() -> void:
	if sm.shield_state != sm.SHIELD_STATE.normal:
		return

	if charge < overcharge_threshold:
		return

	sm.change_shield_state(sm.SHIELD_STATE.overcharge)
	# sm.shield_state = sm.SHIELD_STATE.overcharge


func _on_shield_area_enter(projectile: Area3D) -> void:
	if shield_active == false:
		return
	

	charge = minf(
		charge + charge_per_hit, # TODO: charge_per_hit debe ser obtenido desde el projectile
		max_charge
	)
	energy_changed.emit(charge)

	# shield overload
	update_shield_visual()

	# evitar que se emita constantemente
	# var previus_energy := charge
	# if previus_energy < max_charge and charge >= max_charge:
	# 	shield_fully_charged.emit()

	create_impact_effect(projectile)
	projectile.call_deferred('queue_free')

	# shatter shield
	if charge >= max_charge:
		# shatter_shield()
		pass
	pass


# impact effect
func create_impact_effect(projectile: Area3D) -> void:
	# Convertimos la posición del proyectil a coordenadas locales
	var local_hit: Vector3 = to_local(projectile.global_position)
	var direction := local_hit.normalized()

	if direction.is_zero_approx():
		direction = Vector3.FORWARD

	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()

	torus.inner_radius = 0.1
	torus.outer_radius = 0.12
	ring.mesh = torus

	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.5, 0.2, 1.0, 0.9)
	material.emission_enabled = true
	material.emission = Color(0.4, 0.1, 1.0)
	material.emission_energy_multiplier = 3.0

	ring.material_override = material

	add_child(ring)

	# Colocamos el anillo en la superficie de la esfera
	ring.position = direction * shield_radius

	# La normal del TorusMesh apunta hacia Z
	ring.quaternion = Quaternion(Vector3.UP, direction)

	ring.scale = Vector3.ONE * 0.1

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(ring, "scale", Vector3.ONE * 1.5, impact_duration)
	tween.tween_property(material, "albedo_color:a", 0.0, impact_duration)

	tween.chain().tween_callback(ring.queue_free)


# shield overload shader

func update_shield_visual() -> void:
	var _charge := charge / max_charge
	shield_material.set_shader_parameter(
		'overload',
		_charge
	)

#-------

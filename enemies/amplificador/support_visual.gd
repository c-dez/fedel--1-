extends MeshInstance3D

@export var beam_color := Color(.3, .8, 1.)
@export var beam_width := 0.04
@export var segments := 12
@export var noise_strenght := 0.18
@export var noise_speed := 12.

var origin: Node3D = self
var target: Node3D

var beam_mesh: ImmediateMesh
var beam_material: StandardMaterial3D

func _ready() -> void:
	beam_mesh = ImmediateMesh.new()
	mesh = beam_mesh

	beam_material = StandardMaterial3D.new()
	beam_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_material.albedo_color = beam_color
	beam_material.emission_enabled = true
	beam_material.emission = beam_color
	beam_material.emission_energy_multiplier = 3.

	material_override = beam_material

func _process(_delta: float) -> void:
	if not is_instance_valid(origin) or not is_instance_valid(target):
		visible = false
		return

	visible = true
	update_beam()


func update_beam()->void:
	beam_mesh.clear_surfaces()
	beam_mesh.surface_begin(Mesh.PRIMITIVE_LINES, beam_material)

	var start := to_local(origin.global_position)
	var finish := to_local(target.global_position)

	var direction := finish - start
	var side := direction.cross(Vector3.UP).normalized()

	if side.length_squared() < 0.01:
		side = direction.cross(Vector3.RIGHT).normalized()

	for i in range(segments):
		var t1 = float(i) / segments
		var t2 = float(i + 1) / segments

		var p1 = start.lerp(finish, t1)
		var p2 = start.lerp(finish, t2)

		#curvatura
		var curve = Vector3.UP * sin(PI * t1) * 1.5
		var curve2 = Vector3.UP * sin(PI * t2) * 1.5

		p1 += curve
		p2 += curve2


		if i > 0:
			p1 += side * randf_range(- noise_strenght, noise_strenght)
		if i + 1 < segments:
			p2 += side * randf_range(-noise_strenght, noise_strenght)

		beam_mesh.surface_add_vertex(p1)
		beam_mesh.surface_add_vertex(p2)

	beam_mesh.surface_end()


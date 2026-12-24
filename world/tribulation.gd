extends Node3D

signal finished(passed: bool)
var target
var ring: MeshInstance3D
var beam: MeshInstance3D
var point = Vector3.ZERO
var timer = 0.0
var waves = 0
var hits = 0
var flashing = false
var material_ring: StandardMaterial3D

func _ready() -> void:
	material_ring = StandardMaterial3D.new()
	material_ring.albedo_color = Color("e2bd70")
	material_ring.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_ring.emission_enabled = true
	material_ring.emission = Color("e5b665")
	var mesh = TorusMesh.new()
	mesh.inner_radius = 3.05
	mesh.outer_radius = 3.25
	mesh.rings = 48
	mesh.ring_segments = 8
	ring = MeshInstance3D.new()
	ring.mesh = mesh
	ring.material_override = material_ring
	add_child(ring)
	var bolt = CylinderMesh.new()
	bolt.top_radius = 0.25
	bolt.bottom_radius = 0.15
	bolt.height = 18.0
	beam = MeshInstance3D.new()
	beam.mesh = bolt
	var flash = StandardMaterial3D.new()
	flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash.albedo_color = Color("f3ecff")
	flash.emission_enabled = true
	flash.emission = Color("aeb6ff")
	beam.material_override = flash
	add_child(beam)
	prepare()

func prepare() -> void:
	point = target.global_position
	ring.global_position = point+Vector3(0,0.12,0)
	beam.global_position = point+Vector3(0,9,0)
	ring.show()
	beam.hide()
	flashing = false
	timer = 1.65

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	if target.paused_input:
		return
	timer -= delta
	if timer > 0:
		return
	if not flashing:
		flashing = true
		waves += 1
		ring.hide()
		beam.show()
		var distance = Vector2(target.global_position.x-point.x,target.global_position.z-point.z).length()
		if distance < 3.25:
			hits += 1
			State.data.hp = maxf(1.0,float(State.data.hp)-18.0)
			State.changed.emit()
		timer = 0.35
	elif waves >= 3:
		set_physics_process(false)
		finished.emit(hits < 2)
		queue_free()
	else:
		prepare()

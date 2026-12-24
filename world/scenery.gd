extends Node3D

const WATER = preload("res://world/shaders/spirit_water.gdshader")
const FALLS = preload("res://world/shaders/flowing_falls.gdshader")

func add_mesh(shape: Mesh, material: Material, position_local: Vector3) -> MeshInstance3D:
	var node = MeshInstance3D.new()
	node.mesh = shape
	node.material_override = material
	add_child(node)
	node.position = position_local
	return node

func material(color: Color, roughness: float = 0.8) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func make_pool(center: Vector3) -> void:
	var stone = material(Color("889997"))
	var base = CylinderMesh.new()
	base.top_radius = 5.35
	base.bottom_radius = 5.55
	base.height = 0.24
	base.radial_segments = 48
	add_mesh(base,stone,center + Vector3(0,0.12,0))
	var water = CylinderMesh.new()
	water.top_radius = 4.96
	water.bottom_radius = 4.96
	water.height = 0.025
	water.radial_segments = 64
	var water_mat = ShaderMaterial.new()
	water_mat.shader = WATER
	add_mesh(water,water_mat,center+Vector3(0,0.26,0))
	var rim = TorusMesh.new()
	rim.inner_radius = 4.94
	rim.outer_radius = 5.28
	rim.rings = 48
	rim.ring_segments = 8
	add_mesh(rim,stone,center+Vector3(0,0.28,0))
	var leaf = CylinderMesh.new()
	leaf.top_radius = 0.23
	leaf.bottom_radius = 0.22
	leaf.height = 0.018
	leaf.radial_segments = 12
	var leaf_mat = material(Color("507b59"),0.5)
	var petal_mat = material(Color("e2aeb8"),0.65)
	var petal = SphereMesh.new()
	petal.radius = 0.11
	petal.height = 0.22
	petal.radial_segments = 8
	petal.rings = 4
	var rng = RandomNumberGenerator.new()
	rng.seed = 5711
	for i in range(12):
		var angle = rng.randf_range(0,TAU)
		var distance = rng.randf_range(1.0,4.2)
		var p = center + Vector3(cos(angle)*distance,0.29,sin(angle)*distance)
		add_mesh(leaf,leaf_mat,p)
		if i % 3 == 0:
			for j in range(6):
				var a = TAU * float(j) / 6.0
				var flower = add_mesh(petal,petal_mat,p+Vector3(cos(a)*0.09,0.065,sin(a)*0.09))
				flower.scale = Vector3(0.45,0.55,0.8)
				flower.rotation.y = -a

func make_waterfall(position_local: Vector3, height: float, width: float, facing: float) -> void:
	var shape = QuadMesh.new()
	shape.size = Vector2(width,height)
	var m = ShaderMaterial.new()
	m.shader = FALLS
	var node = add_mesh(shape,m,position_local)
	node.rotation.y = facing

func _ready() -> void:
	make_pool(Vector3(-20,0,15))

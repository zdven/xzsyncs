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

func batch_boxes(positions: Array[Vector3], dimensions: Vector3, mat: Material) -> void:
	if positions.is_empty():
		return
	var shape = BoxMesh.new()
	shape.size = dimensions
	shape.material = mat
	var batch = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = shape
	batch.instance_count = positions.size()
	for i in range(positions.size()):
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,positions[i]))
	var node = MultiMeshInstance3D.new()
	node.multimesh = batch
	add_child(node)

func build_sect_approach() -> void:
	var limestone = material(Color("a8aaa5"),0.86)
	limestone.albedo_texture = preload("res://assets/textures/limestone_albedo.png")
	var dark_stone = material(Color("727e82"),0.9)
	var bronze = material(Color("ae9159"),0.4)
	bronze.metallic = 0.65
	var timber = material(Color("4b3930"),0.78)
	var amber = material(Color("eed29c"),0.5)
	amber.emission_enabled = true
	amber.emission = Color("e8aa60")
	amber.emission_energy_multiplier = 0.5
	var posts: Array[Vector3] = []
	var bases: Array[Vector3] = []
	var caps: Array[Vector3] = []
	var rails: Array[Vector3] = []
	var lower_rails: Array[Vector3] = []
	var lamps: Array[Vector3] = []
	for side in [-1.0,1.0]:
		for start in [-15.0,-3.0,9.0,21.0]:
			for j in range(4):
				var p = Vector3(side*4.7,0,start+float(j)*1.35)
				posts.append(p+Vector3.UP*0.48)
				bases.append(p+Vector3.UP*0.10)
				caps.append(p+Vector3.UP*0.94)
				if j < 3:
					rails.append(p+Vector3(0,0.70,0.675))
					lower_rails.append(p+Vector3(0,0.32,0.675))
			lamps.append(Vector3(side*5.15,0,start+4.7))
	batch_boxes(posts,Vector3(0.24,0.88,0.24),limestone)
	batch_boxes(bases,Vector3(0.40,0.19,0.40),dark_stone)
	batch_boxes(caps,Vector3(0.38,0.14,0.38),limestone)
	batch_boxes(rails,Vector3(0.20,0.17,1.35),limestone)
	batch_boxes(lower_rails,Vector3(0.16,0.14,1.35),limestone)
	for p in lamps:
		var stem = CylinderMesh.new()
		stem.top_radius = 0.075
		stem.bottom_radius = 0.12
		stem.height = 1.75
		stem.radial_segments = 8
		add_mesh(stem,timber,p+Vector3.UP*0.875)
		var glass = BoxMesh.new()
		glass.size = Vector3(0.29,0.42,0.29)
		add_mesh(glass,amber,p+Vector3.UP*1.95)
		var roof = CylinderMesh.new()
		roof.top_radius = 0.06
		roof.bottom_radius = 0.25
		roof.height = 0.20
		roof.radial_segments = 4
		var top = add_mesh(roof,bronze,p+Vector3.UP*2.26)
		top.rotation.y = PI*0.25
		var bottom = BoxMesh.new()
		bottom.size = Vector3(0.39,0.08,0.39)
		add_mesh(bottom,bronze,p+Vector3.UP*1.70)
	var ring_mesh = TorusMesh.new()
	ring_mesh.inner_radius = 2.38
	ring_mesh.outer_radius = 2.44
	ring_mesh.rings = 64
	ring_mesh.ring_segments = 6
	add_mesh(ring_mesh,bronze,Vector3(0,0.12,-18))
	var ring_small = TorusMesh.new()
	ring_small.inner_radius = 1.96
	ring_small.outer_radius = 2.0
	ring_small.rings = 64
	ring_small.ring_segments = 6
	add_mesh(ring_small,bronze,Vector3(0,0.13,-18))
	for i in range(8):
		var angle = TAU*float(i)/8.0
		var mark = BoxMesh.new()
		mark.size = Vector3(0.07,0.035,0.47)
		var node = add_mesh(mark,bronze,Vector3(sin(angle)*2.18,0.13,-18+cos(angle)*2.18))
		node.rotation.y = angle

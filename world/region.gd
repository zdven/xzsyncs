extends Node3D

const PINES = preload("res://assets/tree_pine.glb")
const BLOSSOMS = preload("res://assets/tree_blossom.glb")
const BAMBOO = preload("res://assets/bamboo.glb")
const CRYSTAL = preload("res://assets/crystal.glb")
const HOUSE = preload("res://assets/house.glb")
const PEAK = preload("res://assets/karst_1.glb")
const TEXTURE = preload("res://assets/textures/meadow_albedo.png")
const NORMAL = preload("res://assets/textures/meadow_normal.png")
const STONE = preload("res://assets/textures/limestone_albedo.png")
const STONE_NORMAL = preload("res://assets/textures/limestone_normal.png")
var region_id: int = 0
var seed_value: int = 0
var resources: Array[Node3D] = []
var rng = RandomNumberGenerator.new()

func elevation(x: float, z: float) -> float:
	var edge = clampf((80.0-absf(x))/15.0,0,1)*clampf((80.0-absf(z))/12.0,0,1)
	var path = smoothstep(3.0,14.0,absf(z))
	var hills = 1.5 + sin(x*0.056+region_id)*1.2 + cos(z*0.066-x*0.018)*1.1 + sin((x+z)*0.13)*0.35
	return edge*path*maxf(0.0,hills)*(1.5 if region_id == 2 else 1.0)

func surface() -> MeshInstance3D:
	var tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-80,80,4):
		for x in range(-80,80,4):
			for q in [Vector2(x,z),Vector2(x+4,z),Vector2(x,z+4),Vector2(x+4,z),Vector2(x+4,z+4),Vector2(x,z+4)]:
				var normal = Vector3(elevation(q.x-0.1,q.y)-elevation(q.x+0.1,q.y),0.2,elevation(q.x,q.y-0.1)-elevation(q.x,q.y+0.1)).normalized()
				tool.set_normal(normal)
				tool.set_uv(q/4.0)
				tool.add_vertex(Vector3(q.x,elevation(q.x,q.y),q.y))
	tool.index()
	tool.generate_tangents()
	var ground = MeshInstance3D.new()
	ground.mesh = tool.commit()
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = TEXTURE if region_id == 0 else STONE
	mat.albedo_color = Color("d0e0c1") if region_id == 0 else Color("afb9c5")
	mat.normal_enabled = true
	mat.normal_texture = NORMAL if region_id == 0 else STONE_NORMAL
	mat.roughness = 0.92
	ground.material_override = mat
	add_child(ground)
	ground.create_trimesh_collision()
	return ground

func place(scene: PackedScene, x: float, z: float, size: Vector3, angle: float) -> Node3D:
	var obj = scene.instantiate() as Node3D
	add_child(obj)
	obj.position = Vector3(x,elevation(x,z),z)
	obj.scale = size
	obj.rotation.y = angle
	return obj

func stone_block(pos: Vector3, size: Vector3) -> void:
	var obj = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	obj.mesh = mesh
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = STONE
	mat.uv1_scale = Vector3(2,2,1)
	mat.roughness = 0.92
	obj.material_override = mat
	add_child(obj)
	obj.position = pos
	obj.create_trimesh_collision()

func place_sign(text: String, pos: Vector3) -> void:
	var tag = Label3D.new()
	tag.text = text
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 55
	tag.position = pos
	add_child(tag)

func _ready() -> void:
	rng.seed = seed_value + region_id*13907
	surface()
	for i in range(44):
		var x = rng.randf_range(-69,69)
		var z = rng.randf_range(-69,69)
		if absf(z)<9 or Vector2(x,z).length()<18:
			continue
		var scene: PackedScene = BAMBOO if region_id == 0 and i%3==0 else (BLOSSOMS if i%6==0 else PINES)
		place(scene,x,z,Vector3.ONE*rng.randf_range(0.7,1.35),rng.randf_range(0,TAU))
	for i in range(8):
		var x = rng.randf_range(-58,58)
		var z = (1.0 if i%2==0 else -1.0)*rng.randf_range(19,60)
		var obj = place(CRYSTAL,x,z,Vector3.ONE*rng.randf_range(0.75,1.2),rng.randf_range(0,TAU))
		obj.set_meta("resource_id","region_%d_%d" % [region_id,i])
		obj.set_meta("resource_kind","herbs" if region_id==0 else "ore")
		resources.append(obj)
	if region_id == 0:
		for z in [-12.0,12.0]:
			place(HOUSE,0,z,Vector3.ONE*0.86,0)
		place_sign("Lembah Bambu · Kamp Pengembara",Vector3(0,3,0))
	else:
		for x in [-7.0,7.0]:
			for z in [-12.0,12.0]:
				var y = elevation(x,z)
				stone_block(Vector3(x,y+1.4,z),Vector3(1.2,2.8,1.2))
				stone_block(Vector3(x,y+2.9,z),Vector3(1.8,0.25,1.8))
		place(CRYSTAL,0,-13,Vector3.ONE*2.2,0)
		place_sign("Reruntuhan Langit · Warisan Kuno",Vector3(0,3,-13))
	for i in range(7):
		var x = -67.0+i*22
		for z in [-77.0,77.0]:
			place(PEAK,x,z,Vector3(rng.randf_range(6,10),rng.randf_range(15,29),8),rng.randf_range(0,TAU))
	refresh_resources()

func refresh_resources() -> void:
	for obj in resources:
		obj.visible = State.ready_at("harvested",str(obj.get_meta("resource_id")))

func gather(pos: Vector3) -> String:
	for obj in resources:
		if obj.visible and obj.global_position.distance_to(pos)<3.0:
			State.mark_until("harvested",str(obj.get_meta("resource_id")),3)
			obj.hide()
			return str(obj.get_meta("resource_kind"))
	return ""

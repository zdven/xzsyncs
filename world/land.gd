extends Node3D

const MESHES = {"house": preload("res://assets/house.glb"), "hall": preload("res://assets/hall.glb"), "tree": preload("res://assets/tree.glb"), "bamboo": preload("res://assets/bamboo.glb"), "crystal": preload("res://assets/crystal.glb")}
const PEAKS = [preload("res://assets/karst_0.glb"),preload("res://assets/karst_1.glb"),preload("res://assets/karst_2.glb")]
const FAR_PEAKS = [preload("res://assets/karst_far_0.glb"),preload("res://assets/karst_far_1.glb"),preload("res://assets/karst_far_2.glb")]
const PINES = preload("res://assets/tree_pine.glb")
const BLOSSOMS = preload("res://assets/tree_blossom.glb")
const MEADOW = preload("res://assets/textures/meadow_albedo.png")
const MEADOW_NORMAL = preload("res://assets/textures/meadow_normal.png")
const PAVING = preload("res://assets/textures/paving_albedo.png")
const PAVING_NORMAL = preload("res://assets/textures/paving_normal.png")
const REGION = preload("res://world/region.gd")
const SCENERY = preload("res://world/scenery.gd")
var rng = RandomNumberGenerator.new()
var resource_nodes: Array[Node3D] = []
var streamed: Dictionary = {}
var sun_light: DirectionalLight3D
var sky_mat: ProceduralSkyMaterial
var atmosphere: Environment

func mesh_at(key: String, pos: Vector3, size: float = 1.0) -> Node3D:
	var obj = MESHES[key].instantiate() as Node3D
	add_child(obj)
	obj.position = pos
	obj.scale = Vector3.ONE * size
	return obj

func block(pos: Vector3, size: Vector3, tint: Color, collision: bool = false) -> MeshInstance3D:
	var m = MeshInstance3D.new()
	var shape = BoxMesh.new()
	shape.size = size
	m.mesh = shape
	var material = StandardMaterial3D.new()
	material.albedo_color = tint
	m.material_override = material
	add_child(m)
	m.position = pos
	if collision:
		m.create_trimesh_collision()
	return m

func textured(surface: MeshInstance3D, albedo: Texture2D, normal: Texture2D, repeat: Vector3) -> void:
	var material = StandardMaterial3D.new()
	material.albedo_texture = albedo
	material.roughness = 0.94
	material.normal_enabled = true
	material.normal_texture = normal
	material.normal_scale = 0.8
	material.uv1_scale = repeat
	surface.material_override = material

func place_asset(scene: PackedScene, pos: Vector3, size: Vector3, angle: float) -> Node3D:
	var obj = scene.instantiate() as Node3D
	add_child(obj)
	obj.position = pos
	obj.scale = size
	obj.rotation.y = angle
	return obj

func _ready() -> void:
	rng.seed = int(State.data.world_seed)
	var resource_rng = RandomNumberGenerator.new()
	resource_rng.seed = int(State.data.world_seed)
	for i in range(34):
		var old_x = resource_rng.randf_range(-68,68)
		var old_z = resource_rng.randf_range(-68,68)
		if absf(old_x) >= 15 or absf(old_z) >= 35:
			resource_rng.randf_range(0.8,1.3)
	for i in range(22):
		resource_rng.randf_range(0.7,3.2)
		resource_rng.randf_range(6,11)
		resource_rng.randf_range(15,43)
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sm = ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("7198bd")
	sm.sky_horizon_color = Color("d7e3e7")
	sm.ground_bottom_color = Color("6b8277")
	sky.sky_material = sm
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("c7d7e3")
	e.ambient_light_energy = 0.58
	e.fog_enabled = true
	e.fog_light_color = Color("b0c6d2")
	e.fog_density = 0.0045
	env.environment = e
	atmosphere = e
	sky_mat = sm
	add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-30,0)
	sun.light_color = Color("fff1d6")
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun_light = sun
	add_child(sun)
	var fill = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-24,140,0)
	fill.light_color = Color("c4d8ef")
	fill.light_energy = 0.23
	fill.shadow_enabled = false
	add_child(fill)
	var scenery = SCENERY.new()
	add_child(scenery)
	scenery.build_sect_approach()
	textured(block(Vector3(0,-0.5,0),Vector3(160,1,160),Color("71896a"),true),MEADOW,MEADOW_NORMAL,Vector3(52,52,1))
	textured(block(Vector3(0,0.02,0),Vector3(9,0.04,70),Color("a7a69b")),PAVING,PAVING_NORMAL,Vector3(4,28,1))
	textured(block(Vector3(0,0.03,-22),Vector3(26,0.06,19),Color("a9aca7")),PAVING,PAVING_NORMAL,Vector3(9,6,1))
	var hall = mesh_at("hall",Vector3(0,0,-29),1.45)
	for side in [-1.0,1.0]:
		place_asset(PEAKS[1],Vector3(side*24,-6,-98),Vector3(19,40,20),0)
		place_asset(MESHES["hall"],Vector3(side*24,23,-98),Vector3.ONE*1.5,0)
		scenery.make_waterfall(Vector3(side*24,8,-84),25.0,2.8,0.0)
	place_asset(PEAKS[0],Vector3(0,-8,-126),Vector3(30,60,24),0)
	place_asset(MESHES["hall"],Vector3(0,39,-126),Vector3.ONE*2.2,0)
	add_obstacle(hall.position + Vector3(0,2,0),Vector3(11.5,4,7.2))
	for x in [-9,9]:
		for z in [-9,2,13]:
			var house = mesh_at("house",Vector3(x,0,z),1.15)
			add_obstacle(house.position + Vector3(0,1.4,0),Vector3(4.6,2.8,3.45))
	for x in [-6.5,6.5]:
		for z in [-15.0,5.0,21.0]:
			place_asset(BLOSSOMS,Vector3(x,0,z),Vector3.ONE*0.84,rng.randf_range(0,TAU))
	for i in range(52):
		var p = Vector3(rng.randf_range(-68,68),0,rng.randf_range(-68,68))
		if (absf(p.x) < 15 and absf(p.z) < 35) or Vector2(p.x+20,p.z-15).length() < 6.5:
			continue
		if i % 5 == 0:
			mesh_at("bamboo",p,rng.randf_range(0.8,1.3))
		else:
			place_asset(PINES if i % 4 != 0 else BLOSSOMS,p,Vector3.ONE*rng.randf_range(0.75,1.35),rng.randf_range(0,TAU))
	for layer in range(2):
		for i in range(24):
			var angle = i * TAU / 24.0 + layer*0.12
			var radius = 94.0 + layer*54.0 + rng.randf_range(-4,4)
			var peak_height = rng.randf_range(23,57) + layer*12.0
			var width = rng.randf_range(9,20)
			if absf(sin(angle)) < 0.33:
				continue
			var peak_position = Vector3(cos(angle)*radius,-3,sin(angle)*radius)
			place_asset(PEAKS[i%3] if layer == 0 else FAR_PEAKS[(i+layer)%3],peak_position,Vector3(width,peak_height,width),rng.randf_range(0,TAU))
			if layer == 0 and i % 5 == 1:
				var inward = Vector3(-cos(angle),0,-sin(angle))
				scenery.make_waterfall(peak_position+inward*width*0.43+Vector3.UP*peak_height*0.38,peak_height*0.66,width*0.12,atan2(inward.x,inward.z))
	for i in range(12):
		var p = Vector3(resource_rng.randf_range(20,43),0,resource_rng.randf_range(-24,24))
		var obj = mesh_at("crystal",p)
		obj.set_meta("resource_id", "crystal_%d" % i)
		obj.visible = State.ready_at("harvested", str(obj.get_meta("resource_id")))
		resource_nodes.append(obj)
	build_shrine()

func add_obstacle(pos: Vector3, size: Vector3) -> void:
	var body = StaticBody3D.new()
	var c = CollisionShape3D.new()
	var s = BoxShape3D.new()
	s.size = size
	c.shape = s
	body.add_child(c)
	add_child(body)
	body.position = pos

func gather(pos: Vector3) -> String:
	for obj in resource_nodes:
		if is_instance_valid(obj) and obj.visible and obj.position.distance_to(pos) < 3.0:
			State.mark_until("harvested", str(obj.get_meta("resource_id")), 3)
			obj.hide()
			return "herbs"
	for area in streamed.values():
		var item = area.gather(pos)
		if not item.is_empty():
			return item
	return ""

func refresh_resources() -> void:
	for obj in resource_nodes:
		if is_instance_valid(obj):
			obj.visible = State.ready_at("harvested", str(obj.get_meta("resource_id")))
	for area in streamed.values():
		area.refresh_resources()

func update_streaming(pos: Vector3) -> void:
	for id in [0,2]:
		var center = float(id-1)*160.0
		var distance = absf(pos.x-center)
		if distance < 123.0 and not streamed.has(id):
			var area = REGION.new()
			area.region_id = id
			area.seed_value = int(State.data.world_seed)
			area.position.x = center
			add_child(area)
			streamed[id] = area
		elif distance > 145.0 and streamed.has(id):
			var old = streamed[id]
			streamed.erase(id)
			old.queue_free()

func build_shrine() -> void:
	var center = Vector3(-32,0,-30)
	block(center + Vector3(0,0.2,0),Vector3(8,0.4,8),Color("879390"),true)
	for x in [-3.0,3.0]:
		for z in [-3.0,3.0]:
			block(center+Vector3(x,1.5,z),Vector3(0.6,3,0.6),Color("a7aca1"),true)
	mesh_at("crystal",center+Vector3(0,0.4,0),2.0)
	var signpost = Label3D.new()
	signpost.text = "Altar Awan Kuno"
	signpost.position = center+Vector3(0,2.7,0)
	signpost.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	signpost.font_size = 48
	add_child(signpost)

func update_daylight(fraction: float) -> void:
	var sunlight = clampf(sin(fraction*TAU-PI*0.5)*1.3+0.15,0.0,1.0)
	sun_light.light_energy = lerpf(0.10,1.35,sunlight)
	sun_light.rotation_degrees.x = -15.0-55.0*sunlight
	sun_light.rotation_degrees.y = fraction*360.0-100.0
	sun_light.light_color = Color("9fb7df").lerp(Color("fff1d6"),sunlight)
	atmosphere.ambient_light_energy = lerpf(0.22,0.58,sunlight)
	atmosphere.ambient_light_color = Color("839fc6").lerp(Color("c7d7e3"),sunlight)
	atmosphere.fog_light_color = Color("354963").lerp(Color("b0c6d2"),sunlight)
	sky_mat.sky_top_color = Color("17253e").lerp(Color("7198bd"),sunlight)
	sky_mat.sky_horizon_color = Color("3e5574").lerp(Color("d7e3e7"),sunlight)

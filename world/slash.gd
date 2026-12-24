extends Node3D

var elapsed: float = 0.0
var mat: StandardMaterial3D
var mesh_node: MeshInstance3D

func setup(skill: bool) -> void:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var radius = 3.5 if skill else 1.55
	for i in range(24):
		var a = lerpf(-1.1,1.1,i/24.0)
		var b = lerpf(-1.1,1.1,(i+1)/24.0)
		var p1 = Vector3(sin(a)*radius,0,-cos(a)*radius)
		var p2 = Vector3(sin(b)*radius,0,-cos(b)*radius)
		var q1 = p1*0.82
		var q2 = p2*0.82
		for v in [p1,q1,p2,p2,q1,q2]:
			st.add_vertex(v)
	st.generate_normals()
	mesh_node = MeshInstance3D.new()
	mesh_node.mesh = st.commit()
	mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(0.40,0.83,1.0,0.85) if skill else Color(0.91,0.96,1.0,0.78)
	mesh_node.material_override = mat
	add_child(mesh_node)
	mesh_node.rotation.z = -0.16

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed > 0.32:
		queue_free()
		return
	if mat != null:
		var tint = mat.albedo_color
		tint.a = 0.8*(1.0-elapsed/0.32)
		mat.albedo_color = tint
		scale = Vector3.ONE*(0.75+elapsed*1.7)

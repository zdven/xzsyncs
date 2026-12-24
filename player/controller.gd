extends CharacterBody3D

const Avatar = preload("res://player/avatar.gd")
var avatar
var pivot: Node3D
var cam: Camera3D
var touch_move = Vector2.ZERO
var paused_input = false
var jump_requested = false
var yaw = 0.0
var pitch = -0.14
var dash_time = 0.0
var flying = false
var descend_requested = false
var flight_target = 0.0

func _ready() -> void:
	var c = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.65
	c.shape = shape
	c.position.y = 0.85
	add_child(c)
	avatar = Avatar.new()
	add_child(avatar)
	avatar.setup(Avatar.choose_model(int(State.data.appearance.model),int(State.data.appearance.robe)))
	avatar.scale = Vector3.ONE * clampf(float(State.data.appearance.height),0.9,1.1)
	pivot = Node3D.new()
	add_child(pivot)
	pivot.position.y = 1.5
	var arm = SpringArm3D.new()
	arm.spring_length = 4.4
	arm.margin = 0.15
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	cam = Camera3D.new()
	cam.fov = 63
	arm.add_child(cam)
	cam.current = true
	pivot.rotation.x = pitch

func rotate_view(relative: Vector2) -> void:
	yaw -= relative.x * 0.006
	pitch = clampf(pitch-relative.y*0.004,-0.8,0.3)
	pivot.rotation = Vector3(pitch,yaw,0)

func _unhandled_input(event: InputEvent) -> void:
	if paused_input:
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rotate_view(event.relative)
	if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.48:
		rotate_view(event.relative)

func toggle_flight() -> bool:
	if int(State.data.realm) < 3:
		return false
	flying = not flying
	flight_target = clampf(position.y+3.0,3.0,35.0)
	return true

func _physics_process(delta: float) -> void:
	var axis = Vector2.ZERO
	if not paused_input:
		axis = Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))) + touch_move
	axis = axis.limit_length()
	var direction = Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw)
	dash_time = maxf(0,dash_time-delta)
	if dash_time > 0 and direction.length() < 0.1 and not paused_input:
		direction = -avatar.transform.basis.z.normalized()
	if paused_input:
		dash_time = 0.0
	var speed = 13.0 if flying else (9.5 if dash_time > 0 else (6.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 4.2))
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if flying:
		if not paused_input and (jump_requested or Input.is_physical_key_pressed(KEY_SPACE)):
			flight_target = minf(35.0,flight_target+1.6)
		if not paused_input and (descend_requested or Input.is_physical_key_pressed(KEY_C)):
			flight_target = maxf(2.0,flight_target-1.6)
		velocity.y = clampf((flight_target-position.y)*3.0,-8.0,8.0)
	elif not is_on_floor():
		velocity.y -= 19.0 * delta
	elif not paused_input and (jump_requested or Input.is_physical_key_pressed(KEY_SPACE)):
		velocity.y = 6.6
	jump_requested = false
	descend_requested = false
	avatar.moving = direction.length() > 0.1
	if avatar.moving:
		avatar.rotation.y = lerp_angle(avatar.rotation.y,atan2(-direction.x,-direction.z),minf(delta*12,1))
	move_and_slide()
	avatar.running = speed > 5.0
	avatar.airborne = not is_on_floor()
	position.x = clampf(position.x,-235,235)
	position.z = clampf(position.z,-76,76)
	if position.y < -6:
		position = Vector3(0,1,10)

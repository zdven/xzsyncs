extends Node3D

const ARM = preload("res://assets/arm.glb")
const LEG = preload("res://assets/leg.glb")
const SWORD = preload("res://assets/sword.glb")
var arms: Array[Node3D] = []
var legs: Array[Node3D] = []
var time: float = 0
var moving: bool = false
var attack_time: float = 0
var resting: bool = false
var running: bool = false
var airborne: bool = false
var rest_time: float = 0.0
var attack_combo: int = 0
var model_root: Node3D
var rig_player: AnimationPlayer
var weapon: Node3D
var rigged: bool = false

func find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found = find_animation_player(child)
		if found != null:
			return found
	return null

func play_rig(action: String) -> void:
	if rig_player != null and rig_player.has_animation(action) and (rig_player.current_animation != action or not rig_player.is_playing()):
		rig_player.play(action,0.12)

static func choose_model(gender: int, robe: int) -> PackedScene:
	if gender == 1:
		return preload("res://assets/hero_female.glb") if robe == 0 else (preload("res://assets/female_blue.glb") if robe == 1 else preload("res://assets/female_red.glb"))
	return preload("res://assets/hero.glb") if robe == 0 else (preload("res://assets/disciple.glb") if robe == 1 else preload("res://assets/rival.glb"))

func setup(model: PackedScene) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	arms.clear()
	legs.clear()
	model_root = model.instantiate()
	add_child(model_root)
	weapon = model_root.find_child("CultivatorWeapon",true,false) as Node3D
	rig_player = find_animation_player(model_root)
	rigged = rig_player != null and rig_player.has_animation("idle") and rig_player.has_animation("walk") and rig_player.has_animation("attack_1") and rig_player.has_animation("attack_2") and rig_player.has_animation("attack_3")
	attack_time = 0.0
	if rigged:
		for loop_name in ["idle", "walk", "run", "meditate"]:
			if rig_player.has_animation(loop_name):
				rig_player.get_animation(loop_name).loop_mode = Animation.LOOP_LINEAR
		play_rig("idle")
		return
	for side in [-1,1]:
		var arm = ARM.instantiate() as Node3D
		add_child(arm)
		arm.position = Vector3(side * 0.25,1.37,0)
		arm.rotation.z = side * 0.16
		arms.append(arm)
		var leg = LEG.instantiate() as Node3D
		add_child(leg)
		leg.position = Vector3(side * 0.12,0.72,0)
		legs.append(leg)
	var sword = SWORD.instantiate() as Node3D
	arms[1].add_child(sword)
	sword.position = Vector3(0,-0.57,-0.04)
	sword.rotation.x = -0.6

func meditate_visual(seconds: float = 2.5) -> void:
	rest_time = seconds
	resting = true

func swing(index: int = 0) -> void:
	rest_time = 0.0
	resting = false
	attack_combo = index
	attack_time = 0.38
	if rigged:
		var action = "attack_%d" % (clampi(index,1,3))
		var animation = rig_player.get_animation(action)
		attack_time = animation.length
		rig_player.play(action,0.06)

func _process(delta: float) -> void:
	rest_time = maxf(0.0,rest_time-delta)
	if moving or airborne or rest_time <= 0.0:
		resting = false
	if is_instance_valid(weapon):
		weapon.visible = not resting
	if rigged:
		attack_time = maxf(0.0,attack_time-delta)
		if attack_time <= 0.0:
			if resting and rig_player.has_animation("meditate"):
				play_rig("meditate")
			elif airborne and rig_player.has_animation("jump"):
				if rig_player.current_animation != "jump":
					rig_player.play("jump",0.08)
			elif moving and running and rig_player.has_animation("run"):
				play_rig("run")
			else:
				play_rig("walk" if moving else "idle")
		return
	if arms.is_empty():
		return
	time += delta * (9.0 if moving else 2.0)
	var stride: float = sin(time) * (0.65 if moving else 0.025)
	for i in range(2):
		var direction: float = 1.0 if i == 0 else -1.0
		legs[i].rotation.x = lerpf(legs[i].rotation.x,stride*direction,minf(delta*12,1))
		arms[i].rotation.x = lerpf(arms[i].rotation.x,-stride*direction*0.6,minf(delta*12,1))
	if attack_time > 0:
		attack_time = maxf(0,attack_time-delta)
		arms[1].rotation.x = -1.8 * sin(attack_time/0.38*PI)
		arms[1].rotation.z = 0.2 + (1.2 if attack_combo != 2 else -1.2) * sin(attack_time/0.38*PI)
	else:
		arms[1].rotation.z = lerpf(arms[1].rotation.z,0.16,minf(delta*12,1))

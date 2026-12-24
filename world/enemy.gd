extends CharacterBody3D

signal defeated
var target
var hp: float = 45.0
var attack_timer: float = 0.0
var windup: float = -1.0
var stagger: float = 0.0
var recoil: Vector3 = Vector3.ZERO
var dead: bool = false
var spawn: Vector3
var spawn_id: String
var visual: Node3D
var marker: Label3D

func _ready() -> void:
	visual = preload("res://assets/wolf.glb").instantiate()
	add_child(visual)
	var c = CollisionShape3D.new()
	var s = CapsuleShape3D.new()
	s.radius = 0.32
	s.height = 0.9
	c.shape = s
	c.position.y = 0.5
	add_child(c)
	marker = Label3D.new()
	marker.text = "Serigala Roh · %d HP" % ceili(hp)
	marker.position.y = 1.5
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker.font_size = 40
	marker.modulate = Color("ffe0b0")
	add_child(marker)

func _physics_process(delta: float) -> void:
	if dead or not is_instance_valid(target):
		return
	if target.paused_input:
		return
	attack_timer = maxf(0,attack_timer-delta)
	stagger = maxf(0,stagger-delta)
	var dist = global_position.distance_to(target.global_position)
	var dir = target.global_position-global_position
	dir.y = 0
	var d = dir.normalized()
	velocity.x = 0
	velocity.z = 0
	if stagger > 0:
		velocity.x = recoil.x * stagger * 11
		velocity.z = recoil.z * stagger * 11
	elif windup >= 0:
		windup -= delta
		visual.scale = Vector3(1.05,0.88,1.08)
		if windup <= 0:
			windup = -1
			attack_timer = 1.2
			visual.scale = Vector3.ONE
			marker.modulate = Color("ffe0b0")
			marker.text = "Serigala Roh · %d HP" % ceili(hp)
			if dist < 2.05 and target.dash_time <= 0:
				State.data.hp = maxf(0,State.data.hp-7)
				State.changed.emit()
	elif dist < 1.9 and attack_timer <= 0:
		windup = 0.55
		marker.modulate = Color("f6ac7b")
		marker.text = "Bersiap menyerang!"
	elif dist < 12 and dist > 1.65:
		velocity.x = d.x*2.25
		velocity.z = d.z*2.25
		rotation.y = atan2(-d.x,-d.z)
		visual.position.y = absf(sin(float(Time.get_ticks_msec())*0.014))*0.05
	else:
		visual.position.y = 0
	if not is_on_floor():
		velocity.y -= 19*delta
	move_and_slide()

func hit(amount: float, direction: Vector3 = Vector3.ZERO) -> void:
	if dead:
		return
	hp -= amount
	windup = -1
	stagger = 0.22
	recoil = direction
	visual.scale = Vector3.ONE
	marker.modulate = Color("ffe0b0")
	marker.text = "Serigala Roh · %d HP" % maxi(0,ceili(hp))
	if hp <= 0:
		dead = true
		defeated.emit()
		queue_free()

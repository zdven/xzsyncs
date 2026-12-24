extends Node3D

const Journey = preload("res://core/journey.gd")
const Trial = preload("res://world/tribulation.gd")
const Land = preload("res://world/land.gd")
const Controller = preload("res://player/controller.gd")
const Avatar = preload("res://player/avatar.gd")
const Enemy = preload("res://world/enemy.gd")
const Joystick = preload("res://ui/joystick.gd")
var ui: Control
var overlay: PanelContainer
var body: VBoxContainer
var hud: Control
var status: Label
var task: Label
var message: Label
var player
var land
var stage: Node3D
var elder
var enemies: Array = []
var attack_cd: float = 0
var auto_save: float = 0
var message_time: float = 0
var playing: bool = false
var title_name: LineEdit
var slot_pick: OptionButton
var model_pick: OptionButton
var robe_pick: OptionButton
var height_pick: HSlider
var preview_avatar: Node3D
var pending_name: String
var pending_slot: int = 1
var strike_delay: float = -1.0
var strike_skill: bool = false
var combo: int = 0
var combo_timeout: float = 0.0
var dash_cd: float = 0.0
var locals: Dictionary = {}
var trial: Node3D
var region_id: int = 1
var stream_timer: float = 0.0
var clock: float = 0.0
var music: AudioStreamPlayer
var music_enabled: bool = true
var hp_bar: ProgressBar
var qi_bar: ProgressBar
var compass

func _ready() -> void:
	var layer = CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme = Theme.new()
	theme.default_font_size = 20
	for type in ["Button", "LineEdit", "OptionButton", "PanelContainer"]:
		for state in (["normal","hover","pressed","focus","disabled"] if type == "Button" or type == "OptionButton" else (["normal","focus"] if type == "LineEdit" else ["panel"])):
			var style = StyleBoxFlat.new()
			style.bg_color = Color("283d4d") if state != "pressed" else Color("4c716f")
			if type == "PanelContainer":
				style.bg_color = Color(0.055,0.095,0.14,0.97)
			style.border_color = Color("9f9066")
			style.set_border_width_all(1)
			style.set_corner_radius_all(6)
			style.content_margin_left = 16
			style.content_margin_right = 16
			style.content_margin_top = 8
			style.content_margin_bottom = 8
			theme.set_stylebox(state,type,style)
	ui.theme = theme
	State.changed.connect(refresh)
	music = AudioStreamPlayer.new()
	add_child(music)
	music.volume_db = -16.0
	music.finished.connect(func():
		if music_enabled and playing:
			music.play())
	show_title()

func label(text: String, size: int = 20) -> Label:
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func button(parent: Node, text: String, action: Callable) -> Button:
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(104,45)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func position_control(c: Control, left: float, top: float, right: float, bottom: float) -> void:
	c.anchor_left = left
	c.anchor_top = top
	c.anchor_right = right
	c.anchor_bottom = bottom
	c.offset_left = 12
	c.offset_top = 12
	c.offset_right = -12
	c.offset_bottom = -12

func panel(title: String) -> VBoxContainer:
	close_panel()
	overlay = PanelContainer.new()
	ui.add_child(overlay)
	position_control(overlay,0.20,0.05,0.80,0.95)
	var scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	overlay.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",10)
	scroll.add_child(body)
	var heading = label(title,32)
	heading.modulate = Color("decda1")
	body.add_child(heading)
	if is_instance_valid(hud):
		hud.hide()
	if is_instance_valid(player):
		player.paused_input = true
		player.touch_move = Vector2.ZERO
	return body

func close_panel() -> void:
	if is_instance_valid(overlay):
		ui.remove_child(overlay)
		overlay.queue_free()
		overlay = null
	if is_instance_valid(hud) and playing:
		hud.show()
	if is_instance_valid(player):
		player.paused_input = false

func show_title() -> void:
	var p = panel("NAMXO")
	p.add_child(label("by XZSYNC  |  zaidev & reyy",18))
	p.add_child(label("Jalan menuju keabadian",24))
	p.add_child(label("0.6.0 · Tiga Wilayah Dunia Fana",16))
	title_name = LineEdit.new()
	title_name.placeholder_text = "Nama kultivator"
	title_name.max_length = 32
	p.add_child(title_name)
	slot_pick = OptionButton.new()
	for i in range(1,4):
		slot_pick.add_item("Slot %d" % i,i)
	p.add_child(slot_pick)
	button(p,"Buat karakter",show_creation)
	button(p,"Lanjutkan save",_load_game)
	var l = label("WASD / joystick · klik kanan atau geser kanan untuk kamera",15)
	p.add_child(l)
	message = label("",16)
	p.add_child(message)

func _new_game() -> void:
	State.slot = pending_slot
	if FileAccess.file_exists(State.path()) or FileAccess.file_exists(State.path()+".bak") or FileAccess.file_exists(State.path()+".tmp"):
		message.text = "Slot sudah terisi. Gunakan slot lain atau lanjutkan save."
		return
	State.new_game(pending_name,{"model": model_pick.selected, "robe": robe_pick.selected, "height": height_pick.value})
	enter_world()
	show_character()

func _load_game() -> void:
	State.slot = slot_pick.get_selected_id()
	if State.load_game():
		enter_world()
	else:
		message.text = "Save tidak ditemukan atau rusak."

func enter_world() -> void:
	close_panel()
	stage = Node3D.new()
	add_child(stage)
	land = Land.new()
	stage.add_child(land)
	player = Controller.new()
	stage.add_child(player)
	var pos: Array = State.data.position
	player.position = Vector3(clampf(float(pos[0]),-235,235),clampf(float(pos[1]),0,35),clampf(float(pos[2]),-76,76))
	land.update_streaming(player.position)
	region_id = Journey.region(player.position.x)
	clock = clampf(float(State.data.day_fraction),0,0.999)*180.0
	land.update_daylight(clock/180.0)
	elder = Avatar.new()
	stage.add_child(elder)
	elder.setup(preload("res://assets/elder.glb"))
	elder.position = Vector3(3,0,-8)
	elder.rotation.y = PI
	var nameplate = Label3D.new()
	nameplate.text = "Tetua Shen"
	nameplate.position.y = 2.25
	nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.font_size = 48
	elder.add_child(nameplate)
	spawn_locals()
	spawn_enemies()
	playing = true
	update_music()
	strike_delay = -1.0
	attack_cd = 0.0
	build_hud()
	refresh()
	notify(Journey.REGIONS[region_id]+" · Perjalanan dimulai.")
	if Journey.record_region(State.data,region_id):
		State.save_game()

func build_hud() -> void:
	hud = Control.new()
	ui.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stats = PanelContainer.new()
	hud.add_child(stats)
	position_control(stats,0,0,0.34,0.21)
	var stats_body = VBoxContainer.new()
	stats_body.add_theme_constant_override("separation",3)
	stats.add_child(stats_body)
	status = label("",17)
	stats_body.add_child(status)
	hp_bar = make_meter(stats_body,Color("b56e69"))
	qi_bar = make_meter(stats_body,Color("6cacae"))
	var quest = PanelContainer.new()
	hud.add_child(quest)
	position_control(quest,0,0.23,0.34,0.37)
	task = label("",17)
	quest.add_child(task)
	var top = HBoxContainer.new()
	hud.add_child(top)
	position_control(top,0.40,0,1,0.10)
	button(top,"Karakter",show_character)
	button(top,"Kultivasi",show_cultivation)
	button(top,"Tas",show_bag)
	button(top,"Peta",show_map)
	button(top,"Menu",show_pause)
	compass = preload("res://ui/compass.gd").new()
	compass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(compass)
	position_control(compass,0.82,0.12,0.995,0.43)
	var joy = Joystick.new()
	hud.add_child(joy)
	position_control(joy,0.01,0.65,0.23,0.99)
	joy.moved.connect(func(v: Vector2): player.touch_move = v)
	combat_button("Serang","sword",Vector2(-106,-126),94,func(): attack(false))
	combat_button("Qi","qi",Vector2(-194,-199),68,func(): attack(true))
	combat_button("Dash","dash",Vector2(-192,-101),65,request_dash)
	combat_button("Lompat","up",Vector2(-101,-224),66,func(): player.jump_requested = true)
	combat_button("Interaksi","hand",Vector2(-265,-156),64,interact)
	combat_button("Bertapa","meditate",Vector2(-266,-82),64,show_cultivation)
	combat_button("Terbang","flight",Vector2(-172,-291),61,request_flight)
	combat_button("Turun","down",Vector2(-99,-45),58,func(): player.descend_requested = true)
	message = label("",19)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(message)
	position_control(message,0.25,0.12,0.75,0.19)
	message.mouse_filter = Control.MOUSE_FILTER_IGNORE

func notify(text: String) -> void:
	if is_instance_valid(message):
		message.text = text
		message_time = 5.0

func refresh() -> void:
	if not playing or not is_instance_valid(status):
		return
	var d = State.data
	land.refresh_resources()
	refresh_locals()
	status.text = "%s · %s %d\nHari %d  ·  %d batu roh" % [d.name,State.REALMS[int(d.realm)],d.stage,d.day,d.stones]
	hp_bar.value = float(d.hp)
	qi_bar.value = float(d.qi)
	task.text = ["Misi utama\nTemui Tetua Shen di jalan utara.","Ujian sekte\nKalahkan 2 serigala roh (%d/2)" % mini(int(d.kills),2),"Kembali kepada Tetua Shen.",("Murid Qingyun" if d.sect else "Kultivator bebas")+"\nJelajahi dunia dan tingkatkan kultivasi."][clampi(int(d.quest),0,3)]

func show_character() -> void:
	var p = panel("Takdir & Karakter")
	var d = State.data
	p.add_child(label("%s · %s" % [d.name,d.family],24))
	p.add_child(label("Takdir: %s\nAkar roh: %s\nGaris keturunan: %s\nBakat: %d/100   Keberuntungan: %d/100\nSeed: %d\nSekte: %s" % [d.rarity,", ".join(PackedStringArray(d.roots)),d.bloodline,d.talent,d.luck,d.player_seed,"Qingyun" if d.sect else "Belum bergabung"]))
	p.add_child(label("Umur: %.1f tahun\nWarisan: %s\nTeknik: %s" % [d.age,d.heritage,", ".join(PackedStringArray(d.techniques))],18))
	p.add_child(label("Konstitusi: %s · Jiwa: %d · Karma: %d\nDao: %s · Potensi: %d · Umur dasar: %d" % [d.fate.constitution,d.fate.soul,d.fate.karma,d.fate.dao,d.fate.potential,d.fate.lifespan],17))
	p.add_child(label("Rank: %s · Reputasi %d · Kontribusi %d\nPedang +%d · Penempaan %d XP" % [Journey.sect_rank(d),d.reputation,d.contribution,d.equipment,d.profession_xp],18))
	button(p,"Catatan dunia",show_journal)
	button(p,"Kembali",close_panel)

func show_cultivation() -> void:
	if is_instance_valid(trial):
		notify("Selesaikan kesengsaraan terlebih dahulu.")
		return
	var p = panel("Jalan Kultivasi")
	var d = State.data
	p.add_child(label("%s — Tahap %d" % [State.REALMS[int(d.realm)],d.stage],24))
	var bar = ProgressBar.new()
	bar.max_value = State.threshold()
	bar.value = minf(d.xp,bar.max_value)
	p.add_child(bar)
	p.add_child(label("Qi kultivasi %.1f / %.1f\nUsia Tetua Shen: %.1f tahun" % [d.xp,State.threshold(),d.npc_age]))
	for days in [1,7,30,365,3650,36500]:
		button(p,"Bertapa %d hari" % days,func():
			var result = State.meditate(days)
			if is_instance_valid(player):
				player.avatar.meditate_visual()
			spawn_enemies()
			show_cultivation()
			body.add_child(label(result,15)))
	button(p,"Terobosan",func():
		if State.needs_tribulation() and State.data.xp >= State.threshold():
			start_trial()
		else:
			var result = State.breakthrough()
			show_cultivation()
			body.add_child(label(result,15)))
	button(p,"Kembali",close_panel)

func show_bag() -> void:
	var p = panel("Tas & Alkimia")
	var d = State.data
	p.add_child(label("Batu roh: %d\nKristal herbal: %d\nPil pemulihan: %d\nBijih roh: %d\nPedang: +%d" % [d.stones,d.herbs,d.pills,d.ore,d.equipment]))
	button(p,"Tempa pedang",func():
		var result = Journey.forge(State.data)
		State.save_game()
		show_bag()
		body.add_child(label(result,15)))
	button(p,"Racik pil (3 kristal)",func():
		if State.data.herbs >= 3:
			State.data.herbs -= 3
			State.data.pills += 1
			State.save_game()
			show_bag()
		else:
			body.add_child(label("Kristal tidak cukup.",15)))
	button(p,"Gunakan pil",func():
		if State.data.pills > 0:
			State.data.pills -= 1
			State.data.hp = minf(100,State.data.hp+45)
			State.data.qi = minf(100,State.data.qi+40)
			State.save_game()
			refresh()
			show_bag()
		else:
			body.add_child(label("Tidak ada pil.",15)))
	button(p,"Kembali",close_panel)

func show_pause() -> void:
	var p = panel("Perjalanan")
	button(p,"Simpan permainan",func():
		var ok = save_position()
		body.add_child(label("Tersimpan" if ok else "Gagal menyimpan",15)))
	button(p,"Catatan perjalanan",show_journal)
	button(p,"Musik: "+("aktif" if music_enabled else "nonaktif"),func():
		music_enabled = not music_enabled
		if music_enabled: update_music()
		else: music.stop()
		show_pause())
	button(p,"Lanjut",close_panel)
	button(p,"Kembali ke judul",func():
		save_position()
		playing = false
		music.stop()
		if is_instance_valid(trial):
			State.tribulation_failed()
			trial.queue_free()
		trial = null
		locals.clear()
		close_panel()
		hud.hide()
		hud.queue_free()
		hud = null
		stage.queue_free()
		player = null
		enemies.clear()
		show_title())

func interact() -> void:
	if not playing or player.paused_input or is_instance_valid(trial):
		return
	for id in locals:
		if player.global_position.distance_to(locals[id].global_position) < 3.5:
			show_local(id)
			return
	if player.position.distance_to(elder.position) < 4.0:
		var p = panel("Tetua Shen")
		if State.data.quest == 0:
			p.add_child(label("Takdirmu tidak ditentukan oleh akar roh saja. Buktikan keberanianmu di hutan timur. Kalahkan dua serigala roh."))
			button(p,"Terima ujian",func():
				State.data.quest = 2 if State.data.kills >= 2 else 1
				State.save_game()
				refresh()
				close_panel())
		elif State.data.quest == 2:
			p.add_child(label("Kau telah membuktikan diri. Selamat datang di Sekte Qingyun."))
			button(p,"Bergabung",func():
				State.data.quest = 3
				State.data.sect = true
				State.data.story_choices["allegiance"] = "Qingyun"
				State.data.contribution += 15
				State.data.stones += 50
				State.save_game()
				refresh()
				close_panel())
		else:
			p.add_child(label("Jalan kultivasi membutuhkan kesabaran. Bertapalah dan kembangkan kemampuanmu."))
		if State.data.quest == 2:
			button(p,"Tetap kultivator bebas",func():
				State.data.quest = 3
				State.data.story_choices["allegiance"] = "Bebas"
				State.data.sect = false
				State.save_game()
				refresh()
				close_panel())
		button(p,"Pergi",close_panel)
	elif player.position.distance_to(Vector3(-32,0,-30)) < 5.0:
		notify(State.discover("ancient_cloud_altar"))
	elif player.position.distance_to(Vector3(160,0,-13)) < 7.0:
		notify(State.discover("sky_ruin_inheritance"))
	else:
		var item = land.gather(player.position)
		if not item.is_empty():
			State.data[item] += 1
			State.save_game()
			refresh()
			notify("Bijih roh +1" if item == "ore" else "Kristal herbal +1")
		else:
			notify("Tidak ada objek yang dapat diinteraksikan di dekatmu.")

func attack(skill: bool) -> void:
	if not playing or player.paused_input or attack_cd > 0 or strike_delay >= 0:
		return
	if skill and State.data.qi < 15:
		notify("Qi tidak cukup.")
		return
	attack_cd = 0.45 if not skill else 1.0
	if skill:
		State.data.qi -= 15
		combo = 0
	else:
		combo = combo % 3 + 1
		combo_timeout = 1.1
	strike_skill = skill
	strike_delay = 0.20 if skill else 0.13
	player.avatar.swing(combo)
	play_sfx(preload("res://assets/audio/slash.wav"))
	refresh()

func resolve_strike() -> void:
	var skill = strike_skill
	var forward = -player.avatar.global_transform.basis.z.normalized()
	var effect = preload("res://world/slash.gd").new()
	stage.add_child(effect)
	effect.global_position = player.global_position + Vector3(0,0.9,0)
	effect.rotation.y = player.avatar.rotation.y
	effect.setup(skill)
	for enemy in enemies:
		if not is_instance_valid(enemy) or enemy.dead:
			continue
		var diff = enemy.global_position-player.global_position
		if diff.length() < (5.0 if skill else 2.6) and forward.dot(diff.normalized()) > 0.10:
			var excluded: Array[RID] = [player.get_rid()]
			var query = PhysicsRayQueryParameters3D.create(player.global_position+Vector3.UP*0.7,enemy.global_position+Vector3.UP*0.5,1,excluded)
			var obstruction = player.get_world_3d().direct_space_state.intersect_ray(query)
			if obstruction.is_empty() or obstruction.get("collider") == enemy:
				enemy.hit((30.0 if skill else 13.0+combo*3)+State.data.realm*5+State.data.equipment*4,forward)
	refresh()

func on_defeated(id: String) -> void:
	State.mark_until("enemy_respawn",id,2)
	State.data.kills += 1
	State.data.stones += 5
	State.data.xp += 12
	if State.data.quest == 1 and State.data.kills >= 2:
		State.data.quest = 2
	refresh()
	State.save_game()
	notify("Serigala dikalahkan · +5 batu roh · +12 kultivasi")

func spawn_enemies() -> void:
	for i in range(4):
		var id = "wolf_%d" % i
		if not State.ready_at("enemy_respawn",id):
			continue
		var exists = false
		for enemy in enemies:
			if is_instance_valid(enemy) and not enemy.dead and enemy.spawn_id == id:
				exists = true
		if exists:
			continue
		var enemy = Enemy.new()
		enemy.target = player
		enemy.spawn_id = id
		stage.add_child(enemy)
		enemy.position = Vector3(24+i*4,0.1,-9+i*7)
		enemy.spawn = enemy.position
		enemy.defeated.connect(on_defeated.bind(id))
		enemies.append(enemy)

func request_dash() -> void:
	if playing and not player.paused_input and dash_cd <= 0:
		player.dash_time = 0.28
		dash_cd = 1.2

func save_position() -> bool:
	if not is_instance_valid(player):
		return false
	State.data.position = [player.position.x,player.position.y,player.position.z]
	State.data.day_fraction = clock/180.0
	return State.save_game()

func _process(delta: float) -> void:
	if not playing:
		return
	stream_timer += delta
	if stream_timer >= 0.25:
		stream_timer = 0.0
		land.update_streaming(player.position)
		update_region()
		spawn_region_enemies()
		land.update_daylight(clock/180.0)
		if is_instance_valid(compass):
			compass.heading = player.yaw
			compass.world_position = Vector2(player.position.x,player.position.z)
			compass.queue_redraw()
		update_local_schedule()
	if not player.paused_input:
		clock += delta
		if clock >= 180.0:
			clock -= 180.0
			State.data.day += 1
			State.data.age += 1.0/365.0
			State.data.npc_age += 1.0/365.0
			Journey.advance(State.data,1)
			spawn_enemies()
			refresh()
	attack_cd = maxf(0,attack_cd-delta)
	dash_cd = maxf(0,dash_cd-delta)
	combo_timeout = maxf(0,combo_timeout-delta)
	if combo_timeout == 0:
		combo = 0
	if player.paused_input:
		strike_delay = -1.0
	message_time = maxf(0,message_time-delta)
	if message_time == 0 and is_instance_valid(message):
		message.text = ""
	auto_save += delta
	if auto_save > 15:
		auto_save = 0
		save_position()
	if State.data.hp <= 0:
		State.data.hp = 100
		State.data.qi = 100
		player.position = Vector3(0,1,10)
		player.flying = false
		if is_instance_valid(trial):
			trial.queue_free()
			trial = null
			State.tribulation_failed()
		State.data.stones = maxi(0,int(State.data.stones)-5)
		save_position()
		refresh()
		notify("Kau diselamatkan oleh penduduk desa.")

func _unhandled_key_input(event: InputEvent) -> void:
	if not playing or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_F: interact()
		KEY_J: attack(false)
		KEY_K: attack(true)
		KEY_Q: request_dash()
		KEY_B: request_flight()
		KEY_M: show_map()
		KEY_ESCAPE:
			if is_instance_valid(overlay): close_panel()
			else: show_pause()

func _physics_process(delta: float) -> void:
	if playing and strike_delay >= 0 and not player.paused_input:
		strike_delay -= delta
		if strike_delay <= 0:
			strike_delay = -1.0
			resolve_strike()

func show_creation() -> void:
	pending_name = title_name.text
	pending_slot = slot_pick.get_selected_id()
	State.slot = pending_slot
	if FileAccess.file_exists(State.path()) or FileAccess.file_exists(State.path()+".bak") or FileAccess.file_exists(State.path()+".tmp"):
		message.text = "Slot sudah terisi. Gunakan slot lain."
		return
	var p = panel("Penciptaan Karakter")
	var viewport_box = SubViewportContainer.new()
	viewport_box.custom_minimum_size = Vector2(0,245)
	viewport_box.stretch = true
	p.add_child(viewport_box)
	var vp = SubViewport.new()
	vp.own_world_3d = true
	vp.size = Vector2i(640,245)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_box.add_child(vp)
	var root = Node3D.new()
	vp.add_child(root)
	preview_avatar = Avatar.new()
	root.add_child(preview_avatar)
	var camera = Camera3D.new()
	root.add_child(camera)
	camera.position = Vector3(0,1.05,-3.8)
	camera.look_at(Vector3(0,0.95,0))
	camera.fov = 38
	camera.current = true
	var env = WorldEnvironment.new()
	var settings = Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color("253840")
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("d3e1ed")
	settings.ambient_light_energy = 0.75
	env.environment = settings
	root.add_child(env)
	var light = DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees = Vector3(-40,155,0)
	light.light_energy = 1.5
	model_pick = OptionButton.new()
	model_pick.add_item("Pria")
	model_pick.add_item("Wanita")
	p.add_child(model_pick)
	robe_pick = OptionButton.new()
	robe_pick.add_item("Jubah Ivory")
	robe_pick.add_item("Jubah Qingyun")
	robe_pick.add_item("Jubah Merah")
	p.add_child(robe_pick)
	height_pick = HSlider.new()
	height_pick.min_value = 0.9
	height_pick.max_value = 1.1
	height_pick.step = 0.01
	height_pick.value = 1.0
	p.add_child(label("Tinggi karakter",16))
	p.add_child(height_pick)
	model_pick.item_selected.connect(func(_i): update_preview())
	robe_pick.item_selected.connect(func(_i): update_preview())
	height_pick.value_changed.connect(func(_v): update_preview())
	button(p,"Putar karakter",func(): preview_avatar.rotation.y += PI/4)
	button(p,"Konfirmasi takdir",_new_game)
	button(p,"Kembali",show_title)
	message = label("",16)
	p.add_child(message)
	update_preview()

func update_preview() -> void:
	preview_avatar.setup(Avatar.choose_model(model_pick.selected,robe_pick.selected))
	preview_avatar.scale = Vector3.ONE * height_pick.value

func show_map() -> void:
	if not playing or not is_instance_valid(player):
		return
	var p = panel("Peta Tiga Wilayah")
	var map = preload("res://ui/local_map.gd").new()
	map.custom_minimum_size = Vector2(0,340)
	map.player_position = Vector2(player.position.x,player.position.z)
	p.add_child(map)
	p.add_child(label("Barat: Lembah Bambu · Tengah: Qingyun · Timur: Reruntuhan Langit",16))
	button(p,"Kembali",close_panel)

func spawn_locals() -> void:
	locals.clear()
	for info in Journey.NPCS:
		var npc = Avatar.new()
		stage.add_child(npc)
		npc.setup(Avatar.choose_model(0 if info.id=="scout" else 1,1 if info.id=="scout" else 0))
		var coords: Array = info.position
		npc.position = Vector3(coords[0],coords[1],coords[2])
		npc.rotation.y = PI
		var tag = Label3D.new()
		tag.name = "Nameplate"
		tag.position.y = 2.15
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.font_size = 40
		npc.add_child(tag)
		locals[info.id] = npc
	refresh_locals()

func refresh_locals() -> void:
	for id in locals:
		if is_instance_valid(locals[id]):
			var tag = locals[id].get_node("Nameplate")
			tag.text = Journey.npc_name(State.data,id)

func show_local(id: String) -> void:
	var p = panel(Journey.npc_name(State.data,id))
	var life: Dictionary = State.data.npc_lives[id]
	p.add_child(label("Umur %.1f · Kultivasi %d · Relasi %d/100" % [life.age,life.cultivation,life.relation],17))
	if id == "merchant":
		p.add_child(label("Pasar musiman · Batu roh: %d" % State.data.stones))
		for key in Journey.GOODS:
			var row = HBoxContainer.new()
			p.add_child(row)
			button(row,"Beli %s (%d)" % [Journey.GOODS[key][0],Journey.price(State.data,key,true)],func(): local_trade(key,true))
			button(row,"Jual (%d)" % Journey.price(State.data,key,false),func(): local_trade(key,false))
	elif id == "scout":
		p.add_child(label("Kontrak pengintaian. Buru tiga serigala setelah menerima kontrak."))
		button(p,"Kontrak berburu",func():
			var result = Journey.bounty(State.data)
			State.save_game()
			show_local(id)
			body.add_child(label(result,16)))
	else:
		p.add_child(label("Tabib desa menawarkan pemulihan dengan 6 batu roh."))
		button(p,"Pulihkan HP dan Qi",func():
			if State.data.stones >= 6 and (State.data.hp < 100 or State.data.qi < 100):
				State.data.stones -= 6
				State.data.hp = 100.0
				State.data.qi = 100.0
				life.relation = mini(100,int(life.relation)+2)
				State.save_game()
				refresh()
				show_local(id)
			else:
				body.add_child(label("Tidak memerlukan pemulihan atau batu roh kurang.",15)))
	button(p,"Hadiah 3 batu roh",func():
		if State.data.stones >= 3 and life.relation < 100:
			State.data.stones -= 3
			life.relation = mini(100,int(life.relation)+4)
			State.save_game()
			refresh()
			show_local(id))
	button(p,"Pergi",close_panel)

func local_trade(key: String, buying: bool) -> void:
	var result = Journey.trade(State.data,key,buying)
	State.save_game()
	refresh()
	show_local("merchant")
	body.add_child(label(result,16))

func show_journal() -> void:
	var p = panel("Catatan Perjalanan")
	var chapter = clampi(int(State.data.get("story_chapter",0)),0,Journey.CHAPTERS.size())
	if chapter < Journey.CHAPTERS.size():
		p.add_child(label("Bab %d · %s" % [chapter+1,Journey.CHAPTERS[chapter][0]],24))
		p.add_child(label(str(Journey.CHAPTERS[chapter][1]),17))
		var claim = button(p,"Selesaikan bab",func():
			var result = Journey.claim_chapter(State.data)
			State.save_game()
			show_journal()
			body.add_child(label(result,15)))
		claim.disabled = not Journey.chapter_ready(State.data,chapter)
	else:
		p.add_child(label("Perjalanan abadi",24))
	p.add_child(label("Sekte: %s · Kontribusi %d" % [Journey.sect_rank(State.data),State.data.contribution]))
	for id in State.data.visited_regions:
		p.add_child(label("Dijelajahi: "+Journey.REGIONS[clampi(int(id),0,2)],17))
	for event in State.data.world_events:
		p.add_child(label("Hari %d · %s" % [event.day,event.text],17))
	if State.data.bounty == 1:
		p.add_child(label("Kontrak: %d/3 serigala" % mini(3,int(State.data.kills)-int(State.data.bounty_start))))
	button(p,"Kembali",close_panel)

func update_region() -> void:
	var id = Journey.region(player.position.x)
	if id == region_id:
		return
	region_id = id
	var first = Journey.record_region(State.data,id)
	State.save_game()
	refresh()
	update_music()
	notify(Journey.REGIONS[id]+(" · +18 kultivasi eksplorasi" if first else ""))

func spawn_region_enemies() -> void:
	for i in range(enemies.size()-1,-1,-1):
		var obj = enemies[i]
		if not is_instance_valid(obj) or obj.dead:
			enemies.remove_at(i)
		elif str(obj.spawn_id).begins_with("region_") and absf(obj.position.x-player.position.x)>150:
			obj.queue_free()
			enemies.remove_at(i)
	if region_id == 1:
		return
	for i in range(3):
		var id = "region_wolf_%d_%d" % [region_id,i]
		if not State.ready_at("enemy_respawn",id):
			continue
		var exists = false
		for enemy in enemies:
			if is_instance_valid(enemy) and enemy.spawn_id == id:
				exists = true
		if exists:
			continue
		var enemy = Enemy.new()
		enemy.target = player
		enemy.spawn_id = id
		enemy.hp = 55.0 if region_id==0 else 85.0
		stage.add_child(enemy)
		var x = float(region_id-1)*160.0-18.0+float(i)*17.0
		enemy.position = Vector3(x,1.0,float(i-1)*7.0)
		enemy.spawn = enemy.position
		enemy.defeated.connect(on_defeated.bind(id))
		enemies.append(enemy)

func request_flight() -> void:
	if not playing or player.paused_input or is_instance_valid(trial):
		return
	if player.toggle_flight():
		notify("Terbang · Lompat untuk naik, Turun untuk turun." if player.flying else "Mendarat.")
	else:
		notify("Terbang terbuka pada Foundation Establishment.")

func start_trial() -> void:
	if is_instance_valid(trial):
		notify("Kesengsaraan sedang berlangsung.")
		return
	close_panel()
	player.flying = false
	trial = Trial.new()
	trial.target = player
	trial.finished.connect(end_trial)
	stage.add_child(trial)
	notify("Kesengsaraan: hindari tiga lingkaran petir!")

func end_trial(passed: bool) -> void:
	trial = null
	if passed:
		State.data.tribulations += 1
		notify(State.breakthrough(true))
	else:
		State.tribulation_failed()
		notify("Kesengsaraan gagal. Meridian terluka.")
	refresh()

func update_music() -> void:
	if not music_enabled:
		return
	music.stream = preload("res://assets/audio/valley.wav") if region_id == 0 else (preload("res://assets/audio/ruins.wav") if region_id == 2 else preload("res://assets/audio/village.wav"))
	music.play()

func play_sfx(stream: AudioStream) -> void:
	var audio = AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_db = -12.0
	add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.play()

func make_meter(parent: Node, tint: Color) -> ProgressBar:
	var bar = ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.show_percentage = false
	bar.custom_minimum_size.y = 10
	var bg = StyleBoxFlat.new()
	bg.bg_color = Color("111d27")
	bg.set_corner_radius_all(3)
	var fill = StyleBoxFlat.new()
	fill.bg_color = tint
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background",bg)
	bar.add_theme_stylebox_override("fill",fill)
	parent.add_child(bar)
	return bar

func update_local_schedule() -> void:
	var fraction = clock/180.0
	for info in Journey.NPCS:
		var npc = locals.get(info.id)
		if not is_instance_valid(npc):
			continue
		var coords: Array = info.position
		var desired = Vector3(coords[0],coords[1],coords[2])
		if fraction < 0.22 or fraction > 0.8:
			desired.x = -4.0 if desired.x < 0 else 4.0
			desired.z += 2.5
		elif fraction > 0.55:
			desired.z -= 3.0
		var direction = desired-npc.position
		npc.moving = direction.length() > 0.2
		if npc.moving:
			npc.rotation.y = atan2(-direction.x,-direction.z)
			npc.position = npc.position.move_toward(desired,0.32)

func combat_button(caption: String, glyph: String, center: Vector2, diameter: float, action: Callable) -> void:
	var b = Button.new()
	hud.add_child(b)
	b.anchor_left = 1.0
	b.anchor_right = 1.0
	b.anchor_top = 1.0
	b.anchor_bottom = 1.0
	b.offset_left = center.x-diameter*0.5
	b.offset_right = center.x+diameter*0.5
	b.offset_top = center.y-diameter*0.5
	b.offset_bottom = center.y+diameter*0.5
	b.text = caption
	b.add_theme_font_size_override("font_size",12)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.expand_icon = false
	b.focus_mode = Control.FOCUS_NONE
	var paths = {
		"sword":"<path d='M29 3L25 15 12 28 7 23 20 10Z M6 18L17 29 M5 31L10 26'/>",
		"qi":"<path d='M18 3Q32 13 18 31Q3 22 13 10Q11 20 21 22Q27 12 18 3Z'/>",
		"dash":"<path d='M4 10H19 M2 18H15 M6 26H19 M18 6L30 18 18 30'/>",
		"up":"<path d='M18 30V5 M7 16L18 5 29 16'/>",
		"down":"<path d='M18 5V30 M7 19L18 30 29 19'/>",
		"hand":"<path d='M7 19V13Q7 9 10 9L12 19V6Q15 2 18 6V17V9Q21 6 24 10V19V13Q28 10 30 15V23Q28 32 18 32Q11 30 7 19Z'/>",
		"meditate":"<circle cx='18' cy='7' r='4'/><path d='M18 12L12 22 5 28 18 26 31 28 24 22 18 12Z M8 20L18 16 28 20'/>",
		"flight":"<path d='M18 5L4 16 12 15 8 28 18 22 28 28 24 15 32 16Z'/>"
	}
	var img = Image.new()
	var svg = "<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 36 36'><g fill='none' stroke='#e8eff8' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>"+str(paths.get(glyph,""))+"</g></svg>"
	if img.load_svg_from_string(svg) == OK:
		b.icon = ImageTexture.create_from_image(img)
	for state_name in ["normal","hover","pressed","focus","disabled"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.10,0.20,0.31,0.83) if state_name != "pressed" else Color(0.28,0.45,0.56,0.96)
		style.border_color = Color("c5b58b")
		style.set_border_width_all(2 if glyph == "sword" else 1)
		style.set_corner_radius_all(int(diameter*0.5))
		style.content_margin_top = 7
		style.content_margin_bottom = 5
		b.add_theme_stylebox_override(state_name,style)
	b.pressed.connect(action)

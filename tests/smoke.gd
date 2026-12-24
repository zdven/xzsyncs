extends Node

const Journey = preload("res://core/journey.gd")

func _ready() -> void:
	State.slot = 99
	State.new_game("Smoke", {"model": 1, "robe": 2, "height": 1.05})
	var seed_value = State.data.player_seed
	if not State.load_game() or int(State.data.player_seed) != int(seed_value):
		fail("save / seed")
		return
	if int(State.data.appearance.model) != 1 or int(State.data.appearance.robe) != 2:
		fail("appearance save")
		return
	State.mark_until("harvested", "test_crystal", 3)
	State.mark_until("enemy_respawn", "test_enemy", 2)
	if not State.save_game() or not State.load_game() or State.ready_at("harvested", "test_crystal") or State.ready_at("enemy_respawn", "test_enemy"):
		fail("persistent world timers")
		return
	var before = State.data.day
	State.meditate(30)
	if State.data.day != before + 30 or State.data.xp <= 0:
		fail("meditation")
		return
	if not State.ready_at("harvested", "test_crystal") or not State.ready_at("enemy_respawn", "test_enemy"):
		fail("respawn after meditation")
		return
	State.discover("test_altar")
	var xp = State.data.xp
	State.discover("test_altar")
	if State.data.xp != xp:
		fail("duplicate inheritance rewards")
		return
	var fate = State.data.fate.duplicate(true)
	State.data.stones = 100
	var old_stones = int(State.data.stones)
	var price = Journey.price(State.data,"ore",true)
	Journey.trade(State.data,"ore",true)
	if State.data.ore != 1 or int(State.data.stones) != old_stones-price:
		fail("market trade")
		return
	Journey.trade(State.data,"ore",true)
	Journey.forge(State.data)
	if State.data.ore != 0 or State.data.equipment != 1:
		fail("forge costs and rank")
		return
	Journey.bounty(State.data)
	State.data.kills += 3
	Journey.bounty(State.data)
	if State.data.bounty != 0 or State.data.contribution != 20:
		fail("bounty reward")
		return
	Journey.record_region(State.data,0)
	var visited_xp = State.data.xp
	Journey.record_region(State.data,0)
	if State.data.xp != visited_xp:
		fail("exploration reward duplicate")
		return
	State.meditate(36500)
	if State.data.npc_lives.merchant.generation < 1:
		fail("NPC aging")
		return
	if not State.save_game() or not State.load_game() or State.data.fate != fate:
		fail("fate persistence")
		return
	var realm_before = State.data.realm
	State.data.realm = 4
	State.data.stage = 3
	var attempts = State.data.attempts
	State.breakthrough()
	if State.data.attempts != attempts or not State.needs_tribulation():
		fail("tribulation gate")
		return
	State.data.realm = realm_before
	State.data.stage = 1
	var scene = preload("res://main.tscn").instantiate()
	add_child(scene)
	scene.enter_world()
	await get_tree().process_frame
	await get_tree().physics_frame
	if not is_instance_valid(scene.player) or not is_instance_valid(scene.land) or scene.enemies.size() != 4:
		fail("world initialization")
		return
	if scene.locals.size() != 3:
		fail("new NPCs")
		return
	scene.land.update_streaming(Vector3(-160,0,0))
	if not scene.land.streamed.has(0):
		fail("west region load")
		return
	var west = scene.land.streamed[0]
	if west.resources.size() != 8 or absf(west.elevation(80,0)) > 0.001:
		fail("region seam or resource placement")
		return
	scene.land.update_streaming(Vector3(160,0,0))
	if scene.land.streamed.has(0) or not scene.land.streamed.has(2):
		fail("stream region unload/load")
		return
	scene.land.update_streaming(Vector3.ZERO)
	if not scene.player.avatar.rigged:
		fail("GLB avatar skeletal animation import")
		return
	for clip in ["idle", "walk", "run", "jump", "attack_1", "attack_2", "attack_3", "meditate"]:
		if not scene.player.avatar.rig_player.has_animation(clip):
			fail("missing imported clip " + clip)
			return
	scene.show_character()
	scene.show_cultivation()
	scene.show_bag()
	scene.show_map()
	scene.close_panel()
	var enemy = scene.enemies[0]
	enemy.hit(100.0)
	if State.ready_at("enemy_respawn", "wolf_0"):
		fail("enemy defeat not persisted")
		return
	await get_tree().process_frame
	State.meditate(2)
	scene.spawn_enemies()
	var living = 0
	for obj in scene.enemies:
		if is_instance_valid(obj) and not obj.dead:
			living += 1
	if living != 4:
		fail("enemy respawn")
		return
	if not scene.save_position():
		fail("position save")
		return
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(State.path()+suffix))
	print("NAMXO_SMOKE_OK")
	get_tree().quit(0)

func fail(reason: String) -> void:
	push_error("NAMXO_SMOKE_FAILED: " + reason)
	get_tree().quit(1)

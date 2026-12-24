extends Node

signal changed
const Journey = preload("res://core/journey.gd")
const REALMS = ["Mortal", "Body Tempering", "Qi Refining", "Foundation Establishment", "Core Formation", "Golden Core", "Nascent Soul", "Spirit Transformation", "Void Refinement", "Body Integration", "Mahayana", "Tribulation Transcendence", "Earth Immortal", "Heavenly Immortal", "True Immortal", "Golden Immortal", "Immortal King", "Immortal Emperor", "Dao Ancestor", "Primordial Sovereign"]
const ELEMENTS = ["Api", "Air", "Kayu", "Tanah", "Logam", "Es", "Petir", "Angin", "Cahaya", "Kegelapan", "Ruang", "Waktu", "Yin", "Yang", "Kekacauan", "Kehampaan"]
var data: Dictionary = {}
var slot: int = 1
var rng = RandomNumberGenerator.new()

func new_game(character_name: String, appearance: Dictionary = {}) -> void:
	rng.randomize()
	var seed_value: int = rng.randi()
	rng.seed = seed_value
	var roll: int = rng.randi_range(1, 10000)
	var rarity = "Primordial"
	var limits = [6500,8500,9500,9900,9980,9995,9998,9999,10000]
	var names = ["Common","Uncommon","Rare","Epic","Legendary","Mythical","Divine","Heavenly","Primordial"]
	for i in range(limits.size()):
		if roll <= limits[i]:
			rarity = names[i]
			break
	var roots: Array = []
	for i in range(rng.randi_range(1, 3)):
		var element = ELEMENTS[rng.randi_range(0, ELEMENTS.size()-1)]
		if not roots.has(element):
			roots.append(element)
	data = {"version": 1, "name": character_name.strip_edges().left(32), "player_seed": seed_value, "world_seed": rng.randi(), "rarity": rarity, "roots": roots, "family": ["Petani", "Pedagang", "Pengembara", "Klan kecil"][rng.randi_range(0,3)], "luck": rng.randi_range(1, 100), "talent": rng.randi_range(1,100), "bloodline": "Tersembunyi" if roll > 9900 else "Manusia", "realm": 0, "stage": 1, "xp": 0.0, "qi": 100.0, "hp": 100.0, "day": 1, "stones": 10, "herbs": 0, "pills": 0, "kills": 0, "quest": 0, "sect": false, "position": [0.0, 0.3, 10.0], "attempts": 0, "npc_age": 62.0}
	if rng.randi_range(1,100) <= 4:
		data.roots = []
	data.appearance = appearance.duplicate(true)
	migrate()
	if data.name.is_empty():
		data.name = "Pengembara"
	save_game()
	changed.emit()

func threshold() -> float:
	return 40.0 + data.realm * 30.0 + (data.stage - 1) * 15.0

func meditate(days: int) -> String:
	days = clampi(days, 1, 36500)
	data.day += days
	data.age += days / 365.0
	data.npc_age += days / 365.0
	Journey.advance(data,days)
	data.xp += days * (1.5 + data.talent / 100.0)
	data.qi = 100.0
	data.hp = minf(100.0, data.hp + days * 3)
	var result = "Bertapa %d hari. Qi pulih." % days
	if data.xp >= threshold():
		result += " Terobosan tersedia."
	save_game()
	changed.emit()
	return result

func needs_tribulation() -> bool:
	return int(data.stage) == 3 and int(data.realm) >= 4 and int(data.realm) < REALMS.size()-1

func breakthrough(tribulation_passed: bool = false) -> String:
	if data.realm == REALMS.size()-1 and data.stage == 3:
		return "Puncak realm tercapai."
	if data.xp < threshold():
		return "Qi kultivasi belum mencukupi."
	if needs_tribulation() and not tribulation_passed:
		return "Hadapi kesengsaraan surgawi terlebih dahulu."
	var local_rng = RandomNumberGenerator.new()
	local_rng.seed = int(data.player_seed) + int(data.attempts) * 7919
	data.attempts += 1
	var probability = minf(0.98,0.68 + float(data.luck) * 0.002 + (0.08 if tribulation_passed else 0.0))
	var success = local_rng.randf() < probability
	data.xp -= threshold()
	if success:
		data.stage += 1
		if data.stage > 3:
			data.stage = 1
			data.realm += 1
	else:
		data.hp = maxf(1.0, data.hp - 20.0)
	save_game()
	changed.emit()
	return "Terobosan berhasil!" if success else "Terobosan gagal. Meridian terluka."

func path() -> String:
	return "user://namxo_%d.json" % slot

func save_game() -> bool:
	if data.is_empty():
		return false
	var p = path()
	var f = FileAccess.open(p + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	if FileAccess.file_exists(p) and valid_save(JSON.parse_string(FileAccess.get_file_as_string(p))):
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(p), ProjectSettings.globalize_path(p + ".bak")) != OK:
			return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(p + ".tmp"), ProjectSettings.globalize_path(p)) == OK

func valid_save(parsed) -> bool:
	if not parsed is Dictionary or parsed.get("version",0) != 1:
		return false
	if not parsed.has_all(["name","roots","realm","stage","position","player_seed","world_seed","hp","qi","xp","quest","luck","talent","attempts","npc_age","herbs","pills","stones","kills","sect","rarity","family","bloodline","day"]):
		return false
	if not parsed.name is String or not parsed.roots is Array or not parsed.position is Array or parsed.position.size()!=3:
		return false
	for key in ["realm","stage","player_seed","world_seed","hp","qi","xp","quest","luck","talent","attempts","npc_age","herbs","pills","stones","kills","day"]:
		if not (parsed[key] is int or parsed[key] is float) or not is_finite(float(parsed[key])):
			return false
	for coordinate in parsed.position:
		if not (coordinate is int or coordinate is float) or not is_finite(float(coordinate)):
			return false
	return true

func load_game() -> bool:
	for p in [path(),path()+".bak",path()+".tmp"]:
		if not FileAccess.file_exists(p):
			continue
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(p))
		if valid_save(parsed):
			data = parsed
			migrate()
			changed.emit()
			return true
	return false

func migrate() -> void:
	var defaults = {"appearance": {"model": 0, "robe": 0, "height": 1.0}, "harvested": {}, "enemy_respawn": {}, "age": 18.0, "npc_relations": {}, "discoveries": [], "techniques": ["Tebasan Dasar"], "heritage": "Belum ditemukan"}
	for key in defaults:
		if not data.has(key):
			data[key] = defaults[key]
	if not data.appearance is Dictionary:
		data.appearance = defaults.appearance.duplicate(true)
	for key in defaults.appearance:
		if not data.appearance.has(key):
			data.appearance[key] = defaults.appearance[key]
	for key in ["harvested", "enemy_respawn", "npc_relations"]:
		if not data[key] is Dictionary:
			data[key] = {}
	data.realm = clampi(int(data.realm), 0, REALMS.size()-1)
	data.stage = clampi(int(data.stage), 1, 3)
	data.hp = clampf(float(data.hp),0,100)
	data.qi = clampf(float(data.qi),0,100)
	data.quest = clampi(int(data.quest),0,3)
	Journey.initialize(data)

func ready_at(kind: String, id: String) -> bool:
	return int(data[kind].get(id, 0)) <= int(data.day)

func mark_until(kind: String, id: String, days: int) -> void:
	data[kind][id] = int(data.day) + days

func discover(id: String) -> String:
	if data.discoveries.has(id):
		return "Tempat ini telah diperiksa."
	data.discoveries.append(id)
	var local_rng = RandomNumberGenerator.new()
	local_rng.seed = int(data.player_seed) + 82603 + id.hash()
	var roll = local_rng.randf()
	if roll < 0.12 + float(data.luck)*0.003:
		data.heritage = "Catatan Pedang Awan"
		if not data.techniques.has("Pedang Awan"):
			data.techniques.append("Pedang Awan")
		data.xp += 80
	else:
		data.stones += 20
		data.xp += 25
	save_game()
	changed.emit()
	return "Warisan ditemukan: Catatan Pedang Awan!" if roll < 0.12 + float(data.luck)*0.003 else "Menemukan 20 batu roh dan catatan kultivasi."

func tribulation_failed() -> void:
	data.attempts += 1
	data.tribulation_attempts += 1
	data.xp = maxf(0.0,float(data.xp)-threshold()*0.5)
	data.hp = maxf(1.0,float(data.hp)-15.0)
	save_game()
	changed.emit()

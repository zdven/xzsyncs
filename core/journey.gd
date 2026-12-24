extends RefCounted

const NPCS = [
	{"id":"merchant", "name":"Lin Mei", "role":"Pedagang", "age":34, "lifespan":85, "position":[-6,0,13]},
	{"id":"scout", "name":"Wei Han", "role":"Pengintai", "age":23, "lifespan":150, "position":[6,0,1]},
	{"id":"healer", "name":"Su Lan", "role":"Tabib", "age":41, "lifespan":120, "position":[-6,0,-9]}
]
const REGIONS = ["Lembah Bambu", "Desa Qingyun", "Reruntuhan Langit"]
const GOODS = {"herbs": ["Kristal herbal",4,2], "pills":["Pil pemulihan",15,9], "ore":["Bijih roh",7,4]}

static func initialize(d: Dictionary) -> void:
	var defaults = {"story_chapter":0,"contracts_completed":0,"ore":0,"equipment":0,"profession_xp":0,"contribution":0,"reputation":0,"bounty":0,"bounty_start":0,"npc_lives":{},"visited_regions":[1],"world_events":[],"story_choices":{},"tribulations":0,"tribulation_attempts":0,"day_fraction":0.22,"fate":{}}
	for key in defaults:
		if not d.has(key):
			d[key] = defaults[key]
	if not d.fate is Dictionary or not d.fate.has_all(["constitution","soul","karma","dao","potential","lifespan"]):
		var destiny = RandomNumberGenerator.new()
		destiny.seed = int(d.player_seed)+41977
		var bodies = ["Tubuh fana", "Tubuh giok", "Nadi api", "Tubuh roh tersembunyi"]
		var body_roll = destiny.randi_range(1,100)
		var constitution = bodies[0] if body_roll <= 82 else bodies[destiny.randi_range(1,3)]
		d.fate = {"constitution":constitution,"soul":destiny.randi_range(1,100),"karma":destiny.randi_range(-50,50),"dao":["Pedang","Kehidupan","Api","Angin","Ruang","Air","Petir","Bumi"][destiny.randi_range(0,7)],"potential":destiny.randi_range(1,100),"lifespan":destiny.randi_range(65,110)}
	if not d.npc_lives is Dictionary:
		d.npc_lives = {}
	for info in NPCS:
		if not d.npc_lives.has(info.id) or not d.npc_lives[info.id] is Dictionary:
			d.npc_lives[info.id] = {"age":float(info.age),"generation":0,"cultivation":0,"relation":0}
		else:
			var defaults_life = {"age":float(info.age),"generation":0,"cultivation":0,"relation":0}
			for key in defaults_life:
				if not d.npc_lives[info.id].has(key):
					d.npc_lives[info.id][key] = defaults_life[key]
	if not d.visited_regions is Array:
		d.visited_regions = [1]
	if not d.world_events is Array:
		d.world_events = []
	if not d.story_choices is Dictionary:
		d.story_choices = {}

static func advance(d: Dictionary, days: int) -> void:
	var elapsed = float(days)/365.0
	for info in NPCS:
		var life: Dictionary = d.npc_lives[info.id]
		life.age = float(life.age) + elapsed
		var generations = maxi(0, int((float(life.age)-18.0)/float(int(info.lifespan)-18)))
		if generations > 0:
			life.generation = int(life.generation) + generations
			life.age = 18.0 + fmod(float(life.age)-18.0,float(int(info.lifespan)-18))
			life.relation = 0
		life.cultivation = mini(19,int(float(life.age-18.0)/12.0))
	var old_season = int((int(d.day)-days)/30.0)
	var new_season = int(int(d.day)/30.0)
	if old_season != new_season:
		var events = ["Pedagang pengembara tiba di desa.","Hujan roh menyuburkan lembah.","Gema reruntuhan terdengar dari timur.","Sekte Qingyun membuka pasar musiman."]
		d.world_events.append({"day":int(d.day),"text":events[posmod(new_season+int(d.world_seed),events.size())]})
		while d.world_events.size() > 8:
			d.world_events.pop_front()

static func npc_name(d: Dictionary, id: String) -> String:
	for info in NPCS:
		if info.id == id:
			var g = int(d.npc_lives[id].generation)
			return str(info.name) if g == 0 else "%s · penerus %d" % [info.role,g]
	return id

static func region(x: float) -> int:
	return 0 if x < -80.0 else (2 if x > 80.0 else 1)

static func record_region(d: Dictionary, id: int) -> bool:
	if d.visited_regions.has(id) or d.visited_regions.has(float(id)):
		return false
	d.visited_regions.append(id)
	d.xp += 18
	return true

static func price(d: Dictionary, key: String, buying: bool) -> int:
	if not GOODS.has(key):
		return 0
	var market = 0.9 + float(posmod(int(int(d.day)/30.0)+int(d.world_seed),5))*0.05
	var relation = int(d.npc_lives.merchant.relation)
	var discount = 1.0 - clampf(float(relation)/500.0,0,0.15)
	return maxi(1,roundi(float(GOODS[key][1 if buying else 2])*market*(discount if buying else 1.0)))

static func trade(d: Dictionary, key: String, buying: bool) -> String:
	if not GOODS.has(key):
		return "Barang tidak tersedia."
	var cost = price(d,key,buying)
	if buying:
		if int(d.stones) < cost:
			return "Batu roh tidak cukup."
		d.stones -= cost
		d[key] += 1
	else:
		if int(d[key]) < 1:
			return "Tidak ada barang untuk dijual."
		d[key] -= 1
		d.stones += cost
	d.npc_lives.merchant.relation = mini(100,int(d.npc_lives.merchant.relation)+1)
	return "%s %s · %d batu roh" % ["Membeli" if buying else "Menjual",GOODS[key][0],cost]

static func forge(d: Dictionary) -> String:
	var rank = int(d.equipment)
	if rank >= 5:
		return "Pedang telah mencapai tingkat maksimal."
	var ore = 2+rank*2
	var stones = 10+rank*15
	if int(d.ore) < ore or int(d.stones) < stones:
		return "Memerlukan %d bijih roh dan %d batu roh." % [ore,stones]
	d.ore -= ore
	d.stones -= stones
	d.equipment += 1
	d.profession_xp += 20
	return "Pedang +%d berhasil ditempa." % int(d.equipment)

static func bounty(d: Dictionary) -> String:
	if int(d.bounty) == 0:
		d.bounty = 1
		d.bounty_start = int(d.kills)
		return "Misi: kalahkan tiga serigala roh setelah menerima kontrak."
	if int(d.kills)-int(d.bounty_start) < 3:
		return "Kontrak: %d/3 serigala." % mini(3,int(d.kills)-int(d.bounty_start))
	d.bounty = 0
	d.contracts_completed = int(d.get("contracts_completed",0))+1
	d.stones += 35
	d.contribution += 20
	d.reputation += 5
	d.npc_lives.scout.relation = mini(100,int(d.npc_lives.scout.relation)+8)
	return "Kontrak selesai. +35 batu roh, +20 kontribusi."

static func sect_rank(d: Dictionary) -> String:
	if not d.sect:
		return "Kultivator bebas"
	var points = int(d.contribution)
	return "Tetua" if points >= 400 else ("Murid inti" if points >= 160 else ("Murid dalam" if points >= 60 else "Murid luar"))

const CHAPTERS = [
	["Birth of Destiny","Selesaikan ujian Tetua Shen dan pilih jalanmu.",30],
	["Path of Cultivation","Jelajahi tiga wilayah dan capai Foundation Establishment.",60],
	["Rise of the Cultivator","Capai realm kelima dan selesaikan tiga kontrak berburu.",120],
	["War of the Realms","Capai Mahayana dan lewati dua kesengsaraan.",240],
	["Heavenly Ascension","Capai Earth Immortal dan lewati tiga kesengsaraan.",500]
]

static func chapter_ready(d: Dictionary, chapter: int) -> bool:
	match chapter:
		0: return int(d.quest) >= 3
		1: return d.visited_regions.size() >= 3 and int(d.realm) >= 3
		2: return int(d.realm) >= 4 and int(d.get("contracts_completed",0)) >= 3
		3: return int(d.realm) >= 10 and int(d.tribulations) >= 2
		4: return int(d.realm) >= 12 and int(d.tribulations) >= 3
	return false

static func claim_chapter(d: Dictionary) -> String:
	var chapter = clampi(int(d.get("story_chapter",0)),0,CHAPTERS.size())
	if chapter == CHAPTERS.size():
		return "Perjalanan abadi berlanjut."
	if not chapter_ready(d,chapter):
		return "Tujuan bab belum terpenuhi."
	d.stones += int(CHAPTERS[chapter][2])
	d.story_chapter = chapter+1
	return "Bab selesai: %s · +%d batu roh" % [CHAPTERS[chapter][0],CHAPTERS[chapter][2]]

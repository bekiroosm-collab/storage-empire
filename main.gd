extends Node3D

const SAVE = "user://career.json"
const CATALOG = [
	["El aletleri", 450, 1000, "tool"], ["Eski radyo", 250, 900, "radio"],
	["Deri koltuk", 900, 2200, "chair"], ["Ahşap sandık", 300, 1300, "crate"],
	["Retro televizyon", 1500, 4500, "tv"], ["Koleksiyon saati", 4000, 14000, "watch"],
	["Eski fotoğraf makinesi", 1800, 6500, "camera"], ["Antika tablo", 5000, 20000, "art"],
	["Nadir koleksiyon", 13000, 35000, "crate"], ["Kitap koleksiyonu", 300, 1800, "book"],
	["Matkap seti",450,1700,"tool"], ["Hoparlör",800,3200,"tech"], ["Dizüstü bilgisayar",1600,7000,"tech"], ["Oyun konsolu",1800,6500,"tech"],
	["Vintage gitar",3500,14000,"collect"], ["Gümüş takımı",1800,8000,"collect"], ["Dikiş makinesi",800,2800,"tool"], ["Kompresör",1800,6200,"tool"],
	["Porselen vazo",450,2200,"art"], ["Antika saat",3500,17000,"watch"], ["Plak koleksiyonu",700,5500,"book"], ["Altın yüzük",6500,24000,"watch"],
	["Projeksiyon",1100,4500,"tech"], ["Spor ekipmanı",450,1900,"tool"], ["Kamp malzemesi",300,1700,"crate"], ["Tasarımcı koltuğu",2100,9000,"chair"],
	["Fotoğraf lensi",2300,9000,"camera"], ["Plak çalar",900,4500,"radio"],
	["Eski bisiklet",650,2800,"bike"],["Seyahat bavulu",250,950,"suitcase"],["Masif masa",850,3400,"table"],["Çelik takım dolabı",1100,4200,"toolbox"],["Klasik hoparlör",650,3600,"speaker"],["Eski elektrik süpürgesi",300,1300,"vacuum"],["Spor çantası",200,1000,"bag"],["Masa lambası",350,1600,"lamp"],["Kırık ev eşyaları",40,190,"junk"],["Karışık kablolar",60,350,"junk"],["Hurda metal",80,550,"junk"],["Plastik saklama kutusu",90,450,"tote"],["Eski daktilo",1200,5900,"typewriter"],["Müzik enstrümanı",1800,9500,"guitar"]
]
var cash = 15000
var day = 1
var reputation = 0
var sold = 0
var won = 0
var inventory = []
var lots = []
var market = 1.0
var rng = RandomNumberGenerator.new()
var player: CharacterBody3D
var camera: Camera3D
var world: Node3D
var doors = []
var prop_nodes = {}
var materials = {}
var model_cache = {}
var ui: CanvasLayer
var hud: Label
var prompt: Label
var notice: Label
var panel: PanelContainer
var content: VBoxContainer
var title_label: Label
var overlay = "menu"
var auction_index = -1
var bid_price = 0
var bidder_limit = 0
var bid_log = []
var target = null
var pitch = 0.0
var gravity = 19.0
var mouse_speed = 0.0023
var toast_time = 0.0
var torch: SpotLight3D
var sun: DirectionalLight3D
var environment: Environment
var started = false
var interior_nodes = []
var layout_positions = {}
var realism_imports = 0
const THEMES = ["HOUSEHOLD MOVE","FAMILY STORAGE","ELECTRONICS","CONTRACTOR","VINTAGE COLLECTION","ESTATE CLEARANCE"]
var menu_music: AudioStreamPlayer
var town_ambience: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var step_player: AudioStreamPlayer
var audio_cache = {}
var voice_index = {}
var music_volume = 0.65
var effects_volume = 0.80
var voices_volume = 0.85
var ambience_volume = 0.60
var subtitles_on = true
var subtitle_box: PanelContainer
var subtitle_label: Label
var subtitle_timer = 0.0
var menu_info: Control
var menu_shade: TextureRect
var intro_skip: Label
var foot_clock = 0.0
var music_mode = ""
var font_display: Font
var font_body: Font
var intro_spoken = false
var settings_sync = false
var people_clock = 0.0
var customer_sales_today = 0
var customer_visits_today = 0
var shop_staff = false
var payroll_day = -1
var last_customer_name = ""
var npc_profiles = {}
var rival_roster = [
	{"name":"Selim","role":"Elektronikçi","style":"Temkinli","factor":0.63,"fav":"Elektronik"},
	{"name":"Derya","role":"Antikacı","style":"Seçici","factor":0.71,"fav":"Antika"},
	{"name":"Cem","role":"Toptancı","style":"Agresif","factor":0.80,"fav":"Alet"}
]
var buyer_history = []
var active_customer = -1
var npc_asset_cache = {}
var npc_model_count = 0
var npc_animation_count = 0
var staff_vis: Node3D
var people_notice: Label
var pickup: CharacterBody3D
var drive_camera: Camera3D
var pickup_mesh: Node3D
var pickup_wheels = []
var drive_mode = false
var cockpit = false
var drive_speed = 0.0
var steering = 0.0
var fuel = 60.0
var vehicle_condition = 100.0
var pickup_saved = Vector3(-19,0.05,22)
var pickup_yaw = 0.0
var odometer = 0.0
var engine_audio: AudioStreamPlayer
var engine_playback: AudioStreamGeneratorPlayback
var engine_phase = 0.0
var vehicle_hud: Label
var cargo_models = []
var job_day = -1
var town_materials = {}
const TOWN_HALF = 180.0
const DEPOT_POS = Vector3(-19,0,22)
const FUEL_POS = Vector3(95,0,70)
const DELIVERY_POS = Vector3(98,0,-64)
const GARAGE_POS = Vector3(-94,0,62)
var carried_item = {}
var held_node: Node3D
var shop_stock = []
var shop_level = 0
var shop_visuals = []
var objective_label: Label
var hud_tick = 0.0
var menu_backdrop: ColorRect
var mini_map: Control
var menu_footer: Label
var item_preview: SubViewportContainer
var prop_alias = {"chair":"chair","tv":"tv","radio":"radio","tool":"tool","crate":"crate","watch":"watch","art":"art","book":"book","tech":"tech","camera":"camera","collect":"collect"}
const UNIT_COUNT = 6
const ZONES = ["Mahalle","Ev eşyası","Elektronik","Atölye","Koleksiyon","Premium"]
var cinematic: Camera3D
var intro_cover: ColorRect
var intro_label: Label
var intro_time = 0.0
var menu_clock = 0.0
var day_time = 8.0
var revenue = 0
var expenses = 0
var dealer = 0
var repair_skill = 0
var expert = 0
var cargo = []
var demand = {}
var visitors = []
var crosshair: Label
var audio_player: AudioStreamPlayer
var sound_enabled = true
var world_rng = RandomNumberGenerator.new()

func _ready():
	rng.randomize()
	load_npc_profiles()
	load_game()
	build_audio()
	if lots.is_empty():
		generate_lots()
	else:
		while lots.size()<UNIT_COUNT:
			lots.append(new_lot(lots.size()))
	if demand.is_empty():
		new_demand()
	world_rng.seed = 70441
	make_materials()
	build_world()
	populate_town()
	build_player()
	build_driving()
	build_ui()
	refresh_held()
	refresh_shop()
	build_cinematic()
	show_menu()
	start_intro()

func mat(color: Color, rough = 0.85, metal = 0.0, texture_name = "", tiling = 1.0):
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if texture_name != "":
		var path = "res://assets/" + texture_name + "_diff.jpg"
		if not ResourceLoader.exists(path):
			path = "res://assets/"+texture_name+"_diff.png"
		if ResourceLoader.exists(path):
			m.albedo_texture = load(path)
			m.uv1_triplanar = true
			m.uv1_scale = Vector3.ONE * tiling
		path = "res://assets/" + texture_name + "_nor.jpg"
		if ResourceLoader.exists(path):
			m.uv1_triplanar = true
			m.uv1_scale = Vector3.ONE * tiling
			m.normal_enabled = true
			m.normal_texture = load(path)
			m.normal_scale = 0.65
	return m

func make_materials():
	materials = {
		"ground": mat(Color(0.55,0.55,0.53),0.9,0.0,"floor",0.45),
		"wall": mat(Color(0.76,0.72,0.64),0.9,0.0,"wall",0.45),
		"metal": mat(Color(0.43,0.49,0.48),0.48,0.72,"metal",0.5),
		"frame": mat(Color(0.12,0.15,0.16),0.48,0.65),
		"roof": mat(Color(0.28,0.31,0.30),0.8),
		"box": mat(Color(0.96,0.89,0.81),0.95,0.0,"cardboard_real",1.5),
		"tape": mat(Color(0.77,0.66,0.44),0.7),
		"wood": mat(Color(0.38,0.24,0.14),0.85),
		"yellow": mat(Color(0.86,0.57,0.14),0.6),
		"asphalt": mat(Color(0.85,0.85,0.82),0.98,0.0,"asphalt_real",0.75),
		"white": mat(Color(0.9,0.89,0.81),0.7),
		"glass": mat(Color(0.17,0.29,0.32),0.18,0.32),
		"grass": mat(Color(0.28,0.34,0.22),0.98),
		"brick": mat(Color(0.54,0.34,0.25),0.92,0.0,"wall",0.65),
		"blue": mat(Color(0.16,0.27,0.35),0.72,0.25),
		"rubber": mat(Color(0.07,0.08,0.09),0.98),
		"red": mat(Color(0.56,0.13,0.09),0.65,0.25),
		"cream": mat(Color(0.85,0.81,0.68),0.83,0.0,"wall",0.6),
		"door_blue": mat(Color(0.19,0.34,0.43),0.66,0.34,"metal",0.7),
		"door_orange": mat(Color(0.76,0.38,0.16),0.69,0.28,"metal",0.7),
		"rust": mat(Color(0.75,0.65,0.55),0.91,0.12,"rust_real",1.1),
		"fabric": mat(Color(0.65,0.60,0.55),0.98,0.0,"fabric_real",2.2),
		"stain": mat(Color(0.15,0.14,0.12),0.98)
	}

func box(parent: Node3D, pos: Vector3, size: Vector3, material, collision = true):
	var root = Node3D.new()
	if collision:
		root = StaticBody3D.new()
	parent.add_child(root)
	root.position = pos
	var mesh = MeshInstance3D.new()
	var shape = BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.material_override = material
	root.add_child(mesh)
	if collision:
		var collider = CollisionShape3D.new()
		var bs = BoxShape3D.new()
		bs.size = size
		collider.shape = bs
		root.add_child(collider)
	return root

func sign3d(parent, text, pos, size = 0.28):
	var l = Label3D.new()
	l.text = text
	l.font_size = 64
	l.pixel_size = size / 64.0
	l.outline_size = 7
	l.modulate = Color(1,0.88,0.65)
	l.position = pos
	parent.add_child(l)
	return l

func lamp(pos, energy = 3.0):
	var light = OmniLight3D.new()
	light.position = pos
	light.light_color = Color(1,0.84,0.66)
	light.light_energy = energy
	light.omni_range = 9.0
	light.shadow_enabled = false
	world.add_child(light)
	var m = StandardMaterial3D.new()
	m.emission_enabled = true
	m.emission = Color(1,0.85,0.65)
	m.emission_energy_multiplier = 2.0
	box(world,pos+Vector3(0,0.12,0),Vector3(1.25,0.1,0.22),m,false)

func build_world():
	world = Node3D.new()
	add_child(world)
	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var skymat = ProceduralSkyMaterial.new()
	skymat.sky_top_color = Color(0.27,0.42,0.57)
	skymat.sky_horizon_color = Color(0.83,0.74,0.60)
	skymat.ground_bottom_color = Color(0.16,0.17,0.19)
	sky.sky_material = skymat
	environment.sky = sky
	var hdri_path = "res://assets/sky.hdr"
	if ResourceLoader.exists(hdri_path):
		var panorama = PanoramaSkyMaterial.new()
		panorama.panorama = load(hdri_path)
		sky.sky_material = panorama
	environment.ssil_enabled = true
	environment.fog_enabled = true
	environment.fog_density = 0.0025
	environment.fog_light_color = Color(0.61,0.68,0.71)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.ssao_enabled = true
	environment.ssao_radius = 1.5
	environment.glow_enabled = true
	environment.glow_intensity = 0.45
	var env = WorldEnvironment.new()
	env.environment = environment
	add_child(env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38,-38,0)
	sun.light_color = Color(1,0.87,0.73)
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	add_child(sun)
	box(world,Vector3(0,-0.25,0),Vector3(364,0.5,364),materials.ground)
	box(world,Vector3(0,0.009,7),Vector3(100,0.018,18),materials.asphalt,false)
	for n in range(-9,10):
		box(world,Vector3(n*4.4,0.03,10),Vector3(2.4,0.03,0.11),materials.white,false)
	for n in range(UNIT_COUNT):
		build_american_unit(n)
	# Office, outdoor loading lane and fence
	box(world,Vector3(34,1.7,-6),Vector3(6,3.4,0.35),materials.wall)
	box(world,Vector3(34,3.15,-2.8),Vector3(6.5,0.2,6.5),materials.roof)
	for sx in [31.0,37.0]:
		box(world,Vector3(sx,1.5,-3),Vector3(0.25,3,6),materials.wall)
	var counter = box(world,Vector3(34,0.62,-3.7),Vector3(3.9,1.24,0.85),materials.wood)
	counter.set_meta("kind","market")
	sign3d(world,"EMPIRE  /  SECOND HAND",Vector3(34,2.65,-0.5),0.31)
	sign3d(world,"E  •  SATIŞ NOKTASI",Vector3(34,1.75,-3.2),0.22)
	lamp(Vector3(34,2.95,-3.4),4.0)
	for n in range(12):
		if n<4 or n==5 or n==6:
			continue
		box(world,Vector3(-26+n*4.6,1.2,19),Vector3(0.15,2.4,0.15),materials.frame)
		if n < 11:
			box(world,Vector3(-23.7+n*4.6,1.0,19),Vector3(4.6,0.12,0.12),materials.frame)
			box(world,Vector3(-23.7+n*4.6,2.05,19),Vector3(4.6,0.12,0.12),materials.frame)
	for n in range(8):
		box(world,Vector3(-26,1.2,-13+n*4.6),Vector3(0.16,2.4,0.16),materials.frame)
	for x in [-40.0,40.0]:
		chain_fence(Vector3(x-13,0,45),Vector3(x+13,0,45))
	for z in [-32.0,25.0]:
		chain_fence(Vector3(-54,0,z-13),Vector3(-54,0,z+13))
		chain_fence(Vector3(54,0,z-13),Vector3(54,0,z+13))
	chain_fence(Vector3(-54,0,-45),Vector3(54,0,-45))
	for side in [-1,1]:
		box(world,Vector3(side*180,1.1,0),Vector3(0.4,2.2,360),materials.frame)
		box(world,Vector3(0,1.1,side*180),Vector3(360,2.2,0.4),materials.frame)
	facility_signs()
	expand_world()
	detail_world()
	realism_exterior()
	build_town()
	refresh_props()
	update_lighting()

func imported(parent: Node3D, asset: String, pos: Vector3, desired_size: float):
	var path = "res://assets/" + asset + "/" + asset + ".gltf"
	if not ResourceLoader.exists(path):
		return false
	if not model_cache.has(asset):
		model_cache[asset] = load(path)
	var packed = model_cache[asset]
	if not packed is PackedScene:
		return false
	var n = packed.instantiate()
	parent.add_child(n)
	n.position = pos
	# Poly Haven props are authored in real-world units; normalize their largest axis.
	var bounds = AABB()
	var first = true
	for child in n.find_children("*","MeshInstance3D",true,false):
		var b = n.global_transform.affine_inverse() * child.global_transform * child.get_aabb()
		if first:
			bounds = b
			first = false
		else:
			bounds = bounds.merge(b)
	if not first:
		var factor = desired_size / max(0.01,bounds.size.x,bounds.size.y,bounds.size.z)
		n.scale = Vector3.ONE * factor
		n.position = pos - Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*factor
	return true

func make_crate(index: int, idx: int, item):
	var p = storage_layout(index,idx)
	var root = StaticBody3D.new()
	world.add_child(root)
	root.position = Vector3(unit_x(index)+p.x,0.04,p.z)
	root.rotation.y = p.yaw
	root.set_meta("kind","crate")
	root.set_meta("index",index)
	root.set_meta("item",idx)
	root.set_meta("container",p.container)
	var shape = BoxShape3D.new()
	shape.size = p.size
	var col = CollisionShape3D.new()
	col.shape = shape
	col.position.y = p.size.y*0.5
	root.add_child(col)
	var alias = item_alias(item) if p.container=="visible" else p.container
	visual_prop(root,alias,p.size)
	prop_nodes[str(index)+":"+str(idx)] = root
	layout_positions[str(index)+":"+str(idx)] = root.position

func refresh_props():
	for p in prop_nodes.values():
		if is_instance_valid(p):
			p.queue_free()
	for p in interior_nodes:
		if is_instance_valid(p):
			p.queue_free()
	prop_nodes.clear()
	interior_nodes.clear()
	layout_positions.clear()
	for n in range(lots.size()):
		var lot = lots[n]
		ensure_layout(lot,n)
		var open = lot.status=="owned" or lot.status=="cleared"
		if n<doors.size():
			doors[n].position.y = 4.8 if open else 1.57
		for idx in range(lot.items.size()):
			if not lot.items[idx].opened:
				make_crate(n,idx,lot.items[idx])
		if lot.status!="cleared":
			furnish_lot(n)
	print("REALISM_LAYOUT items=",prop_nodes.size()," decor=",interior_nodes.size()," imported=",realism_imports)

func build_player():
	player = CharacterBody3D.new()
	add_child(player)
	player.position = Vector3(0,0.05,7.5)
	var collision = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.75
	collision.shape = shape
	collision.position.y = 0.88
	player.add_child(collision)
	camera = Camera3D.new()
	camera.position.y = 1.62
	camera.fov = 78
	camera.near = 0.04
	player.add_child(camera)
	camera.current = true
	torch = SpotLight3D.new()
	torch.light_energy = 3.0
	torch.spot_range = 15
	torch.spot_angle = 35
	torch.shadow_enabled = true
	camera.add_child(torch)
	torch.visible = false

func input_vector():
	return Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))

func _physics_process(delta):
	if not started:
		return
	if drive_mode:
		var input = input_vector() if overlay=="" else Vector2.ZERO
		drive_tick(delta,input,overlay!="" or Input.is_physical_key_pressed(KEY_SPACE))
		return
	var moving = overlay == ""
	var v = input_vector() if moving else Vector2.ZERO
	if v.length() > 1:
		v = v.normalized()
	var direction = player.transform.basis * Vector3(v.x,0,v.y)
	var speed = 6.7 if Input.is_physical_key_pressed(KEY_SHIFT) else 3.7
	if not carried_item.is_empty():
		speed *= 0.78
	player.velocity.x = move_toward(player.velocity.x,direction.x*speed,delta*20)
	player.velocity.z = move_toward(player.velocity.z,direction.z*speed,delta*20)
	if not player.is_on_floor():
		player.velocity.y -= gravity*delta
	else:
		player.velocity.y = -0.1
	player.move_and_slide()
	if player.position.y < -4:
		player.position = Vector3(0,0.05,7.5)
	if moving:
		find_target()
		camera.position.y = 1.62 + sin(Time.get_ticks_msec()*0.011)*0.026*min(v.length(),1.0)
		if v.length()>0.15 and player.is_on_floor():
			foot_clock -= delta
			if foot_clock<=0:
				foot_clock = 0.33 if speed>5.0 else 0.49
				play_step()
		else:
			foot_clock = 0.0

func _process(delta):
	update_cinematic(delta)
	update_presentation(delta)
	if not started:
		animate_visitors(delta*0.5,false)
	if started and overlay == "":
		day_time = min(20.0,day_time+delta*0.009)
		update_lighting()
		animate_visitors(delta)
		hud_tick += delta
		if hud_tick>0.25:
			hud_tick = 0
			refresh_hud()
	if toast_time > 0:
		toast_time -= delta
		if toast_time <= 0:
			notice.text = ""

func _unhandled_input(event):
	if event is InputEventMouseMotion and started and overlay == "":
		if drive_mode:
			return
		player.rotate_y(-event.relative.x*mouse_speed)
		pitch = clamp(pitch-event.relative.y*mouse_speed,-1.35,1.35)
		camera.rotation.x = pitch
	if event is InputEventKey and event.pressed and not event.echo:
		if overlay == "intro":
			finish_intro()
			return
		if event.physical_keycode == KEY_F11:
			get_window().mode = Window.MODE_WINDOWED if get_window().mode != Window.MODE_WINDOWED else Window.MODE_FULLSCREEN
		if event.physical_keycode == KEY_ESCAPE:
			if not started:
				return
			if overlay == "":
				show_pause()
			else:
				close_panel()
		if not started:
			return
		if overlay == "":
			match event.physical_keycode:
				KEY_E: interact()
				KEY_I: show_inventory()
				KEY_M: show_market()
				KEY_N: show_day()
				KEY_F: torch.visible = not torch.visible
				KEY_TAB: show_auctions()
				KEY_J: show_business()
				KEY_G: show_map()
				KEY_R: drop_to_load()
				KEY_Q: show_shop()
				KEY_V: toggle_drive()
				KEY_C: switch_drive_camera()
				KEY_T: recover_pickup()
				KEY_L: open_truck_cargo()
				KEY_K: show_people()

func find_target():
	target = null
	var from = camera.global_position
	var to = from - camera.global_transform.basis.z*4.6
	var query = PhysicsRayQueryParameters3D.create(from,to)
	query.collision_mask = 3
	query.exclude = [player.get_rid()]
	var result = get_world_3d().direct_space_state.intersect_ray(query)
	if not result.is_empty() and result.collider.has_meta("kind"):
		target = result.collider
		var k = target.get_meta("kind")
		if k == "npc":
			prompt.text = "[E]   "+str(target.get_meta("label","KONUŞ"))
		elif k == "door":
			prompt.text = "[E]   DEPO İHALESİ"
		elif k == "crate":
			prompt.text = ("[E]   EŞYAYI İNCELE / AL" if target.get_meta("container","")=="visible" else "[E]   KOLİYİ AÇ") if lots[target.get_meta("index")].status == "owned" else "Bu depo sana ait değil."
		else:
			prompt.text = "[E]   "+str(target.get_meta("label","İKİNCİ EL SATIŞ"))
	else:
		prompt.text = "[TAB] İhale   [G] Harita   [I] Envanter   [V] Araç   [L] Yük"
	if player.position.distance_to(pickup.position)<4.8 and (not is_instance_valid(target) or target.get_meta("kind","")!="npc"):
		prompt.text = "[V] Pickup’a bin  •  [L] Yük işlemleri  •  [R] Yükle"
	if not carried_item.is_empty():
		prompt.text += "   •   ELİNDE: "+str(carried_item.name)

func interact():
	if drive_mode:
		exit_pickup()
		return
	if not is_instance_valid(target):
		return
	match target.get_meta("kind"):
		"door": show_auction(target.get_meta("index"))
		"crate": open_crate(target.get_meta("index"),target.get_meta("item"))
		"market": show_market()
		"workshop": show_inventory()
		"office": show_business()
		"cargo":
			if not carried_item.is_empty():
				drop_to_load()
			else:
				show_cargo()
		"shop": show_shop()
		"pickup":
			if not carried_item.is_empty():
				drop_to_load()
			else:
				enter_pickup()
		"fuel": show_fuel()
		"delivery": show_delivery()
		"garage": show_garage()
		"npc": talk_to_person(int(target.get_meta("person")))

func unit_x(n):
	return (float(n)-2.5)*8.0

func category(item):
	var t = str(item.get("type","crate"))
	if t in ["watch","art","collect","book"]:
		return "Antika"
	if t in ["radio","tv","tech","camera","speaker","typewriter"]:
		return "Elektronik"
	if t in ["tool","toolbox","junk"]:
		return "Alet"
	return "Ev eşyası"

func new_lot(n):
	var items = []
	var preferred = [["crate","chair","book","bag","tote","suitcase","bike","table"],["chair","crate","art","table","vacuum","lamp","suitcase"],["tech","radio","tv","camera","speaker","typewriter"],["tool","toolbox","crate","junk","tote"],["collect","book","art","watch","guitar","typewriter"],["watch","art","camera","tech","suitcase","table","guitar"]][n]
	var pool = []
	for c in CATALOG:
		if c[3] in preferred:
			pool.append(c)
	var fill = rng.randi_range(0,2)
	for i in range([7,10,12][fill]):
		var c = CATALOG[rng.randi_range(0,CATALOG.size()-1)]
		if rng.randf()<0.72 and not pool.is_empty():
			c = pool[rng.randi_range(0,pool.size()-1)]
		if rng.randf()<0.14:
			c = ["Karışık hurda",50,350,"junk"]
		if c[1]>=3500 and rng.randf()>0.16+float(n)*0.08:
			c = CATALOG[rng.randi_range(0,4)]
		items.append({"name":c[0],"value":rng.randi_range(c[1],c[2]),"cond":rng.randi_range(30,100),"opened":false,"type":c[3],"appraised":false,"fake":c[1]>=3500 and rng.randf()<0.12})
	var total = 0
	for item in items:
		total += value_of(item)
	var clue = category(items[0])
	var rivals = []
	var maximum = 0
	for r in rival_roster:
		var factor = float(r.factor)*(1.12 if r.fav==clue else 0.82)*rng.randf_range(0.80,1.10)
		var limit = max(750,int(total*factor/250)*250)
		maximum = max(maximum,limit)
		rivals.append({"name":r.name,"limit":limit,"style":r.style})
	return {"status":"open","items":items,"start":700+n*380+250*rng.randi_range(0,3),"limit":maximum,"rivals":rivals,"paid":0,"bid":0,"leader":"","clue":clue,"layout_seed":rng.randi_range(1,1000000000),"fill":fill,"theme":THEMES[n]}

func new_demand():
	for cat in ["Antika","Elektronik","Alet","Ev eşyası"]:
		demand[cat] = rng.randf_range(0.77,1.31)

func generate_lots():
	lots = []
	market = rng.randf_range(0.94,1.08)
	new_demand()
	for n in range(UNIT_COUNT):
		lots.append(new_lot(n))

func value_of(item):
	return int(item.value*(0.4+0.6*float(item.cond)/100.0)*(0.16 if item.get("fake",false) else 1.0))

func sale_value(item):
	return int(value_of(item)*market*float(demand.get(category(item),1.0))*(1.0+dealer*0.06)*(1.0 if item.get("appraised",false) else 0.86))

func save_game():
	if is_instance_valid(pickup):
		pickup_saved = pickup.position
		pickup_yaw = pickup.rotation.y
	var f = FileAccess.open(SAVE,FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"cash":cash,"day":day,"rep":reputation,"sold":sold,"won":won,"inventory":inventory,"lots":lots,"market":market,"demand":demand,"day_time":day_time,"expenses":expenses,"revenue":revenue,"expert":expert,"repair_skill":repair_skill,"dealer":dealer,"cargo":cargo,"truck_pos":[pickup_saved.x,pickup_saved.y,pickup_saved.z],"truck_yaw":pickup_yaw,"fuel":fuel,"vehicle_condition":vehicle_condition,"odometer":odometer,"job_day":job_day,"held":carried_item,"shop_stock":shop_stock,"shop_level":shop_level,"shop_staff":shop_staff,"payroll_day":payroll_day,"customer_sales_today":customer_sales_today,"customer_visits_today":customer_visits_today,"buyer_history":buyer_history,"music_vol":music_volume,"effects_vol":effects_volume,"voice_vol":voices_volume,"ambient_vol":ambience_volume,"subtitles":subtitles_on,"sound":sound_enabled}))

func load_game():
	if not FileAccess.file_exists(SAVE):
		return
	var f = FileAccess.open(SAVE,FileAccess.READ)
	if not f:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		cash = int(d.get("cash",15000))
		day = int(d.get("day",1))
		reputation = int(d.get("rep",0))
		sold = int(d.get("sold",0))
		won = int(d.get("won",0))
		inventory = d.get("inventory",[])
		lots = d.get("lots",[])
		market = float(d.get("market",1.0))
		demand = d.get("demand",{})
		day_time = float(d.get("day_time",8.0))
		expenses = int(d.get("expenses",0))
		revenue = int(d.get("revenue",0))
		expert = int(d.get("expert",0))
		repair_skill = int(d.get("repair_skill",0))
		dealer = int(d.get("dealer",0))
		cargo = d.get("cargo",[])
		var p = d.get("truck_pos",[-19,0.05,22])
		if p is Array and p.size()==3:
			pickup_saved = Vector3(clamp(float(p[0]),-175,175),0.05,clamp(float(p[2]),-175,175))
		pickup_yaw = float(d.get("truck_yaw",0))
		fuel = clamp(float(d.get("fuel",60)),0,60)
		vehicle_condition = clamp(float(d.get("vehicle_condition",100)),0,100)
		odometer = float(d.get("odometer",0))
		job_day = int(d.get("job_day",-1))
		carried_item = d.get("held",{})
		shop_stock = d.get("shop_stock",[])
		shop_level = int(d.get("shop_level",0))
		shop_staff = bool(d.get("shop_staff",false))
		payroll_day = int(d.get("payroll_day",-1))
		customer_sales_today = int(d.get("customer_sales_today",0))
		customer_visits_today = int(d.get("customer_visits_today",0))
		buyer_history = d.get("buyer_history",[])
		sound_enabled = bool(d.get("sound",true))
		music_volume = clamp(float(d.get("music_vol",0.65)),0,1)
		effects_volume = clamp(float(d.get("effects_vol",0.80)),0,1)
		voices_volume = clamp(float(d.get("voice_vol",0.85)),0,1)
		ambience_volume = clamp(float(d.get("ambient_vol",0.60)),0,1)
		subtitles_on = bool(d.get("subtitles",true))

func cash_text(v):
	return str(int(v))+" TL"

func style(bg: Color, border: Color, radius = 10):
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	return s

func label(parent, text, size = 18, color = Color(0.91,0.91,0.88)):
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func button(parent, text, callback: Callable, disabled = false):
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0,46)
	b.add_theme_font_size_override("font_size",18)
	if font_body:
		b.add_theme_font_override("font",font_body)
	b.add_theme_stylebox_override("normal",style(Color(0.10,0.14,0.16),Color(0.29,0.34,0.35),5))
	b.add_theme_stylebox_override("hover",style(Color(0.21,0.26,0.26),Color(0.86,0.68,0.38),5))
	b.add_theme_stylebox_override("pressed",style(Color(0.42,0.43,0.29),Color(0.78,0.65,0.43),8))
	b.disabled = disabled
	b.mouse_entered.connect(func(): play_effect("ui_hover",-16))
	b.pressed.connect(func(): play_effect("ui_click",-9); callback.call())
	parent.add_child(b)
	return b

func build_ui():
	ui = CanvasLayer.new()
	add_child(ui)
	var root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	setup_presentation(root)
	menu_backdrop = ColorRect.new()
	root.add_child(menu_backdrop)
	menu_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_backdrop.color = Color(0.015,0.02,0.025,0.48)
	menu_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud = Label.new()
	root.add_child(hud)
	hud.position = Vector2(34,24)
	hud.add_theme_font_size_override("font_size",23)
	hud.add_theme_color_override("font_color",Color(1,0.9,0.68))
	hud.add_theme_constant_override("outline_size",7)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	objective_label = Label.new()
	root.add_child(objective_label)
	objective_label.position = Vector2(34,102)
	objective_label.add_theme_font_size_override("font_size",17)
	objective_label.add_theme_color_override("font_color",Color(0.93,0.83,0.65))
	objective_label.add_theme_constant_override("outline_size",6)
	objective_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cross = Label.new()
	crosshair = cross
	root.add_child(cross)
	cross.text = "·"
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.offset_left = -12
	cross.offset_top = -22
	cross.offset_right = 12
	cross.offset_bottom = 22
	cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cross.add_theme_font_size_override("font_size",42)
	cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt = Label.new()
	root.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.offset_left = -710
	prompt.offset_right = 710
	prompt.offset_top = -80
	prompt.offset_bottom = -35
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size",19)
	prompt.add_theme_constant_override("outline_size",7)
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notice = Label.new()
	root.add_child(notice)
	notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	notice.offset_left = -450
	notice.offset_right = 450
	notice.offset_top = 110
	notice.offset_bottom = 160
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_font_size_override("font_size",25)
	notice.add_theme_color_override("font_color",Color(0.93,0.78,0.45))
	notice.add_theme_constant_override("outline_size",8)
	notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -370
	panel.offset_right = 370
	panel.offset_top = -340
	panel.offset_bottom = 340
	panel.add_theme_stylebox_override("panel",style(Color(0.075,0.095,0.11,0.97),Color(0.61,0.50,0.33),16))
	mini_map = DistrictMap.new()
	mini_map.game = self
	root.add_child(mini_map)
	mini_map.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	mini_map.offset_left = -268
	mini_map.offset_right = -20
	mini_map.offset_top = 20
	mini_map.offset_bottom = 190
	mini_map.compact = true
	mini_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini_map.hide()
	vehicle_hud = Label.new()
	root.add_child(vehicle_hud)
	vehicle_hud.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	vehicle_hud.offset_left = -350
	vehicle_hud.offset_right = 350
	vehicle_hud.offset_top = -174
	vehicle_hud.offset_bottom = -100
	vehicle_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vehicle_hud.add_theme_font_size_override("font_size",29)
	vehicle_hud.add_theme_constant_override("outline_size",9)
	vehicle_hud.add_theme_color_override("font_color",Color(0.97,0.84,0.60))
	vehicle_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vehicle_hud.hide()
	build_subtitles(root)
	var scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",10)
	scroll.add_child(content)
	refresh_hud()

func refresh_hud():
	if is_instance_valid(vehicle_hud):
		vehicle_hud.visible = drive_mode and overlay==""
		vehicle_hud.text = "%03d km/sa    •    %s    •    %.1f L\nHasar: %d%%    Yük: %d/12    •    %.1f km" % [int(abs(drive_speed)*3.6),"R" if drive_speed<0 else "D",fuel,int(100-vehicle_condition),cargo.size(),odometer/1000.0]
	if hud:
		hud.text = "GÜN %02d   /   %02d:%02d\n%s    •    İtibar %d" % [day,int(day_time),int(fmod(day_time,1.0)*60),cash_text(cash),reputation]
	if objective_label:
		objective_label.text = "HEDEF  /  "+objective_text()
	if is_instance_valid(mini_map):
		mini_map.queue_redraw()

func panel_start(id, title, subtitle):
	if is_instance_valid(vehicle_hud):
		vehicle_hud.hide()
	overlay = id
	if is_instance_valid(menu_shade):
		menu_shade.visible = id=="menu"
	if is_instance_valid(menu_info):
		menu_info.visible = id=="menu"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	panel.visible = true
	menu_backdrop.show()
	objective_label.hide()
	mini_map.hide()
	set_panel_layout(id=="menu")
	hud.visible = id!="menu" and started
	crosshair.visible = false
	prompt.text = ""
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	label(content,"S T O R A G E   /   E M P I R E",13,Color(0.83,0.68,0.42))
	title_label = label(content,title,36,Color(0.96,0.90,0.77))
	if font_display:
		title_label.add_theme_font_override("font",font_display)
	label(content,subtitle,17,Color(0.67,0.71,0.70))
	refresh_hud()

func close_panel():
	if not started:
		return
	overlay = ""
	panel.hide()
	menu_backdrop.hide()
	menu_shade.hide()
	menu_info.hide()
	objective_label.show()
	mini_map.show()
	if drive_mode:
		drive_camera.current = true
	else:
		camera.current = true
	hud.show()
	crosshair.visible = not drive_mode
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func show_menu():
	if cinematic:
		cinematic.current = true
	panel_start("menu","STORAGE\nEMPIRE","DEPO AVCILIĞI   /   TİCARET SİMÜLASYONU")
	title_label.add_theme_font_size_override("font_size",92)
	label(content,"Her kapının ardında bir fırsat.",22,Color(0.92,0.80,0.58))
	var summary = PanelContainer.new()
	summary.add_theme_stylebox_override("panel",style(Color(0.06,0.09,0.10,0.84),Color(0.38,0.35,0.28),5))
	content.add_child(summary)
	var info = VBoxContainer.new()
	summary.add_child(info)
	label(info,"KARİYER KAYDI",13,Color(0.76,0.66,0.46))
	label(info,"GÜN %02d     /     %s     /     İTİBAR %d" % [day,cash_text(cash),reputation],18)
	var play = button(content,"▶   KARİYERE DEVAM ET" if day>1 or won>0 else "▶   KARİYERE BAŞLA",start_career_4c)
	play.custom_minimum_size.y = 61
	play.add_theme_stylebox_override("normal",style(Color(0.72,0.51,0.23),Color(0.96,0.76,0.42),5))
	play.add_theme_stylebox_override("hover",style(Color(0.88,0.66,0.34),Color(1,0.88,0.56),5))
	play.add_theme_color_override("font_color",Color(0.04,0.06,0.07))
	play.add_theme_color_override("font_hover_color",Color(0.04,0.06,0.07))
	button(content,"AYARLAR",show_settings)
	button(content,"SAHA REHBERİ",show_help)
	button(content,"ÇIKIŞ",func(): get_tree().quit())
	label(content,"v0.4D   /   AMERICAN STORAGE   •   EARLY ACCESS",13,Color(0.55,0.61,0.63))
	menu_info.show()
	menu_shade.show()
	menu_backdrop.hide()

func start_career_4c():
	started = true
	close_panel()
	play_effect("success")
	speak("welcome","Kasabaya hoş geldin. Bugünün ihaleleri hazır.",5.0)
	toast("TAB: ihaleler  /  G: harita")

func show_pause():
	panel_start("pause","Mola","Kariyerin otomatik kaydediliyor.")
	button(content,"Devam et",close_panel)
	button(content,"Grafik ayarları",show_settings)
	button(content,"Kaydet ve ana menü",return_to_menu)
	button(content,"Kaydet ve çık",func(): save_game(); get_tree().quit())

func show_settings():
	panel_start("settings","AYARLAR","Görüntü, ses ve erişilebilirlik")
	label(content,"GÖRÜNTÜ",15,Color(0.89,0.75,0.49))
	for preset in [["Performans",0.65,false],["Dengeli",0.85,true],["Yüksek",1.0,true]]:
		var p = preset
		button(content,p[0],func(): get_viewport().scaling_3d_scale=p[1]; environment.ssao_enabled=p[2]; environment.glow_enabled=p[2]; environment.ssil_enabled=p[2]; toast("Grafik ayarı: "+p[0]))
	button(content,"Tam ekran / pencere",func(): get_window().mode=Window.MODE_WINDOWED if get_window().mode!=Window.MODE_WINDOWED else Window.MODE_FULLSCREEN)
	var res = HBoxContainer.new()
	content.add_child(res)
	for resolution in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]:
		var r = resolution
		button(res,"%d × %d" % [r.x,r.y],func(): get_window().mode=Window.MODE_WINDOWED; get_window().size=r)
	label(content,"SES",15,Color(0.89,0.75,0.49))
	audio_slider("Müzik",music_volume,"music")
	audio_slider("Efektler",effects_volume,"effects")
	audio_slider("Türkçe seslendirme",voices_volume,"voice")
	audio_slider("Ortam",ambience_volume,"ambient")
	button(content,"Altyazılar: "+("Açık" if subtitles_on else "Kapalı"),func(): subtitles_on=not subtitles_on; save_game(); show_settings())
	button(content,"Tüm sesler: "+("Açık" if sound_enabled else "Kapalı"),func(): sound_enabled=not sound_enabled; sync_audio(); save_game(); show_settings())
	button(content,"Kaydet ve geri",func(): save_game(); if_back_settings())

func if_back_settings():
	if started:
		show_pause()
	else:
		show_menu()

func show_auctions():
	panel_start("auctions","Bugünün ihaleleri","Rakiplerin bütçesi gizli. Satın almadan önce kutuları açamazsın.")
	for i in range(lots.size()):
		var idx = i
		var lot = lots[idx]
		button(content,"%03d  •  %s  •  %s  •  %s" % [idx+101,ZONES[idx],cash_text(max(lot.start,lot.get("bid",0))),status_text(lot.status)],func(): show_auction(idx))
	button(content,"Geri dön",close_panel)

func show_auction(idx):
	var lot = lots[idx]
	if lot.status == "owned" or lot.status == "cleared":
		close_panel()
		toast("Depo sana ait. İçeri gir ve kutuları aç.")
		return
	if lot.status != "open":
		toast("Bu ihale kapandı.")
		return
	auction_index = idx
	bid_price = int(max(lot.start,lot.get("bid",0)))
	bidder_limit = int(lot.limit)
	bid_log = ["Selim, Derya ve Cem ihalede."]
	if lot.get("leader","")!="":
		bid_log.append("Son rakip: "+str(lot.leader))
	render_auction()
	speak("auction_start","İhale başladı. Tekliflerinizi alalım.",3.5)

func render_auction():
	panel_start("auction","Depo %03d  /  %s" % [auction_index+101,ZONES[auction_index]],"Görünür ipucu: "+str(lots[auction_index].get("clue","Karışık eşya"))+". Teklifler gerçek değer garantisi değildir.")
	label(content,THEMES[auction_index]+"  /  Doluluk: "+["Az","Orta","Yoğun"][int(lots[auction_index].get("fill",1))],17)
	label(content,"MEVCUT TEKLİF   "+cash_text(bid_price),29,Color(0.96,0.77,0.44))
	for r in rival_roster:
		label(content,r.name+"   /   "+r.role+"   /   "+r.style,15,Color(0.72,0.78,0.77))
	for entry in bid_log.slice(max(0,bid_log.size()-5)):
		label(content,entry,16)
	button(content,"Teklif ver  •  "+cash_text(bid_price),place_bid,cash<bid_price)
	button(content,"Çekil",func(): lots[auction_index].status="lost"; save_game(); close_panel(); toast("İhale rakibine kaldı."))

func place_bid():
	if auction_index < 0 or cash < bid_price:
		return
	bid_log.append("Sen: "+cash_text(bid_price))
	var counter = bid_price+250
	if counter <= bidder_limit:
		var lot_now = lots[auction_index]
		var eligible = []
		for r in lot_now.get("rivals",[]):
			if int(r.limit)>=counter:
				eligible.append(r.name)
		var name = eligible[rng.randi_range(0,eligible.size()-1)] if not eligible.is_empty() else rival_roster[rng.randi_range(0,2)].name
		bid_log.append(str(name)+": "+cash_text(counter))
		lot_now.leader = name
		bid_price = counter+250
		lots[auction_index].bid = bid_price
		save_game()
		play_effect("bid")
		render_auction()
		speak("bid_counter","Rakip yeni teklif verdi.",2.6)
		return
	var lot = lots[auction_index]
	lot.status = "owned"
	lot.paid = bid_price
	cash -= bid_price
	expenses += bid_price
	play_chime(660.0)
	reputation += 2
	won += 1
	var door = doors[auction_index]
	var tw = create_tween()
	tw.tween_property(door,"position:y",4.8,1.15).set_trans(Tween.TRANS_CUBIC)
	save_game()
	close_panel()
	toast("İhale kazanıldı! Depo kapısı açılıyor.")
	play_effect("door")
	speak("auction_win","İhale sizin. Deponuz açılıyor.",3.6)
	refresh_hud()

func open_crate(n,idx):
	var lot = lots[n]
	if lot.status != "owned" or lot.items[idx].opened:
		return
	if not carried_item.is_empty():
		toast("Önce elindeki eşyayı nakliye alanına bırak. [G] Harita")
		return
	var item = lot.items[idx]
	item.opened = true
	carried_item = item.duplicate(true)
	refresh_held()
	play_effect("crate")
	var key = str(n)+":"+str(idx)
	if prop_nodes.has(key):
		prop_nodes[key].queue_free()
		prop_nodes.erase(key)
	var remaining = 0
	for i in lot.items:
		if not i.opened:
			remaining += 1
	if remaining == 0:
		lot.status = "cleared"
		reputation += 2
		clear_lot_decor(n)
	save_game()
	panel_start("reveal","Eşya bulundu!", "Depo %03d  /  %d eşya kaldı" % [n+101,remaining])
	label(content,item.name,32,Color(0.94,0.78,0.46))
	add_item_preview(item)
	label(content,"Kondisyon: %d%%   •   Kategori: %s" % [int(item.cond),category(item)],23)
	label(content,"Eşyayı eline aldın. Mavi nakliye aracına yürü, [E] veya yakınında [R] ile yükle.",16)
	button(content,"Eşyayı taşı",close_panel)

func show_inventory():
	panel_start("inventory","Envanter","Eşyalarını yenile veya pazarda sat. Her işlem otomatik kaydedilir.")
	if inventory.is_empty():
		label(content,"Henüz eşyan yok. Bir depoyu kazan ve kutularını aç.")
	for i in range(inventory.size()):
		var idx = i
		var item = inventory[idx]
		label(content,item.name+"  /  %d%%  /  " % int(item.cond)+(cash_text(sale_value(item)) if item.get("appraised",false) else "Ekspertiz bekliyor"),17)
		var cost = repair_cost(item)
		var row = HBoxContainer.new()
		content.add_child(row)
		button(row,"Ekspertiz: "+cash_text(appraisal_cost(item)),func(): appraise_item(idx),item.get("appraised",false) or cash<appraisal_cost(item))
		button(row,"Tamir: "+cash_text(cost),func(): repair_item(idx),cash<cost or item.cond>=100 or item.get("fake",false))
		button(row,"Sat: "+cash_text(sale_value(item)),func(): show_deal(idx))
		button(content,"Dükkânda sergile",func(): stock_item(idx),shop_level==0 or shop_stock.size()>=shop_level*6)
	button(content,"Geri dön",close_panel)

func repair_item(idx):
	if idx >= inventory.size():
		return
	var item = inventory[idx]
	var cost = repair_cost(item)
	if cash >= cost and item.cond < 100:
		cash -= cost
		expenses += cost
		item.cond = 100
		save_game()
	show_inventory()

func sell_item(idx):
	if idx >= inventory.size():
		return
	var price = sale_value(inventory[idx])
	cash += price
	revenue += price
	inventory.remove_at(idx)
	sold += 1
	reputation += 1
	play_effect("cash")
	save_game()
	show_inventory()

func show_market():
	panel_start("market","İkinci el pazarı","Bugünkü talep: %d%%. Fiyatlar her gün değişiyor." % int(market*100))
	var value = 0
	for item in inventory:
		value += sale_value(item)
	label(content,"Toplam satış teklifi: "+cash_text(value),25,Color(0.96,0.77,0.44))
	button(content,"Eşyaları ayrı ayrı incele",show_inventory)
	button(content,"Kendi dükkânım",show_shop)
	for cat in demand:
		label(content,cat+"   /   %d%% talep" % int(demand[cat]*100),16)
	button(content,"Tümünü sat  •  "+cash_text(value),func(): cash+=value; revenue+=value; sold+=inventory.size(); reputation+=inventory.size(); inventory.clear(); save_game(); show_market(),inventory.is_empty())
	button(content,"Geri dön",close_panel)

func show_day():
	panel_start("day","Yeni gün","Açılmamış kutular ve bugünün ihaleleri kapanacak. Envanterin ve paran korunur.")
	button(content,"Yeni güne geç • 200 TL gider",func(): advance_day(),not carried_item.is_empty())
	if cash < 2500 and inventory.is_empty() and shop_stock.is_empty():
		button(content,"Nakliye işi +2000 TL",func(): cash+=2000; save_game(); show_day())
	button(content,"Vazgeç",close_panel)

func toast(text):
	notice.text = text
	toast_time = 3.5

func status_text(v):
	match v:
		"open": return "AÇIK"
		"owned": return "SENİN"
		"cleared": return "BOŞALTILDI"
		_: return "SATILDI"

func set_panel_layout(is_menu):
	panel.offset_left = -745 if is_menu else -425
	panel.offset_right = -180 if is_menu else 425
	panel.offset_top = -370 if is_menu else -355
	panel.offset_bottom = 370 if is_menu else 355
	var theme_panel = style(Color(0.035,0.055,0.065,0.0) if is_menu else Color(0.045,0.065,0.075,0.98),Color(0.40,0.36,0.25,0.0) if is_menu else Color(0.48,0.42,0.30),6)
	panel.add_theme_stylebox_override("panel",theme_panel)

func build_cinematic():
	cinematic = Camera3D.new()
	add_child(cinematic)
	cinematic.position = Vector3(30,9,22)
	cinematic.look_at(Vector3(0,2,-4))
	cinematic.fov = 58
	cinematic.current = true
	intro_cover = ColorRect.new()
	ui.add_child(intro_cover)
	intro_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_cover.color = Color(0.025,0.033,0.04,1)
	intro_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_label = Label.new()
	intro_cover.add_child(intro_label)
	intro_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	intro_label.add_theme_font_size_override("font_size",43)
	intro_label.add_theme_color_override("font_color",Color(0.94,0.79,0.53))
	intro_label.text = "E M P I R E   S T U D I O"
	if font_display:
		intro_label.add_theme_font_override("font",font_display)
	intro_skip = Label.new()
	intro_cover.add_child(intro_skip)
	intro_skip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	intro_skip.offset_left = -350
	intro_skip.offset_right = 350
	intro_skip.offset_top = -78
	intro_skip.offset_bottom = -38
	intro_skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_skip.text = "DEVAM ETMEK İÇİN BİR TUŞA BAS"
	intro_skip.add_theme_font_size_override("font_size",15)
	intro_skip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)

func start_intro():
	overlay = "intro"
	intro_time = 0
	panel.hide()
	hud.hide()
	crosshair.hide()
	intro_cover.show()
	menu_info.hide()
	menu_shade.hide()
	intro_spoken = false
	play_effect("intro")

func finish_intro():
	intro_cover.hide()
	show_menu()
	play_effect("ui_click")

func update_cinematic(delta):
	if not cinematic:
		return
	if is_instance_valid(item_preview) and is_instance_valid(item_preview.get_child(0)):
		var pv = item_preview.get_child(0)
		var model = pv.get_node_or_null("Turntable")
		if is_instance_valid(model):
			model.rotate_y(delta*0.45)
	if not started:
		menu_clock += delta
		var phase = fmod(menu_clock,24.0)/24.0
		cinematic.position = Vector3(27+sin(phase*TAU)*12.0,7.0+sin(phase*TAU)*2.0,21.0+cos(phase*TAU)*6.0)
		cinematic.look_at(Vector3(0,1.9,-4))
	if overlay=="intro":
		intro_time += delta
		if intro_time<1.7:
			intro_label.text = "E M P I R E   S T U D I O"
			intro_cover.color.a = 1.0
		elif intro_time<4.4:
			var p = (intro_time-1.7)/2.7
			cinematic.position = Vector3(-38+12*p,8-2*p,25-8*p)
			cinematic.look_at(Vector3(0,2,-5))
			intro_cover.color.a = max(0.12,1.0-p*1.3)
			intro_label.text = "BİR KASABA.\nBİNLERCE FIRSAT."
		elif intro_time<7.1:
			var p = (intro_time-4.4)/2.7
			cinematic.position = Vector3(17-12*p,4.8,12+6*p)
			cinematic.look_at(Vector3(-19,1,22))
			intro_cover.color.a = 0.18
			intro_label.text = "KAZAN  /  TAŞI  /  SAT"
		elif intro_time<9.4:
			intro_label.text = "STORAGE EMPIRE"
			intro_label.add_theme_font_size_override("font_size",74)
			intro_cover.color.a = clamp((intro_time-7.1)*0.40,0.15,1.0)
		else:
			finish_intro()

func play_chime(freq):
	if not sound_enabled or not audio_player:
		return
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var bytes = PackedByteArray()
	bytes.resize(8800)
	for i in range(4400):
		var t = float(i)/22050.0
		var amp = sin(TAU*freq*t)*exp(-t*20)*0.16+sin(TAU*freq*2*t)*exp(-t*34)*0.035
		bytes.encode_s16(i*2,int(amp*32760))
	wav.data = bytes
	audio_player.stream = wav
	audio_player.play()

func update_lighting():
	var fraction = clamp((day_time-8.0)/12.0,0.0,1.0)
	sun.rotation_degrees = Vector3(-32.0-20.0*sin(fraction*PI),-60+fraction*110,0)
	sun.light_energy = lerp(1.55,0.46,fraction)
	sun.light_color = Color(1,0.92,0.78).lerp(Color(1,0.59,0.37),fraction)
	environment.ambient_light_energy = lerp(0.78,0.43,fraction)

func cylinder(parent, pos, radius, height, material, rot = Vector3.ZERO):
	var m = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	m.mesh = mesh
	m.material_override = material
	parent.add_child(m)
	m.position = pos
	m.rotation_degrees = rot
	return m

func service_building(x,z,w,d,title,kind):
	box(world,Vector3(x,1.7,z-d/2),Vector3(w,3.4,0.3),materials.brick)
	for side in [-1,1]:
		box(world,Vector3(x+side*w/2,1.7,z),Vector3(0.3,3.4,d),materials.wall)
	box(world,Vector3(x,3.5,z),Vector3(w+0.5,0.25,d+0.4),materials.roof)
	box(world,Vector3(x,3.0,z+d/2),Vector3(w,0.8,0.35),materials.blue)
	sign3d(world,title,Vector3(x,3.05,z+d/2+0.2),0.39)
	var desk = box(world,Vector3(x,0.65,z-1.2),Vector3(w-1.7,1.3,0.9),materials.wood)
	desk.set_meta("kind",kind)
	desk.set_meta("label",title)
	lamp(Vector3(x,3.25,z),3.4)
	for i in range(3):
		box(world,Vector3(x-w/2+0.7+i*1.4,1.65,z-d/2+0.25),Vector3(1.0,1.25,0.10),materials.glass,false)

func make_vehicle(pos,col,truck=false):
	var v = Node3D.new()
	world.add_child(v)
	v.position = pos
	var length = 5.4 if truck else 4.4
	box(v,Vector3(0,0.63,0),Vector3(1.95,0.70,length),col)
	box(v,Vector3(0,1.31,-0.68 if truck else -0.25),Vector3(1.73,0.84,1.68),col)
	box(v,Vector3(0,1.40,0.62 if truck else 0.68),Vector3(1.55,0.57,0.045),materials.glass,false)
	box(v,Vector3(0,1.40,-1.53 if truck else -1.11),Vector3(1.55,0.57,0.045),materials.glass,false)
	for side in [-1,1]:
		box(v,Vector3(side*0.87,1.42,-0.30),Vector3(0.04,0.5,1.15),materials.glass,false)
		for z in [-length*0.31,length*0.31]:
			cylinder(v,Vector3(side*1.0,0.36,z),0.37,0.30,materials.rubber,Vector3(0,0,90))
			cylinder(v,Vector3(side*1.17,0.36,z),0.19,0.04,materials.metal,Vector3(0,0,90))
		box(v,Vector3(side*0.66,0.73,length/2+0.02),Vector3(0.36,0.17,0.04),materials.red,false)
		box(v,Vector3(side*0.66,0.73,-length/2-0.02),Vector3(0.38,0.16,0.04),materials.white,false)
	if truck:
		var bed = box(v,Vector3(0,1.05,1.4),Vector3(1.7,0.17,1.85),materials.frame)
		bed.set_meta("kind","cargo")
		bed.set_meta("label","NAKLİYE / YÜK TESLİMİ")

func make_tree(pos):
	cylinder(world,pos+Vector3(0,1.15,0),0.16,2.3,materials.wood)
	for i in range(3):
		var m = MeshInstance3D.new()
		var sphere = SphereMesh.new()
		sphere.radius = 0.95-i*0.12
		sphere.height = 1.8-i*0.14
		sphere.radial_segments = 10
		sphere.rings = 5
		m.mesh = sphere
		m.material_override = materials.grass
		world.add_child(m)
		m.position = pos+Vector3(sin(i*2.5)*0.5,2.4+i*0.40,cos(i*2.5)*0.4)

func make_visitor(pos,shirt,offset):
	# Legacy spawn calls are mapped to persistent, named pedestrian roles.
	var names = ["Selim","Derya","Cem","Murat"]
	var roles = ["rival","rival","rival","worker"]
	var idx = visitors.size()
	var name = names[idx%4]
	var route = [pos,pos+Vector3(2.5,0,0),pos+Vector3(2.5,0,2.0),pos+Vector3(0,0,2.0)]
	spawn_person(name,roles[idx%4],route,idx,shirt)

func animate_visitors(delta,allow_sales=true):
	people_clock += delta
	for idx in range(visitors.size()):
		var p = visitors[idx]
		var n = p.node
		var role = p.role
		if role=="staff":
			n.visible = shop_staff and shop_level>0
		elif role=="customer":
			n.visible = shop_level>0
		n.collision_layer = 2 if n.visible else 0
		if not n.visible:
			continue
		var destination = p.route[int(p.step)]
		var dist = n.position.distance_to(destination)
		var moving = false
		if p.wait>0:
			p.wait = max(0.0,p.wait-delta)
			if p.wait<=0:
				p.step = (int(p.step)+1)%p.route.size()
		elif dist>0.17:
			var direction = (destination-n.position).normalized()
			# Yield to player's truck rather than walk through it.
			if is_instance_valid(pickup) and n.position.distance_to(pickup.position)<2.5:
				p.wait = 0.65
			else:
				n.position += direction*min(dist,float(p.speed)*delta)
				n.rotation.y = lerp_angle(n.rotation.y,atan2(-direction.x,-direction.z),min(1.0,delta*8.0))
				moving = true
		else:
			p.wait = 3.5 if role!="customer" else 5.5
			if role=="customer" and int(p.step)==1 and allow_sales and shop_level>0:
				customer_visits_today += 1
				customer_purchase(p.name,p.favorite,float(p.budget))
		set_person_animation(p,moving)
		if p.anim==null:
			for k in range(p.limbs.size()):
				p.limbs[k].rotation.x = sin(people_clock*5.5+float(k%2)*PI+float(k/2)*PI)*0.36 if moving else 0.0


func expand_world():
	box(world,Vector3(0,0.012,25),Vector3(92,0.025,23),materials.asphalt,false)
	for i in range(-8,9):
		box(world,Vector3(i*4.1,0.04,29),Vector3(0.12,0.04,5.6),materials.white,false)
	service_building(-37,6,11,9,"TAMİR ATÖLYESİ","workshop")
	service_building(37,20,13,10,"YÖNETİM OFİSİ","office")
	var loading = box(world,Vector3(-19,0.04,22),Vector3(8,0.08,7),materials.ground,false)
	loading.set_meta("kind","cargo")
	loading.set_meta("label","YÜKLEME ALANI")
	sign3d(world,"NAKLİYE / B BLOK",Vector3(-19,2.7,20),0.41)
	make_pickup()
	make_vehicle(Vector3(-8,0.02,32),materials.red)
	make_vehicle(Vector3(0,0.02,32),materials.white)
	make_vehicle(Vector3(8,0.02,32),materials.metal)
	for side in [-1,1]:
		for n in range(8):
			make_tree(Vector3(side*48,0,-32+n*10))
		for n in range(3):
			var px = side*(23+n*9)
			var pz = -24-float(n%2)*7
			var height = 7.0+world_rng.randf_range(0,5)
			box(world,Vector3(px,height/2,pz),Vector3(7.4,height,9),materials.brick)
			for row in range(int(height/2)):
				for col in range(3):
					box(world,Vector3(px-2.5+col*2.5,1.3+row*2,pz+4.52),Vector3(1.45,1.0,0.04),materials.glass,false)
	for n in range(7):
		var px = -42+n*14
		cylinder(world,Vector3(px,3.0,14),0.08,6.0,materials.frame)
		box(world,Vector3(px,6.0,14),Vector3(1.5,0.12,0.25),materials.frame,false)
		lamp(Vector3(px,5.84,14),1.4)
	make_visitor(Vector3(-12,0,4),Color(0.47,0.28,0.20),0.4)
	make_visitor(Vector3(5,0,5),Color(0.20,0.34,0.43),2.0)
	make_visitor(Vector3(28,0,9),Color(0.35,0.37,0.22),4.0)
	make_visitor(Vector3(-32,0,15),Color(0.40,0.25,0.30),5.0)

func show_map():
	panel_start("map","EMPIRE KASABASI","360 × 360 m bölge  /  mavi: pickup  /  altın: sen")
	var map = DistrictMap.new()
	map.custom_minimum_size = Vector2(720,450)
	map.game = self
	content.add_child(map)
	label(content,"Altın: sen   •   Yeşil: açık ihale   •   Mavi: satın alındı   •   Gri: kapalı",15)
	button(content,"Geri dön",close_panel)

func show_cargo():
	panel_start("cargo","Nakliye ve yükleme","Bulduğun eşyaları burada satış envanterine aktar.")
	label(content,"%d eşya araçta • %d eşya elinde" % [cargo.size(),0 if carried_item.is_empty() else 1],27,Color(0.94,0.78,0.46))
	for item in cargo:
		label(content,item.name+"  •  "+category(item),16)
	button(content,"Yükü teslim et  •  "+cash_text(40*cargo.size()),deliver_cargo,cargo.is_empty() or cash<40*cargo.size() or not near_unload())
	if not carried_item.is_empty():
		button(content,"Elindeki eşyayı araca yükle",func(): drop_to_load(); show_cargo())
	button(content,"Geri dön",close_panel)

func deliver_cargo():
	if not near_unload():
		toast("Teslimat için aracı nakliye alanına veya çarşıya getir.")
		return
	var cost = 40*cargo.size()
	if cargo.is_empty() or cash<cost:
		return
	cash -= cost
	expenses += cost
	inventory.append_array(cargo)
	cargo.clear()
	refresh_cargo_models()
	save_game()
	play_chime(540.0)
	show_cargo()
	play_effect("success")
	speak("delivery","Yük teslim alındı. İyi çalışmalar.",3.2)
	toast("Yük satış envanterine aktarıldı.")

func appraisal_cost(item):
	return max(30,int(item.value*0.035*(1.0-expert*0.25)))

func repair_cost(item):
	return int(item.value*(100-item.cond)/100.0*0.24*(1.0-repair_skill*0.15))+50

func appraise_item(idx):
	var item = inventory[idx]
	var cost = appraisal_cost(item)
	if item.get("appraised",false) or cash<cost:
		return
	cash -= cost
	expenses += cost
	item.appraised = true
	save_game()
	show_inventory()
	toast("Taklit ürün tespit edildi!" if item.get("fake",false) else "Ekspertiz tamamlandı.")

func show_deal(idx):
	var item = inventory[idx]
	var fair = sale_value(item)
	panel_start("deal","Alıcıyla pazarlık",category(item)+"  /  "+item.name)
	add_item_preview(item)
	label(content,"Hızlı alım teklifi: "+cash_text(fair),24,Color(0.94,0.78,0.46))
	if item.get("appraised",false) and item.get("fake",false):
		label(content,"Taklit ürün — gerçek değeri çok daha düşük.",17,Color(0.95,0.53,0.42))
	button(content,"Teklifi kabul et",func(): sell_item(idx))
	button(content,"%12 daha yüksek fiyat iste",func(): negotiate(idx,fair))
	button(content,"Geri dön",show_inventory)

func negotiate(idx,fair):
	if rng.randf()<0.46+dealer*0.10:
		var amount = int(fair*1.12)
		cash += amount
		revenue += amount
		inventory.remove_at(idx)
		sold += 1
		reputation += 2
		save_game()
		show_inventory()
		toast("Pazarlık başarılı! "+cash_text(amount))
	else:
		panel_start("refused","Alıcı reddetti","Alıcı pazarlığı kabul etmedi. Eşya sende kalıyor.")
		button(content,"Envantere dön",show_inventory)

func show_business():
	panel_start("business","İşletme merkezi","Kariyerini büyüt ve maliyetlerini kontrol et.")
	label(content,"Toplam satış: "+cash_text(revenue)+"  /  Gider: "+cash_text(expenses),21)
	label(content,"Net işlem sonucu: "+cash_text(revenue-expenses)+"\nDepo: %d   •   Satış: %d" % [won,sold],18)
	label(content,"İtibar rütbesi: "+("Depo imparatoru" if reputation>=70 else "Profesyonel" if reputation>=25 else "Yeni avcı"),19)
	for opt in [["expert","Ekspertiz eğitimi",expert,1800],["repair","Tamir ekipmanı",repair_skill,2200],["dealer","Alıcı bağlantıları",dealer,2600]]:
		var k = opt[0]
		var lv = opt[2]
		var cost = int(opt[3]*pow(1.6,lv))
		button(content,"%s  %d/3  •  %s" % [opt[1],lv,cash_text(cost)],func(): buy_upgrade(k,cost),lv>=3 or cash<cost)
	label(content,"Nakliye bekleyen eşya: %d" % cargo.size(),18)
	button(content,"Dükkân yatırımı",show_shop)
	button(content,"Personel ve müşteri kayıtları",show_people)
	button(content,"Geri dön",close_panel)

func buy_upgrade(k,cost):
	if cash<cost:
		return
	match k:
		"expert": expert += 1
		"repair": repair_skill += 1
		"dealer": dealer += 1
	cash -= cost
	expenses += cost
	save_game()
	show_business()
	toast("İşletme geliştirildi.")

func advance_day():
	if drive_mode:
		toast("Yeni güne geçmeden önce araçtan in.")
		return
	if not carried_item.is_empty():
		toast("Yeni günden önce elindeki eşyayı yükle.")
		return
	var paid = min(cash,200)
	cash -= paid
	expenses += paid
	day += 1
	day_time = 8.0
	settle_shop_day()
	customer_sales_today = 0
	customer_visits_today = 0
	generate_lots()
	player.position = Vector3(0,0.05,7.5)
	player.velocity = Vector3.ZERO
	refresh_props()
	save_game()
	close_panel()
	refresh_hud()
	toast("Yeni ihaleler hazır.")
	speak("new_day","Yeni gün başladı. İhaleler hazır.",3.4)

func objective_text():
	if not carried_item.is_empty():
		return "Eşyayı pickup kasasına yükle [R]"
	if cargo.size()>0:
		return "Yükü nakliye alanına veya çarşıya teslim et"
	if inventory.size()>0:
		return "Pazarda sat veya dükkânda sergile"
	return "Bir depo ihalesi kazan [TAB]"

func refresh_held():
	if is_instance_valid(held_node):
		held_node.queue_free()
		held_node = null
	if carried_item.is_empty() or not camera:
		return
	held_node = Node3D.new()
	camera.add_child(held_node)
	held_node.position = Vector3(0.32,-0.40,-0.90)
	held_node.rotation_degrees = Vector3(-8,12,4)
	var alias = item_alias(carried_item)
	visual_prop(held_node,alias,Vector3(0.48,0.38,0.45))

func drop_to_load():
	if carried_item.is_empty():
		return
	if player.global_position.distance_to(pickup.global_position)>6.5:
		toast("Nakliye aracına yaklaş. Harita [G]")
		return
	if cargo.size()>=12:
		toast("Kasa dolu. Önce yükünü teslim et.")
		return
	cargo.append(carried_item.duplicate(true))
	carried_item.clear()
	refresh_cargo_models()
	refresh_held()
	save_game()
	refresh_hud()
	play_chime(490.0)
	play_effect("load")
	toast("Eşya araca yüklendi. V ile araca bin; yükü depoda ya da çarşıda teslim et.")

func detail_world():
	service_building(35,-17,12,9,"EMPIRE MAĞAZA","shop")
	for row in range(3):
		var sx = 31.5+row*3.5
		for side in [-1,1]:
			for end in [-1,1]:
				box(world,Vector3(sx+side*0.88,0.95,-19+end*0.40),Vector3(0.08,1.9,0.08),materials.frame)
		for h in [0.12,0.82,1.55]:
			box(world,Vector3(sx,h,-19),Vector3(1.85,0.09,0.95),materials.wood)
	for n in range(5):
		var px = -42+n*4
		imported(world,"pallet",Vector3(px,0,-9),1.3)
		imported(world,"barrel",Vector3(px,0,-11.8),0.95)
	for n in range(UNIT_COUNT):
		var x = unit_x(n)
		# Unit numbers on fascia.
		box(world,Vector3(x,0.04,0.5),Vector3(6.6,0.06,0.22),materials.yellow,false)
		pass # furnishings generated per lot
	for n in range(6):
		var xx = -40+n*14
		box(world,Vector3(xx,0.1,15.8),Vector3(5,0.2,1.6),materials.ground)
		imported(world,"bench",Vector3(xx,0.2,15.8),1.9)
	for i in range(7):
		var x = -45+i*15.0
		var z = -38.0
		var h = 5.0+float(i%3)*3.2
		box(world,Vector3(x,h*0.5,z),Vector3(10,h,8),materials.wall)
		box(world,Vector3(x,h+0.12,z),Vector3(10.4,0.24,8.4),materials.roof)
		for j in range(int(h/2)):
			for k in range(4):
				box(world,Vector3(x-3.7+k*2.45,1.3+j*2,z+4.02),Vector3(1.5,1.15,0.05),materials.glass,false)
	for i in range(12):
		box(world,Vector3(-43+i*7.5,0.035,37),Vector3(3.8,0.05,0.12),materials.white,false)

func show_shop():
	panel_start("shop","EMPIRE MAĞAZA","Müşteriler gün içinde rafları inceler; fiyat ve talebe göre alışveriş yapar.")
	label(content,"Bugün: %d ziyaret • %d satış" % [customer_visits_today,customer_sales_today],19)
	if shop_level==0:
		label(content,"Kiralık dükkân • 7.500 TL açılış maliyeti",25,Color(0.94,0.78,0.46))
		button(content,"Dükkânı aç",func(): buy_shop(7500),cash<7500)
	else:
		label(content,"Mağaza seviye %d   /   %d/%d raf dolu" % [shop_level,shop_stock.size(),shop_level*6],23)
		for i in range(shop_stock.size()):
			var idx = i
			var item = shop_stock[i]
			var row = HBoxContainer.new()
			content.add_child(row)
			label(row,item.name+"  •  "+cash_text(item.get("ask",sale_value(item))),17)
			button(row,"− %10",func(): change_ask(idx,0.9))
			button(row,"+ %10",func(): change_ask(idx,1.1))
			button(row,"Geri al",func(): unstock(idx))
		if shop_level<3:
			var cost = shop_level*6500
			button(content,"Mağazayı genişlet  •  "+cash_text(cost),func(): buy_shop(cost),cash<cost)
		button(content,"Envanterden raflara ekle",show_inventory)
		button(content,"Çalışan yönetimi",show_staff)
	button(content,"Sahaya dön",close_panel)

func buy_shop(cost):
	if cash<cost or shop_level>=3:
		return
	cash -= cost
	expenses += cost
	shop_level += 1
	save_game()
	show_shop()
	toast("Mağaza yatırımı tamamlandı.")

func stock_item(idx):
	if shop_level==0 or shop_stock.size()>=shop_level*6 or idx>=inventory.size():
		return
	var item = inventory[idx].duplicate(true)
	item.ask = int(sale_value(item)*1.23)
	shop_stock.append(item)
	inventory.remove_at(idx)
	save_game()
	refresh_shop()
	show_inventory()
	toast("Eşya rafa yerleştirildi.")

func unstock(idx):
	if idx>=shop_stock.size():
		return
	inventory.append(shop_stock[idx])
	shop_stock.remove_at(idx)
	save_game()
	refresh_shop()
	show_shop()

func refresh_shop():
	for n in shop_visuals:
		if is_instance_valid(n):
			n.queue_free()
	shop_visuals.clear()
	for i in range(shop_stock.size()):
		var item = shop_stock[i]
		var n = Node3D.new()
		world.add_child(n)
		n.position = Vector3(31.0+(i%3)*3.5+float((i/9)%2)*0.72,0.2+float((i/3)%3)*0.7,-19)
		var alias = item_alias(item)
		if not imported(n,alias,Vector3.ZERO,0.53):
			if not imported(n,"cardboard_box_01",Vector3.ZERO,0.45):
				box(n,Vector3(0,0.18,0),Vector3(0.45,0.36,0.42),materials.box,false)
		shop_visuals.append(n)

func settle_shop_day():
	# Live shoppers already paid during the day. Only a single employee-assisted
	# closing sale is simulated; no duplicate sale of a removed product.
	if shop_staff and payroll_day!=day:
		var wage = min(cash,450)
		cash -= wage
		expenses += wage
		payroll_day = day
		if wage<450:
			shop_staff = false
		elif not shop_stock.is_empty():
			customer_purchase("Kapanış müşterisi",category(shop_stock[0]),1.0)
	refresh_shop()

class DistrictMap extends Control:
	var game
	var compact = false
	func point(x,z):
		var margin = 10.0 if compact else 36.0
		return Vector2(margin+(float(x)+180)/360.0*(size.x-margin*2),margin+(float(z)+180)/360.0*(size.y-margin*2))
	func area(x,z,w,d,col):
		var p = point(x-w/2,z-d/2)
		var q = point(x+w/2,z+d/2)
		draw_rect(Rect2(p,q-p),col)
		draw_rect(Rect2(p,q-p),Color(0.67,0.70,0.64,0.45),false,1.0)
	func mark(x,z,t,col):
		var p = point(x,z)
		draw_circle(p,5,col)
		if not compact:
			draw_string(ThemeDB.fallback_font,p+Vector2(9,-8),t,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color(0.94,0.92,0.84))
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.065,0.09,0.10))
		area(0,0,360,360,Color(0.16,0.20,0.19))
		area(0,70,344,13,Color(0.27,0.29,0.30))
		area(0,-64,344,13,Color(0.27,0.29,0.30))
		area(70,0,13,344,Color(0.27,0.29,0.30))
		area(-70,0,13,344,Color(0.27,0.29,0.30))
		area(0,48,12,46,Color(0.27,0.29,0.30))
		area(0,0,108,90,Color(0.19,0.23,0.22))
		area(0,10,90,8,Color(0.25,0.29,0.30))
		area(0,25,92,23,Color(0.25,0.29,0.30))
		for n in range(6):
			var status = game.lots[n].status
			var col = Color(0.25,0.54,0.38) if status=="open" else Color(0.24,0.46,0.70) if status=="owned" else Color(0.35,0.38,0.39)
			area(game.unit_x(n),-6,7.7,10,col)
			var p = point(game.unit_x(n),-6)
			draw_string(ThemeDB.fallback_font,p-Vector2(5,-3),str(n+1),HORIZONTAL_ALIGNMENT_LEFT,-1,9 if compact else 17,Color.WHITE)
		area(-37,6,11,9,Color(0.41,0.32,0.22))
		area(34,-3,6,6,Color(0.41,0.32,0.22))
		area(35,-17,12,9,Color(0.41,0.32,0.22))
		area(37,20,13,10,Color(0.41,0.32,0.22))
		area(-19,22,8,7,Color(0.40,0.46,0.62))
		mark(-37,6,"ATÖLYE",Color.WHEAT)
		mark(34,-3,"PAZAR",Color.WHEAT)
		mark(35,-17,"MAĞAZA",Color.WHEAT)
		mark(37,20,"OFİS",Color.WHEAT)
		mark(-19,22,"NAKLİYE",Color.WHEAT)
		mark(95,70,"AKARYAKIT",Color(0.5,0.8,0.9))
		mark(98,-64,"ÇARŞI / TESLİMAT",Color(0.9,0.6,0.3))
		mark(-94,62,"SERVİS",Color(0.5,0.8,0.9))
		if is_instance_valid(game.pickup):
			var truck_pos = game.pickup.position
			mark(truck_pos.x,truck_pos.z,"PICKUP",Color(0.34,0.68,1.0))
		var pos = game.pickup.position if game.drive_mode else game.player.position
		var p = point(pos.x,pos.z)
		draw_circle(p,10,Color(0.96,0.74,0.33,0.22))
		draw_circle(p,5,Color(1,0.83,0.40))
		draw_arc(p,10,0,TAU,24,Color.WHITE,1.0)
		draw_string(ThemeDB.fallback_font,Vector2(size.x-27,19),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,13 if compact else 19,Color.WHEAT)

func add_item_preview(item):
	item_preview = SubViewportContainer.new()
	item_preview.custom_minimum_size = Vector2(0,230)
	item_preview.stretch = true
	content.add_child(item_preview)
	var vp = SubViewport.new()
	vp.size = Vector2i(700,230)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	item_preview.add_child(vp)
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.075,0.095,0.11)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.78,0.82,0.88)
	e.ambient_light_energy = 0.75
	env.environment = e
	vp.add_child(env)
	var cam = Camera3D.new()
	vp.add_child(cam)
	cam.position = Vector3(1.65,1.12,2.2)
	cam.look_at(Vector3(0,0.32,0))
	cam.fov = 31
	cam.current = true
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-38,-30,0)
	light.light_energy = 1.8
	vp.add_child(light)
	var turn = Node3D.new()
	turn.name = "Turntable"
	vp.add_child(turn)
	var alias = item_alias(item)
	visual_prop(turn,alias,Vector3(0.8,0.64,0.7))

func make_pickup():
	pickup = CharacterBody3D.new()
	world.add_child(pickup)
	pickup.position = pickup_saved
	pickup.rotation.y = pickup_yaw
	pickup.set_meta("kind","pickup")
	pickup.set_meta("label","PICKUP / V: BİN  •  R: YÜKLE")
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(1.95,1.55,5.1)
	collision.shape = shape
	collision.position.y = 0.84
	pickup.add_child(collision)
	pickup_mesh = Node3D.new()
	pickup.add_child(pickup_mesh)
	# Layered body, cargo bed, bumpers, glass, wheel arches and lamps.
	var paint = materials.blue
	box(pickup_mesh,Vector3(0,0.65,0),Vector3(1.92,0.66,5.05),paint,false)
	box(pickup_mesh,Vector3(0,1.0,-1.78),Vector3(1.82,0.22,1.25),paint,false)
	box(pickup_mesh,Vector3(0,1.26,-0.65),Vector3(1.75,0.75,1.95),paint,false)
	box(pickup_mesh,Vector3(0,1.65,-0.65),Vector3(1.8,0.10,1.85),paint,false)
	var windshield = box(pickup_mesh,Vector3(0,1.36,-1.61),Vector3(1.57,0.59,0.045),materials.glass,false)
	windshield.rotation_degrees.x = -15
	box(pickup_mesh,Vector3(0,1.40,0.36),Vector3(1.49,0.51,0.045),materials.glass,false)
	box(pickup_mesh,Vector3(0,0.98,1.43),Vector3(1.78,0.12,1.96),materials.frame,false)
	for side in [-1,1]:
		box(pickup_mesh,Vector3(side*0.90,1.35,-0.65),Vector3(0.04,0.55,1.7),materials.glass,false)
		box(pickup_mesh,Vector3(side*0.91,1.10,1.45),Vector3(0.14,0.53,2.04),paint,false)
		box(pickup_mesh,Vector3(side*1.05,1.20,-1.25),Vector3(0.23,0.18,0.25),materials.frame,false)
		box(pickup_mesh,Vector3(side*0.91,0.73,-2.52),Vector3(0.37,0.20,0.06),materials.white,false)
		box(pickup_mesh,Vector3(side*0.91,0.80,2.53),Vector3(0.19,0.25,0.05),materials.red,false)
		for z in [-1.6,1.63]:
			var pivot = Node3D.new()
			pickup_mesh.add_child(pivot)
			pivot.position = Vector3(side*1.0,0.36,z)
			cylinder(pivot,Vector3.ZERO,0.39,0.33,materials.rubber,Vector3(0,0,90))
			cylinder(pivot,Vector3(side*0.19,0,0),0.23,0.045,materials.metal,Vector3(0,0,90))
			pickup_wheels.append({"node":pivot,"front":z<0})
	box(pickup_mesh,Vector3(0,0.76,2.53),Vector3(1.87,0.39,0.13),paint,false)
	box(pickup_mesh,Vector3(0,0.47,-2.58),Vector3(1.98,0.22,0.23),materials.frame,false)
	box(pickup_mesh,Vector3(0,0.47,2.60),Vector3(1.98,0.22,0.23),materials.frame,false)
	box(pickup_mesh,Vector3(0,0.76,-2.55),Vector3(1.05,0.24,0.04),materials.metal,false)
	sign3d(pickup_mesh,"EMPIRE",Vector3(0,0.84,2.62),0.18)
	refresh_cargo_models()

func build_driving():
	drive_camera = Camera3D.new()
	add_child(drive_camera)
	drive_camera.fov = 72
	drive_camera.near = 0.08
	engine_audio = AudioStreamPlayer.new()
	add_child(engine_audio)
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 16000
	stream.buffer_length = 0.12
	engine_audio.stream = stream
	engine_audio.volume_db = -18

func toggle_drive():
	if drive_mode:
		exit_pickup()
	else:
		enter_pickup()

func enter_pickup():
	if not is_instance_valid(pickup) or player.position.distance_to(pickup.position)>4.8:
		toast("Pickup'a yaklaş ve [V] bas.")
		return
	if not carried_item.is_empty():
		toast("Önce elindeki eşyayı kasaya yükle [R].")
		return
	drive_mode = true
	player.velocity = Vector3.ZERO
	player.position = pickup.position+Vector3(0,-5,0)
	player.collision_layer = 0
	player.collision_mask = 0
	drive_camera.current = true
	crosshair.hide()
	if sound_enabled:
		engine_audio.play()
		engine_playback = engine_audio.get_stream_playback()
	update_drive_camera(1.0)
	toast("W/S gaz ve geri • A/D direksiyon • SPACE fren • C kamera • V in")
	refresh_hud()

func exit_pickup():
	if not drive_mode:
		return
	if abs(drive_speed)>1.3:
		toast("Önce aracı durdur.")
		return
	drive_mode = false
	drive_speed = 0
	engine_audio.stop()
	player.position = pickup.position+pickup.global_transform.basis.x*2.0+Vector3(0,0.1,0)
	player.rotation.y = pickup.rotation.y
	player.collision_layer = 1
	player.collision_mask = 1
	player.velocity = Vector3.ZERO
	camera.current = true
	crosshair.show()
	save_game()
	refresh_hud()

func switch_drive_camera():
	if drive_mode:
		cockpit = not cockpit
		update_drive_camera(1.0)

func update_drive_camera(delta):
	var b = pickup.global_transform.basis
	if cockpit:
		drive_camera.global_position = pickup.position+b*Vector3(0,1.91,-0.78)
		drive_camera.global_rotation = Vector3(0,pickup.rotation.y,0)
	else:
		var desired = pickup.position+b*Vector3(0,3.5,7.4)
		drive_camera.global_position = drive_camera.global_position.lerp(desired,clamp(delta*8.0,0.0,1.0))
		drive_camera.look_at(pickup.position+Vector3(0,0.9,0)-b.z*1.1)

func drive_tick(delta,input: Vector2,brake: bool):
	var throttle = -input.y
	var max_speed = 21.0*(0.6+0.4*vehicle_condition/100.0)
	var acceleration = 6.5
	if fuel<=0:
		throttle = 0
	if brake:
		drive_speed = move_toward(drive_speed,0,16.0*delta)
	elif abs(throttle)>0.01:
		var desired = max_speed if throttle>0 else -7.0
		drive_speed = move_toward(drive_speed,desired,acceleration*delta)
	else:
		drive_speed = move_toward(drive_speed,0,2.3*delta)
	steering = lerp(steering,input.x,clamp(delta*7.0,0.0,1.0))
	if abs(drive_speed)>0.25:
		pickup.rotation.y -= steering*clamp(abs(drive_speed)/3.5,0.0,1.0)*sign(drive_speed)*1.25*delta/(1.0+abs(drive_speed)*0.045)
	var prev = pickup.position
	var forward = -pickup.global_transform.basis.z
	pickup.velocity = forward*drive_speed+Vector3(0,-2.2,0)
	pickup.move_and_slide()
	var horizontal = Vector2(pickup.position.x-prev.x,pickup.position.z-prev.z).length()
	odometer += horizontal
	if abs(throttle)>0.01 and fuel>0:
		fuel = max(0.0,fuel-horizontal*0.0035-delta*0.001)
	for j in range(pickup.get_slide_collision_count()):
		var col = pickup.get_slide_collision(j)
		if abs(col.get_normal().y)<0.45 and abs(drive_speed)>2.0:
			vehicle_condition = max(0,vehicle_condition-abs(drive_speed)*0.35)
			drive_speed *= 0.25
			break
	for w in pickup_wheels:
		w.node.rotation.y = -steering*0.42 if w.front else 0.0
		w.node.rotation.x += drive_speed*delta/0.39
	update_drive_camera(delta)
	if overlay=="":
		prompt.text = "[V] İn  •  [C] Kamera  •  [SPACE] Fren  •  [G] Harita"
		if pickup.position.distance_to(FUEL_POS)<10:
			prompt.text += "   |   Akaryakıt: dur ve in"
		if pickup.position.distance_to(DELIVERY_POS)<12:
			prompt.text += "   |   Çarşı teslimatı: dur ve in"
		if fuel<=0:
			prompt.text += "   |   Yakıt bitti: [T] çekici"
	update_engine()
	refresh_hud()

func update_engine():
	if not is_instance_valid(engine_audio):
		return
	if not sound_enabled:
		engine_audio.stop()
		return
	if not engine_audio.playing:
		engine_audio.play()
		engine_playback = engine_audio.get_stream_playback()
	if not engine_playback:
		return
	var frames = engine_playback.get_frames_available()
	var hz = 28.0+abs(drive_speed)*4.5
	for i in range(min(frames,1800)):
		engine_phase = fmod(engine_phase+TAU*hz/16000.0,TAU)
		var v = sin(engine_phase)*0.12+sin(engine_phase*2.0)*0.065+sin(engine_phase*3.0)*0.024
		engine_playback.push_frame(Vector2(v,v))

func recover_pickup():
	if abs(drive_speed)>1.0:
		toast("Önce dur.")
		return
	if cash<350 and fuel>0:
		toast("Çekici ücreti 350 TL.")
		return
	var cost = min(cash,350)
	cash -= cost
	expenses += cost
	pickup.position = DEPOT_POS+Vector3(0,0.05,0)
	pickup.rotation.y = 0
	drive_speed = 0
	fuel = max(fuel,5.0)
	if not drive_mode:
		player.position = pickup.position+Vector3(2.5,0.1,0)
	save_game()
	toast("Çekici pickup'ı nakliye sahasına getirdi.")

func refresh_cargo_models():
	if not is_instance_valid(pickup_mesh):
		return
	for n in cargo_models:
		if is_instance_valid(n):
			n.queue_free()
	cargo_models.clear()
	for i in range(min(cargo.size(),12)):
		var p = Vector3(-0.53+float(i%3)*0.53,1.02+float(int(i/6))*0.36,0.98+float(int(i/3)%2)*0.68)
		var node = Node3D.new()
		pickup_mesh.add_child(node)
		node.position = p
		if not imported(node,"cardboard_box_01",Vector3.ZERO,0.43):
			box(node,Vector3(0,0.18,0),Vector3(0.42,0.36,0.43),materials.box,false)
		cargo_models.append(node)

func near_unload():
	return (pickup.position.distance_to(DEPOT_POS)<12.0 or pickup.position.distance_to(DELIVERY_POS)<14.0) and (drive_mode or player.position.distance_to(pickup.position)<18.0)

func show_fuel():
	panel_start("fuel","EMPIRE AKARYAKIT","Motorin • 32 TL / litre  /  Depo 60 L")
	label(content,"Yakıt: %.1f / 60 L" % fuel,26)
	if pickup.position.distance_to(FUEL_POS)>12:
		label(content,"Pickup'ı istasyona getir.")
	else:
		for n in [5.0,15.0,60.0]:
			var amount = min(n,60.0-fuel)
			var cost = int(ceil(amount*32))
			button(content,"%.1f L  •  %s" % [amount,cash_text(cost)],func(): refuel(amount,cost),amount<0.05 or cash<cost)
	button(content,"Geri",close_panel)

func refuel(amount,cost):
	if pickup.position.distance_to(FUEL_POS)>12 or cash<cost:
		return
	fuel = min(60.0,fuel+amount)
	cash -= cost
	expenses += cost
	save_game()
	show_fuel()

func show_garage():
	panel_start("garage","ARAÇ SERVİSİ","Motor, kaporta ve yürüyen aksam.")
	var cost = int(ceil((100-vehicle_condition)*22))
	label(content,"Araç kondisyonu: %d%%" % int(vehicle_condition),24)
	button(content,"Tamir et  •  "+cash_text(cost),func(): repair_pickup(cost),cash<cost or cost==0 or pickup.position.distance_to(GARAGE_POS)>14)
	label(content,"Aracı servisin önüne park et.")
	button(content,"Geri",close_panel)

func repair_pickup(cost):
	if cash<cost or pickup.position.distance_to(GARAGE_POS)>14:
		return
	cash -= cost
	expenses += cost
	vehicle_condition = 100
	save_game()
	show_garage()

func show_delivery():
	panel_start("delivery","ÇARŞI / TESLİMAT MERKEZİ","Depo yükünü buraya getir. Günde bir ek nakliye işi mevcut.")
	label(content,"Araçta %d/12 eşya" % cargo.size(),22)
	button(content,"Yükü teslim et",show_cargo,not near_unload())
	button(content,"Günlük nakliye işi +1250 TL",complete_delivery_job,job_day==day or pickup.position.distance_to(DELIVERY_POS)>14 or odometer<50)
	button(content,"İkinci el pazarı",show_market)
	button(content,"Geri",close_panel)

func complete_delivery_job():
	if job_day==day or pickup.position.distance_to(DELIVERY_POS)>14 or odometer<50:
		return
	job_day = day
	cash += 1250
	revenue += 1250
	save_game()
	show_delivery()
	toast("Nakliye görevi tamamlandı.")

func town_road(x,z,w,d,vertical=false):
	box(world,Vector3(x,0.025,z),Vector3(w,0.05,d),materials.asphalt,false)
	var length = d if vertical else w
	for n in range(int(length/9)):
		var offset = -length/2+4.5+n*9
		var p = Vector3(x,0.055,z+offset) if vertical else Vector3(x+offset,0.055,z)
		var sz = Vector3(0.13,0.018,3.1) if vertical else Vector3(3.1,0.018,0.13)
		box(world,p,sz,materials.white,false)
	for side in [-1,1]:
		if vertical:
			box(world,Vector3(x+side*(w/2+1.0),0.055,z),Vector3(1.7,0.11,d),materials.ground,false)
		else:
			box(world,Vector3(x,0.055,z+side*(d/2+1.0)),Vector3(w,0.11,1.7),materials.ground,false)

func town_building(x,z,w,d,h,mat_key,sign_text=""):
	box(world,Vector3(x,h/2,z),Vector3(w,h,d),materials[mat_key])
	box(world,Vector3(x,h+0.15,z),Vector3(w+0.4,0.3,d+0.4),materials.roof)
	for row in range(max(1,int(h/2.8))):
		for col in range(max(1,int(w/2.7))):
			var xx = x-w/2+1.4+col*2.7
			box(world,Vector3(xx,1.6+row*2.65,z+d/2+0.035),Vector3(1.48,1.25,0.06),materials.glass,false)
			box(world,Vector3(xx,1.6+row*2.65,z-d/2-0.035),Vector3(1.48,1.25,0.06),materials.glass,false)
	box(world,Vector3(x,1.06,z+d/2+0.08),Vector3(1.25,2.1,0.12),materials.frame,false)
	if sign_text!="":
		sign3d(world,sign_text,Vector3(x,2.85,z+d/2+0.18),0.36)

func build_town():
	town_road(0,70,344,13)
	town_road(0,-64,344,13)
	town_road(70,0,13,344,true)
	town_road(-70,0,13,344,true)
	town_road(0,48,12,46,true)
	town_road(49,10,42,8)
	town_road(-49,10,42,8)
	# Gas station, market loading bay and vehicle service have interactive desks.
	var fuel_desk = box(world,Vector3(95,0.6,78),Vector3(2.0,1.2,1.2),materials.yellow)
	fuel_desk.set_meta("kind","fuel")
	fuel_desk.set_meta("label","AKARYAKIT")
	box(world,Vector3(95,4.1,78),Vector3(16,0.35,9),materials.blue)
	for x in [88,102]:
		box(world,Vector3(x,2,81),Vector3(0.35,4,0.35),materials.frame)
	sign3d(world,"EMPIRE  •  AKARYAKIT",Vector3(95,4.18,83),0.46)
	lamp(Vector3(95,3.8,78),3.2)
	service_building(98,-78,14,10,"ÇARŞI TESLİMAT","delivery")
	service_building(-94,50,14,10,"ARAÇ SERVİSİ","garage")
	# Large distinct neighborhoods, setbacks and sidewalks.
	for i in range(6):
		var x = -143.0+i*24.0
		town_building(x,-105,14,12,6.0+float(i%3)*2.8,"brick","TİCARET" if i==2 else "")
		town_building(x,108,13,14,5.5+float(i%2)*3.0,"wall","" )
	for i in range(5):
		var z = -130.0+i*26.0
		town_building(124,z,18,14,7.0+float(i%3)*3.0,"wall","")
		town_building(-125,z,17,15,5.5+float(i%2)*4.0,"brick","")
	for i in range(5):
		town_building(95+i*15,125,11,12,5.0,"wall","")
	# Street lighting and greenery along the main streets.
	for n in range(11):
		var x = -150+n*30
		for z in [60.0,-54.0]:
			cylinder(world,Vector3(x,3.1,z),0.085,6.2,materials.frame)
			box(world,Vector3(x,6.1,z),Vector3(1.25,0.12,0.30),materials.frame,false)
		make_tree(Vector3(x,0,87))
		make_tree(Vector3(x,0,-87))
	for z in [-120,-90,-30,0,30,90,120]:
		make_tree(Vector3(82,0,z))
		make_tree(Vector3(-82,0,z))
	sign3d(world,"SANAYİ  /  DEPO SAHASI",Vector3(0,3.8,46),0.48)
	sign3d(world,"ÇARŞI  →",Vector3(74,2.7,-60),0.42)
	sign3d(world,"SERVİS  ←",Vector3(-73,2.7,65),0.42)

func open_truck_cargo():
	if drive_mode:
		toast("Yük işlemi için aracı durdur ve in.")
		return
	if player.position.distance_to(pickup.position)>6.5:
		toast("Önce pickup’a yaklaş.")
		return
	show_cargo()

func return_to_menu():
	if drive_mode:
		drive_speed = 0
		exit_pickup()
	save_game()
	started = false
	show_menu()

func load_npc_profiles():
	var path = "res://data/people.json"
	if not OS.has_feature("editor"):
		var external = OS.get_executable_path().get_base_dir().path_join("Data/people.json")
		if FileAccess.file_exists(external):
			path = external
	if FileAccess.file_exists(path):
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if d is Dictionary:
			npc_profiles = d

func person_mesh(parent,variant,shirt):
	var options = ["casual","hiker","casual","hiker"]
	var id = options[variant%options.size()]
	var path = "res://assets/people/"+id+".glb"
	if not ResourceLoader.exists(path):
		path = "res://assets/people/fallback.glb"
	if ResourceLoader.exists(path):
		if not npc_asset_cache.has(path):
			npc_asset_cache[path] = load(path)
		var packed = npc_asset_cache[path]
		if not packed is PackedScene and path!="res://assets/people/fallback.glb" and ResourceLoader.exists("res://assets/people/fallback.glb"):
			packed = load("res://assets/people/fallback.glb")
		if packed is PackedScene:
			var model = packed.instantiate()
			parent.add_child(model)
			var bounds = AABB()
			var first = true
			for child in model.find_children("*","MeshInstance3D",true,false):
				var b = model.global_transform.affine_inverse()*child.global_transform*child.get_aabb()
				bounds = b if first else bounds.merge(b)
				first = false
			if not first and bounds.size.y>0.1:
				var scale_factor = 1.75/bounds.size.y
				model.scale = Vector3.ONE*scale_factor
				model.position = -Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*scale_factor
			# glTF convention: front +Z; the route controller uses -Z.
			model.rotation.y = PI
			var players = model.find_children("*","AnimationPlayer",true,false)
			var ap = players[0] if not players.is_empty() else null
			var walk = ""
			var idle = ""
			if ap:
				for clip in ap.get_animation_list():
					var key = str(clip).to_lower()
					if "walk" in key and walk=="":
						walk = str(clip)
					if "idle" in key and idle=="":
						idle = str(clip)
				if walk=="" and not ap.get_animation_list().is_empty():
					walk = str(ap.get_animation_list()[0])
				for clip in [walk,idle]:
					if clip!="":
						ap.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
				npc_animation_count += 1
			npc_model_count += 1
			return {"anim":ap,"walk":walk,"idle":idle,"limbs":[]}
	# Rounded fallback geometry when a licensed imported character is unavailable.
	var body_mat = mat(shirt,0.92)
	var skin = mat(Color(0.61,0.43,0.31),0.92)
	var pants = materials.blue
	body_part(parent,Vector3(0,1.19,0),Vector3(0.45,0.62,0.27),body_mat)
	body_part(parent,Vector3(0,1.65,0),Vector3(0.23,0.29,0.25),skin)
	body_part(parent,Vector3(0,1.76,-0.015),Vector3(0.24,0.10,0.24),materials.frame)
	var limbs = []
	for side in [-1,1]:
		var leg = Node3D.new()
		parent.add_child(leg)
		leg.position = Vector3(side*0.12,0.9,0)
		body_part(leg,Vector3(0,-0.32,0),Vector3(0.17,0.65,0.18),pants)
		box(leg,Vector3(0,-0.78,-0.045),Vector3(0.17,0.12,0.27),materials.rubber,false)
		limbs.append(leg)
		var arm = Node3D.new()
		parent.add_child(arm)
		arm.position = Vector3(side*0.27,1.43,0)
		body_part(arm,Vector3(0,-0.25,0),Vector3(0.13,0.49,0.14),body_mat)
		body_part(arm,Vector3(0,-0.51,0),Vector3(0.115,0.13,0.115),skin)
		limbs.append(arm)
	return {"anim":null,"walk":"","idle":"","limbs":limbs}

func body_part(parent,pos,sz,material):
	var mesh = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 16
	sphere.rings = 8
	mesh.mesh = sphere
	mesh.material_override = material
	parent.add_child(mesh)
	mesh.position = pos
	mesh.scale = sz
	return mesh

func spawn_person(name,role,route,variant,shirt,favorite="Ev eşyası",budget=1.0):
	var n = StaticBody3D.new()
	world.add_child(n)
	n.position = route[0]
	n.collision_layer = 2
	n.collision_mask = 0
	n.set_meta("kind","npc")
	n.set_meta("person",visitors.size())
	n.set_meta("label",name+" / "+role_title(role)+" • KONUŞ")
	var col = CollisionShape3D.new()
	var cap = CapsuleShape3D.new()
	cap.radius = 0.30
	cap.height = 1.75
	col.shape = cap
	col.position.y = 0.88
	n.add_child(col)
	var mesh = person_mesh(n,variant,shirt)
	var badge = sign3d(n,name+"  •  "+role_title(role),Vector3(0,2.0,0),0.16)
	badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	badge.visibility_range_end = 12.0
	var person = {"node":n,"name":name,"role":role,"route":route,"step":1%route.size(),"wait":float(variant%3),"speed":1.15+float(variant%3)*0.15,"anim":mesh.anim,"walk":mesh.walk,"idle":mesh.idle,"limbs":mesh.limbs,"last_anim":"","favorite":favorite,"budget":budget}
	if role=="staff" or role=="customer":
		n.visible = false
		n.collision_layer = 0
	visitors.append(person)

func role_title(role):
	match role:
		"rival": return "Alıcı"
		"worker": return "Görevli"
		"customer": return "Müşteri"
		"staff": return "Çalışan"
		_: return "Kasaba sakini"

func set_person_animation(p,moving):
	if not is_instance_valid(p.anim):
		return
	var desired = p.walk if moving else p.idle
	if desired=="":
		if p.walk!="" and p.last_anim!="paused":
			p.anim.play(p.walk)
			p.anim.advance(0.0)
			p.anim.pause()
			p.last_anim = "paused"
		return
	if p.last_anim!=desired:
		p.anim.play(desired,0.18)
		p.last_anim = desired
	p.anim.speed_scale = 0.90 if moving else 1.0

func populate_town():
	# Authored paths avoid buildings and drive lanes. No global navmesh yet.
	var colors = [Color(0.20,0.33,0.42),Color(0.47,0.26,0.21),Color(0.34,0.40,0.25),Color(0.34,0.27,0.36)]
	spawn_person("Ayşe","worker",[Vector3(32,0,0),Vector3(35,0,0),Vector3(38,0,0)],4,colors[0])
	spawn_person("Kaan","worker",[Vector3(-39,0,11),Vector3(-34,0,11),Vector3(-32,0,13)],5,colors[1])
	spawn_person("Ece","resident",[Vector3(79,0,49),Vector3(79,0,64),Vector3(79,0,82)],6,colors[2])
	spawn_person("Onur","resident",[Vector3(-79,0,-78),Vector3(-79,0,-48),Vector3(-79,0,-24)],7,colors[3])
	spawn_person("Deniz","resident",[Vector3(89,0,-54),Vector3(113,0,-54),Vector3(120,0,-54)],8,colors[0])
	spawn_person("Zeynep","resident",[Vector3(-115,0,80),Vector3(-92,0,80),Vector3(-78,0,80)],9,colors[1])
	# Shop routes begin outside and stop at the customer side of the counter.
	spawn_person("Buse","customer",[Vector3(31,0,-10),Vector3(32,0,-15.5),Vector3(34,0,-11)],10,colors[2],"Antika",1.18)
	spawn_person("Emre","customer",[Vector3(39,0,-10),Vector3(38,0,-15.4),Vector3(37,0,-10)],11,colors[3],"Elektronik",1.12)
	spawn_person("Fatih","customer",[Vector3(34,0,-8.8),Vector3(35,0,-15.4),Vector3(33,0,-9.5)],12,colors[0],"Alet",1.04)
	spawn_person("Elif","customer",[Vector3(41,0,-10),Vector3(39,0,-14.6),Vector3(40,0,-10)],13,colors[1],"Ev eşyası",1.08)
	spawn_person("Aslı","staff",[Vector3(34,0,-17),Vector3(36,0,-17),Vector3(35,0,-17.4)],14,colors[2])
	print("NPC_ASSETS imported=",npc_model_count," animated=",npc_animation_count," total=",visitors.size())

func customer_purchase(name,favorite,budget):
	if shop_level==0 or shop_stock.is_empty():
		return false
	var choices = []
	for i in range(shop_stock.size()):
		if category(shop_stock[i])==favorite:
			choices.append(i)
	if choices.is_empty():
		for i in range(shop_stock.size()):
			choices.append(i)
	var idx = choices[rng.randi_range(0,choices.size()-1)]
	var item = shop_stock[idx]
	var fair = max(1,sale_value(item))
	var ask = int(item.get("ask",fair))
	var ratio = float(ask)/float(fair)
	var chance = clamp(0.68*budget-ratio*0.36+shop_level*0.06+(0.12 if shop_staff else 0.0),0.0,0.90)
	if ratio>budget*1.55 or rng.randf()>chance:
		return false
	cash += ask
	revenue += ask
	sold += 1
	reputation += 1
	customer_sales_today += 1
	last_customer_name = name
	buyer_history.push_front({"day":day,"name":name,"item":item.name,"amount":ask})
	if buyer_history.size()>30:
		buyer_history.pop_back()
	shop_stock.remove_at(idx)
	refresh_shop()
	save_game()
	refresh_hud()
	toast(name+" mağazadan "+item.name+" aldı • "+cash_text(ask))
	play_effect("cash")
	if started and overlay=="":
		speak("customer_sale","Mağazanızda yeni bir satış gerçekleşti.",3.5)
	return true

func change_ask(idx,factor):
	if idx>=shop_stock.size():
		return
	var item = shop_stock[idx]
	item.ask = clamp(int(float(item.get("ask",sale_value(item)))*factor),max(1,int(sale_value(item)*0.4)),max(1,int(sale_value(item)*3.0)))
	save_game()
	show_shop()

func talk_to_person(idx):
	if idx<0 or idx>=visitors.size():
		return
	var p = visitors[idx]
	active_customer = idx
	var n = p.node
	var target_pos = player.global_position
	target_pos.y = n.position.y
	if n.position.distance_to(target_pos)>0.1:
		n.look_at(target_pos,Vector3.UP)
	p.wait = 6.0
	var defaults = {"rival":"İhale fiyatları hızla değişiyor. Ben kendi alanımdaki ürünleri takip ediyorum.","worker":"Depolar, çarşı ve servis haritada işaretli. İşin düşerse uğra.","resident":"Kasabada işler sabah erken başlar.","customer":"Raflarda ilgimi çeken bir ürün var mı diye bakıyorum.","staff":"Mağazadaki müşterilere yardımcı oluyorum."}
	var lines = npc_profiles.get(p.role,[])
	var dialogue = defaults.get(p.role,"Merhaba.")
	var clip = ""
	if lines is Array and not lines.is_empty():
		var line_id = rng.randi_range(0,lines.size()-1)
		dialogue = str(lines[line_id])
		clip = str(p.role)+"_"+str(line_id)
	if clip!="":
		speak(clip,p.name+": "+dialogue,6.0)
	panel_start("talk",p.name+"  /  "+role_title(p.role),dialogue)
	if p.role=="rival":
		for r in rival_roster:
			if r.name==p.name:
				label(content,"Uzmanlık: "+r.fav+" • Teklif tarzı: "+r.style,19)
		button(content,"Bugünün ihaleleri",show_auctions)
	elif p.role=="customer":
		label(content,"İlgilendiği kategori: "+p.favorite,19)
		if shop_level>0:
			button(content,"Rafları göster",show_shop)
	elif p.role=="staff":
		button(content,"Personel yönetimi",show_staff)
	elif p.role=="worker":
		button(content,"Kasaba haritası",show_map)
	button(content,"Görüşürüz",close_panel)

func show_staff():
	panel_start("staff","MAĞAZA PERSONELİ","Aslı • Satış danışmanı • 450 TL/gün. Satış olasılığını artırır.")
	if shop_level==0:
		label(content,"Önce mağazanı aç.")
	elif shop_staff:
		label(content,"Aslı çalışıyor. Gün sonu maaşı kasadan ödenir.",20)
		button(content,"İşten çıkar",func(): shop_staff=false; save_game(); show_staff())
	else:
		button(content,"Aslı’yı işe al • 450 TL/gün",func(): hire_staff(),cash<450)
	button(content,"Mağazaya dön",show_shop)

func hire_staff():
	if shop_level>0 and cash>=450 and not shop_staff:
		shop_staff = true
		save_game()
	show_staff()

func show_people():
	panel_start("people","KASABA / İNSANLAR","Rakipler, görevliler ve müşteriler. Karaktere yaklaş ve E ile konuş.")
	label(content,"Bugün %d ziyaret • %d mağaza satışı" % [customer_visits_today,customer_sales_today],22)
	for p in visitors:
		label(content,p.name+"  •  "+role_title(p.role),16)
	button(content,"Personel yönetimi",show_staff)
	button(content,"Müşteri satış geçmişi",show_buyer_history)
	button(content,"Geri",close_panel)

func show_buyer_history():
	panel_start("buyer_history","MÜŞTERİ SATIŞLARI","Son 30 mağaza satışı.")
	if buyer_history.is_empty():
		label(content,"Henüz müşteri satışı yok.")
	for h in buyer_history:
		label(content,"Gün %d  •  %s  •  %s  •  %s" % [int(h.day),h.name,h.item,cash_text(h.amount)],18)
	button(content,"Kasaba rehberi",show_people)
	button(content,"Geri",close_panel)

func build_audio():
	for id in ["Music","Effects","Voice","Ambience"]:
		if AudioServer.get_bus_index(id)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,id)
	menu_music = make_audio_player("Music")
	town_ambience = make_audio_player("Ambience")
	voice_player = make_audio_player("Voice")
	sfx_player = make_audio_player("Effects")
	step_player = make_audio_player("Effects")
	if ResourceLoader.exists("res://assets/fonts/display.ttf"):
		font_display = load("res://assets/fonts/display.ttf")
	if ResourceLoader.exists("res://assets/fonts/body.ttf"):
		font_body = load("res://assets/fonts/body.ttf")
	sync_audio()

func make_audio_player(bus):
	var p = AudioStreamPlayer.new()
	add_child(p)
	p.bus = bus
	return p

func sync_audio():
	for pair in [["Music",music_volume],["Effects",effects_volume],["Voice",voices_volume],["Ambience",ambience_volume]]:
		var index = AudioServer.get_bus_index(pair[0])
		if index>=0:
			AudioServer.set_bus_volume_db(index,linear_to_db(max(0.001,float(pair[1]))))
			AudioServer.set_bus_mute(index,not sound_enabled or float(pair[1])<=0.001)
	if is_instance_valid(engine_audio):
		engine_audio.bus = "Effects"
	if is_instance_valid(audio_player):
		audio_player.bus = "Effects"

func audio_slider(name,value,key):
	var row = HBoxContainer.new()
	content.add_child(row)
	var l = label(row,name,18)
	l.custom_minimum_size.x = 185
	var slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = 1
	slider.step = 0.05
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	var amount = label(row,"%d%%" % int(value*100),16)
	amount.custom_minimum_size.x = 56
	slider.value_changed.connect(func(v):
		match key:
			"music": music_volume=v
			"effects": effects_volume=v
			"voice": voices_volume=v
			"ambient": ambience_volume=v
		amount.text="%d%%" % int(v*100)
		sync_audio()
	)

func stream_for(id,loop=false):
	if audio_cache.has(id):
		return audio_cache[id]
	var path = "res://assets/audio/"+id+".wav"
	if not ResourceLoader.exists(path):
		return null
	var stream = load(path)
	if stream is AudioStreamWAV and loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length()*stream.mix_rate)
	audio_cache[id] = stream
	return stream

func play_effect(id,db=-6):
	if not sound_enabled or not is_instance_valid(sfx_player):
		return
	var stream = stream_for(id)
	if stream:
		sfx_player.stream = stream
		sfx_player.volume_db = db
		sfx_player.play()

func play_step():
	if not sound_enabled:
		return
	var stream = stream_for("step_"+str(rng.randi_range(0,3)))
	if stream:
		step_player.stream = stream
		step_player.volume_db = -12
		step_player.pitch_scale = rng.randf_range(0.93,1.07)
		step_player.play()

func speak(id,text,duration=4.0):
	if sound_enabled and is_instance_valid(voice_player):
		var stream = stream_for("voice_"+id)
		if stream:
			voice_player.stream = stream
			voice_player.volume_db = -1
			voice_player.play()
			duration = max(duration,stream.get_length()+0.4)
	if subtitles_on and is_instance_valid(subtitle_box):
		subtitle_label.text = text
		subtitle_box.show()
		subtitle_timer = duration

func setup_presentation(root):
	menu_shade = TextureRect.new()
	root.add_child(menu_shade)
	menu_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menu_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g = Gradient.new()
	g.offsets = PackedFloat32Array([0.0,0.34,0.66,1.0])
	g.colors = PackedColorArray([Color(0.025,0.037,0.043,0.99),Color(0.025,0.037,0.043,0.93),Color(0.025,0.037,0.043,0.25),Color(0.025,0.037,0.043,0.02)])
	var tex = GradientTexture2D.new()
	tex.gradient = g
	tex.width = 1024
	tex.height = 8
	tex.fill_from = Vector2.ZERO
	tex.fill_to = Vector2(1,0)
	menu_shade.texture = tex
	menu_info = Control.new()
	root.add_child(menu_info)
	menu_info.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top = Label.new()
	menu_info.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	top.offset_left = -350
	top.offset_right = -35
	top.offset_top = 35
	top.offset_bottom = 75
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.text = "EMPIRE STUDIO   /   2026"
	top.add_theme_font_size_override("font_size",18)
	top.add_theme_constant_override("outline_size",5)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bottom = Label.new()
	menu_info.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	bottom.offset_left = -560
	bottom.offset_right = -35
	bottom.offset_top = -90
	bottom.offset_bottom = -26
	bottom.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bottom.text = "EMPIRE TOWN\nSANAYİ BÖLGESİ  /  AÇIK DÜNYA"
	bottom.add_theme_font_size_override("font_size",18)
	bottom.add_theme_constant_override("outline_size",5)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_info.hide()
	menu_shade.hide()

func build_subtitles(root):
	subtitle_box = PanelContainer.new()
	root.add_child(subtitle_box)
	subtitle_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	subtitle_box.offset_left = -475
	subtitle_box.offset_right = 475
	subtitle_box.offset_top = -238
	subtitle_box.offset_bottom = -178
	subtitle_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	subtitle_box.add_theme_stylebox_override("panel",style(Color(0.02,0.03,0.04,0.89),Color(0.37,0.38,0.36),5))
	subtitle_label = Label.new()
	subtitle_box.add_child(subtitle_label)
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.add_theme_font_size_override("font_size",20)
	subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	subtitle_box.hide()

func update_presentation(delta):
	if not is_instance_valid(menu_music):
		return
	var mode = "menu" if not started else "town"
	if music_mode!=mode:
		music_mode=mode
		menu_music.stop()
		town_ambience.stop()
		var p = menu_music if mode=="menu" else town_ambience
		var stream = stream_for("menu_theme" if mode=="menu" else "town_ambient",true)
		if stream:
			p.stream = stream
			p.volume_db = -4 if mode=="menu" else -12
			p.play()
		sync_audio()
	if subtitle_timer>0:
		subtitle_timer -= delta
		if subtitle_timer<=0 and is_instance_valid(subtitle_box):
			subtitle_box.hide()

func show_help():
	panel_start("help","SAHA REHBERİ","Depo avcılığına başlamak için aşağıdaki kontrolleri kullan.")
	label(content,"01  /  İHALE VE KEŞİF",19,Color(0.89,0.75,0.49))
	label(content,"WASD: yürü • Shift: koş • Fare: bak • E: etkileşim / konuş\nTAB: ihaleler • I: envanter • M: pazar • J: işletme")
	label(content,"02  /  ARAÇ VE NAKLİYE",19,Color(0.89,0.75,0.49))
	label(content,"V: araca bin / in • C: kamera • Space: fren\nR: yükle • L: yük işlemleri • T: çekici")
	label(content,"03  /  KASABA VE KARİYER",19,Color(0.89,0.75,0.49))
	label(content,"G: harita • K: kasaba rehberi • Q: mağaza\nN: yeni gün • F: el feneri • F11: tam ekran")
	button(content,"Ana menü",show_menu)

func item_alias(item):
	var t = str(item.get("type","crate"))
	if t in ["bike","suitcase","table","toolbox","speaker","vacuum","bag","lamp","junk","tote","typewriter","guitar"]:
		return t
	return prop_alias.get(t,"crate")

func ensure_layout(lot,n):
	if not lot.has("layout_seed"):
		lot.layout_seed = int(day)*19073+n*811+int(lot.get("start",1000))*13
	if not lot.has("fill"):
		lot.fill = 0 if lot.items.size()<8 else 1 if lot.items.size()<11 else 2
	if not lot.has("theme"):
		lot.theme = THEMES[n]

func storage_layout(n,idx):
	var lot = lots[n]
	var r = RandomNumberGenerator.new()
	r.seed = int(lot.layout_seed)+idx*65537
	var side = -1.0 if idx%2==0 else 1.0
	var x = side*(1.79+r.randf_range(-0.23,0.30))
	var z = -2.5-int(idx/2)*1.48+r.randf_range(-0.10,0.10)
	var alias = item_alias(lot.items[idx])
	var visible = alias in ["chair","tv","bike","table","toolbox","speaker","vacuum","lamp","guitar","typewriter"] or r.randf()<0.28
	var container = "visible" if visible else ["cardboard_box_01","wooden_crate_02","tote","suitcase","bag"][r.randi_range(0,4)]
	var size = Vector3(r.randf_range(0.64,0.94),r.randf_range(0.52,0.80),r.randf_range(0.61,0.90))
	if visible and alias in ["chair","bike","table","toolbox","vacuum"]:
		size = Vector3(1.04,1.06,0.91)
	elif visible and alias in ["guitar","lamp"]:
		size = Vector3(0.58,1.12,0.55)
	return {"x":x,"z":z,"yaw":r.randf_range(-0.40,0.40),"size":size,"container":container}

func clear_lot_decor(n):
	for p in interior_nodes.duplicate():
		if is_instance_valid(p) and int(p.get_meta("unit",-1))==n:
			interior_nodes.erase(p)
			p.queue_free()

func decor_item(n,alias,pos,sz,yaw=0.0):
	var root = Node3D.new()
	world.add_child(root)
	root.position = Vector3(unit_x(n)+pos.x,pos.y,pos.z)
	root.rotation.y = yaw
	root.set_meta("unit",n)
	visual_prop(root,alias,sz)
	interior_nodes.append(root)

func furnish_lot(n):
	var lot = lots[n]
	var r = RandomNumberGenerator.new()
	r.seed = int(lot.layout_seed)+8713
	var pool = [
		["bag","suitcase","chair","tote","cardboard_box_01","lamp"],
		["chair","table","bag","suitcase","lamp","cardboard_box_01"],
		["tv","speaker","tech","radio","cardboard_box_01","tote"],
		["toolbox","pallet","barrel","tote","junk","tool"],
		["book","art","guitar","suitcase","typewriter","wooden_crate_02"],
		["chair","art","table","wooden_crate_02","suitcase","collect"]][n]
	for i in range(3+int(lot.fill)*2):
		var side = -1.0 if i%2==0 else 1.0
		var alias = pool[i%pool.size()]
		var p = Vector3(side*(3.16+r.randf_range(-0.1,0.1)),0.045,-3.15-int(i/2)*1.80)
		var sz = Vector3(0.77,0.71,0.68)
		if alias in ["chair","table","barrel","toolbox","guitar","lamp"]:
			sz = Vector3(0.83,1.03,0.73)
		decor_item(n,alias,p,sz,r.randf_range(-0.30,0.30))
	for k in range(2+int(lot.fill)):
		decor_item(n,"cardboard_box_01" if k%2==0 else "wooden_crate_02",Vector3(-2.65+float(k%2)*5.3,0.045+int(k/2)*0.55,-10.15),Vector3(0.82,0.50,0.72),r.randf_range(-0.13,0.13))
	if n in [0,1,5]:
		decor_item(n,"mattress",Vector3(-3.4,0.04,-8.6),Vector3(0.34,1.7,1.15))
	for i in range(5):
		var p = box(world,Vector3(unit_x(n)+r.randf_range(-2.9,2.9),0.04,r.randf_range(-10,-1.8)),Vector3(r.randf_range(0.18,0.56),0.003,r.randf_range(0.12,0.36)),materials.stain,false)
		p.set_meta("unit",n)
		p.rotation.y = r.randf_range(0,TAU)
		interior_nodes.append(p)

func visual_prop(parent,alias,sz):
	if imported(parent,alias,Vector3.ZERO,max(sz.x,sz.y,sz.z)):
		realism_imports += 1
		return
	var h=sz.y
	var w=sz.x
	var d=sz.z
	match alias:
		"cardboard_box_01","crate","wooden_crate_02":
			var wood = alias=="wooden_crate_02"
			box(parent,Vector3(0,h*0.5,0),sz,materials.wood if wood else materials.box,false)
			if wood:
				for z in [-d*0.51,d*0.51]:
					for y in [h*0.12,h*0.87]:
						box(parent,Vector3(0,y,z),Vector3(w*1.03,h*0.13,0.035),materials.wood,false)
			else:
				box(parent,Vector3(0,h+0.004,0),Vector3(w*0.17,0.008,d),materials.tape,false)
				box(parent,Vector3(0,h*0.5,d*0.503),Vector3(w*0.17,h,0.008),materials.tape,false)
				box(parent,Vector3(w*0.28,h*0.73,d*0.509),Vector3(w*0.25,h*0.13,0.009),materials.white,false)
		"tote","toolbox","suitcase":
			box(parent,Vector3(0,h*0.48,0),Vector3(w,h*0.94,d),materials.blue if alias=="tote" else materials.frame,false)
			box(parent,Vector3(0,h*0.96,0),Vector3(w*1.06,h*0.12,d*1.06),materials.metal,false)
			for x in [-w*0.34,w*0.34]:
				box(parent,Vector3(x,h*0.74,d*0.51),Vector3(w*0.11,h*0.16,0.025),materials.metal,false)
			box(parent,Vector3(0,h*1.06,0),Vector3(w*0.36,h*0.11,d*0.10),materials.rubber,false)
		"bag","junk","mattress":
			body_part(parent,Vector3(0,h*0.46,0),sz,materials.rubber if alias=="junk" else materials.fabric)
			if alias!="mattress":
				box(parent,Vector3(0,h*0.83,0),Vector3(w*0.24,h*0.18,d*0.22),materials.rubber,false)
		"chair","table":
			var chair = alias=="chair"
			var y = h*0.47 if chair else h*0.90
			box(parent,Vector3(0,y,0),Vector3(w,y*0.14,d),materials.wood,false)
			for x in [-w*0.40,w*0.40]:
				for z in [-d*0.39,d*0.39]:
					box(parent,Vector3(x,y*0.5,z),Vector3(w*0.075,y,d*0.075),materials.wood,false)
			if chair:
				box(parent,Vector3(0,h*0.76,-d*0.40),Vector3(w*0.88,h*0.47,d*0.12),materials.fabric,false)
		"tv","speaker","radio","tech","typewriter":
			box(parent,Vector3(0,h*0.5,0),sz,materials.frame,false)
			if alias=="speaker":
				cylinder(parent,Vector3(0,h*0.38,d*0.51),w*0.29,0.025,materials.rubber,Vector3(90,0,0))
				cylinder(parent,Vector3(0,h*0.77,d*0.51),w*0.14,0.025,materials.metal,Vector3(90,0,0))
			else:
				box(parent,Vector3(0,h*0.59,d*0.51),Vector3(w*0.78,h*0.60,0.03),materials.glass,false)
				box(parent,Vector3(0,h*0.12,d*0.53),Vector3(w*0.60,h*0.06,0.02),materials.metal,false)
		"bike":
			for z in [-d*0.33,d*0.33]:
				cylinder(parent,Vector3(0,h*0.30,z),h*0.27,w*0.10,materials.rubber,Vector3(0,0,90))
				cylinder(parent,Vector3(0,h*0.30,z),h*0.20,w*0.12,materials.metal,Vector3(0,0,90))
			box(parent,Vector3(0,h*0.58,0),Vector3(w*0.14,h*0.12,d*0.68),materials.red,false)
			box(parent,Vector3(0,h*0.77,-d*0.24),Vector3(w*0.62,h*0.08,d*0.08),materials.frame,false)
		"guitar","lamp","vacuum":
			body_part(parent,Vector3(0,h*0.31,0),Vector3(w*0.72,h*0.55,d*0.62),materials.wood if alias=="guitar" else materials.blue)
			box(parent,Vector3(0,h*0.73,0),Vector3(w*0.14,h*0.55,d*0.13),materials.wood,false)
			if alias=="lamp":
				cylinder(parent,Vector3(0,h*0.84,0),w*0.36,h*0.25,materials.cream)
		"book","art":
			for i in range(3):
				var p=box(parent,Vector3(0,h*(0.15+i*0.28),0),Vector3(w,h*0.23,d),materials.wood if i%2==0 else materials.cream,false)
				p.rotation.y=float(i)*0.08
		"barrel":
			cylinder(parent,Vector3(0,h*0.5,0),w*0.43,h,materials.blue)
		_:
			box(parent,Vector3(0,h*0.5,0),sz,materials.box,false)

func build_american_unit(n):
	var x=unit_x(n)
	var paint=materials.door_blue if n%3!=1 else materials.door_orange
	box(world,Vector3(x,0.018,-6),Vector3(7.8,0.036,10),materials.ground,false)
	box(world,Vector3(x,2,-11),Vector3(8,4,0.32),materials.cream)
	for side in [-1,1]:
		box(world,Vector3(x+side*3.95,2,-6),Vector3(0.24,4,10),materials.wall)
		box(world,Vector3(x+side*3.66,1.55,-0.92),Vector3(0.54,3.1,0.55),materials.cream)
		box(world,Vector3(x+side*3.35,1.55,-0.81),Vector3(0.085,3.1,0.18),materials.metal,false)
		cylinder(world,Vector3(x+side*3.50,0.50,-0.14),0.12,1.0,materials.yellow)
		box(world,Vector3(x+side*3.70,0.16,-0.59),Vector3(0.48,0.27,0.09),materials.rust,false)
	box(world,Vector3(x,4.06,-6),Vector3(8,0.22,10.2),materials.roof)
	for j in [-1,1]:
		var roof=box(world,Vector3(x,4.32,-6+j*2.0),Vector3(8.05,0.18,6.25),materials.metal,false)
		roof.rotation_degrees.x=j*5
	box(world,Vector3(x,3.64,-0.90),Vector3(8,0.72,0.40),materials.cream)
	box(world,Vector3(x,4.05,-0.66),Vector3(8.03,0.19,0.24),materials.door_blue,false)
	for k in range(19):
		box(world,Vector3(x-3.8+k*0.42,3.65,-0.67),Vector3(0.035,0.56,0.028),materials.metal,false)
	box(world,Vector3(x,3.66,-0.63),Vector3(1.48,0.44,0.05),materials.frame,false)
	sign3d(world,"%03d" % (101+n),Vector3(x,3.66,-0.59),0.35)
	var door=box(world,Vector3(x,1.57,-1),Vector3(6.6,3.12,0.16),paint)
	door.set_meta("kind","door")
	door.set_meta("index",n)
	doors.append(door)
	for j in range(24):
		box(door,Vector3(0,-1.48+j*0.126,0.092),Vector3(6.56,0.024,0.05),materials.metal,false)
	box(door,Vector3(0,-1.41,0.11),Vector3(6.58,0.16,0.09),materials.frame,false)
	box(door,Vector3(2.63,-0.30,0.15),Vector3(0.24,0.20,0.09),materials.metal,false)
	box(door,Vector3(2.63,-0.30,0.23),Vector3(0.10,0.13,0.08),materials.yellow,false)
	box(door,Vector3(0,-1.14,0.18),Vector3(0.42,0.09,0.12),materials.frame,false)
	for i in range(7):
		var p=box(door,Vector3(-3.10+i*0.92,-1.36+float(i%3)*0.05,0.121),Vector3(0.22+0.07*(i%3),0.10+0.025*(i%4),0.007),materials.rust,false)
		p.rotation.z=float(i%3)*0.07
	for zz in [-3.1,-6.2,-9.1]:
		box(world,Vector3(x,3.91,zz),Vector3(7.70,0.12,0.14),materials.frame,false)
	lamp(Vector3(x,3.72,-5.4),2.5)
	lamp(Vector3(x,3.72,-9.1),1.3)
	box(world,Vector3(x-3.67,3.45,-6),Vector3(0.065,0.065,9.4),materials.metal,false)

func chain_fence(a:Vector3,b:Vector3):
	var length=a.distance_to(b)
	var frame=Node3D.new()
	world.add_child(frame)
	frame.position=(a+b)*0.5
	frame.rotation.y=atan2(-(b.z-a.z),b.x-a.x)
	var mesh=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES,materials.metal)
	var half=length*0.5
	for i in range(int(length/0.28)+10):
		var x=-half-2.1+i*0.28
		for d in [-1.0,1.0]:
			var ax=x if d>0 else x+2.1
			var bx=x+2.1 if d>0 else x
			var t0=max(0.0,(-half-ax)/2.1) if d>0 else max(0.0,(ax-half)/2.1)
			var t1=min(1.0,(half-ax)/2.1) if d>0 else min(1.0,(ax+half)/2.1)
			if t1>t0:
				mesh.surface_add_vertex(Vector3(lerp(ax,bx,t0),0.08+2.1*t0,0))
				mesh.surface_add_vertex(Vector3(lerp(ax,bx,t1),0.08+2.1*t1,0))
	mesh.surface_end()
	var mi=MeshInstance3D.new()
	mi.mesh=mesh
	frame.add_child(mi)
	for y in [0.1,2.2]:
		box(frame,Vector3(0,y,0),Vector3(length,0.075,0.075),materials.metal,false)
	for i in range(int(ceil(length/3.0))+1):
		cylinder(frame,Vector3(min(half,-half+i*3.0),1.14,0),0.055,2.28,materials.metal)
	var body=StaticBody3D.new()
	frame.add_child(body)
	var col=CollisionShape3D.new()
	var shape=BoxShape3D.new()
	shape.size=Vector3(length,2.2,0.08)
	col.shape=shape
	col.position.y=1.1
	body.add_child(col)

func facility_signs():
	box(world,Vector3(0,4.72,-0.78),Vector3(10.4,1.05,0.16),materials.door_blue,false)
	sign3d(world,"EMPIRE SELF STORAGE",Vector3(0,4.85,-0.66),0.49)
	sign3d(world,"PUBLIC AUCTIONS  /  UNIT 101-106",Vector3(0,4.48,-0.66),0.20)
	for side in [-1,1]:
		cylinder(world,Vector3(side*7.0,2.3,43.5),0.12,4.6,materials.metal)
	box(world,Vector3(0,4.48,43.5),Vector3(14.2,0.35,0.35),materials.door_blue,false)
	sign3d(world,"EMPIRE SELF STORAGE",Vector3(0,4.48,43.72),0.32)
	for i in range(3):
		var p=Vector3(-27.7,1.1,-0.1+i*2.0)
		box(world,p,Vector3(0.10,1.9,0.10),materials.frame,false)
		var board=box(world,p+Vector3(0,0.65,0.06),Vector3(1.45,0.70,0.08),materials.cream,false)
		sign3d(board,["AUCTION TODAY","NO TRESPASSING","OFFICE →"][i],Vector3(0,0,0.055),0.13)

func realism_exterior():
	var booth=Node3D.new()
	world.add_child(booth)
	booth.position=Vector3(10,0,42)
	box(booth,Vector3(0,1.25,0),Vector3(2.8,2.5,2.5),materials.cream)
	box(booth,Vector3(0,2.58,0),Vector3(3.2,0.18,2.9),materials.door_blue,false)
	box(booth,Vector3(0,1.63,-1.27),Vector3(1.85,0.86,0.045),materials.glass,false)
	box(booth,Vector3(-1.42,1.60,0),Vector3(0.04,0.85,1.45),materials.glass,false)
	sign3d(booth,"SECURITY",Vector3(0,2.18,1.28),0.22)
	box(world,Vector3(34,3.0,0),Vector3(6.7,0.18,1.75),materials.door_blue,false)
	sign3d(world,"PAYMENT OFFICE",Vector3(34,3.10,0.90),0.28)
	for i in range(3):
		var x=-24.0+i*24.0
		box(world,Vector3(x,3.85,-0.35),Vector3(0.08,0.08,0.55),materials.metal,false)
		var cam=box(world,Vector3(x,3.83,0.02),Vector3(0.21,0.19,0.37),materials.cream,false)
		cam.rotation_degrees.x=-17
		box(cam,Vector3(0,0,-0.195),Vector3(0.13,0.12,0.022),materials.glass,false)
	for n in range(6):
		var x=unit_x(n)
		for z in [1.2,2.65]:
			for side in [-1,1]:
				box(world,Vector3(x+side*3.20,0.043,z),Vector3(0.11,0.009,1.10),materials.yellow,false)
		box(world,Vector3(x,0.042,0.85),Vector3(6.25,0.009,0.08),materials.yellow,false)
	for i in range(9):
		var x=-43.0+i*10.6
		box(world,Vector3(x,0.049,16.5),Vector3(0.52,0.018,0.46),materials.frame,false)
		for j in range(7):
			box(world,Vector3(x-0.23+j*0.076,0.061,16.5),Vector3(0.035,0.009,0.43),materials.metal,false)
	var r=RandomNumberGenerator.new()
	r.seed=49192
	for i in range(32):
		var p=Vector3(r.randf_range(-45,45),0.064,r.randf_range(1.8,36))
		var direction=r.randf_range(0,TAU)
		for k in range(r.randi_range(2,4)):
			var length=r.randf_range(0.18,0.72)
			var seg=box(world,p+Vector3(sin(direction)*length*0.5,0,cos(direction)*length*0.5),Vector3(0.018,0.005,length),materials.stain,false)
			seg.rotation.y=direction
			p+=Vector3(sin(direction)*length,0,cos(direction)*length)
			direction+=r.randf_range(-0.65,0.65)

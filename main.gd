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
	["Fotoğraf lensi",2300,9000,"camera"], ["Plak çalar",900,4500,"radio"]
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
	load_game()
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
		"box": mat(Color(0.55,0.36,0.20),0.95),
		"tape": mat(Color(0.77,0.66,0.44),0.7),
		"wood": mat(Color(0.38,0.24,0.14),0.85),
		"yellow": mat(Color(0.86,0.57,0.14),0.6),
		"asphalt": mat(Color(0.22,0.23,0.22),0.98,0.0,"floor",0.35),
		"white": mat(Color(0.9,0.89,0.81),0.7),
		"glass": mat(Color(0.17,0.29,0.32),0.18,0.32),
		"grass": mat(Color(0.28,0.34,0.22),0.98),
		"brick": mat(Color(0.54,0.34,0.25),0.92,0.0,"wall",0.65),
		"blue": mat(Color(0.16,0.27,0.35),0.72,0.25),
		"rubber": mat(Color(0.07,0.08,0.09),0.98),
		"red": mat(Color(0.56,0.13,0.09),0.65,0.25)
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
	box(world,Vector3(0,0.005,10),Vector3(90,0.03,8),materials.asphalt,false)
	for n in range(-9,10):
		box(world,Vector3(n*4.4,0.03,10),Vector3(2.4,0.03,0.11),materials.white,false)
	for n in range(UNIT_COUNT):
		var x = unit_x(n)
		box(world,Vector3(x,0.02,-6),Vector3(7.8,0.04,10),materials.ground,false)
		box(world,Vector3(x,2.0,-11),Vector3(8,4,0.32),materials.wall)
		box(world,Vector3(x-3.95,2,-6),Vector3(0.25,4,10),materials.wall)
		box(world,Vector3(x+3.95,2,-6),Vector3(0.25,4,10),materials.wall)
		box(world,Vector3(x,4.06,-6),Vector3(8,0.22,10.2),materials.roof)
		box(world,Vector3(x,3.65,-1),Vector3(8,0.7,0.38),materials.frame)
		for side in [-1,1]:
			box(world,Vector3(x+side*3.65,1.55,-0.94),Vector3(0.52,3.1,0.55),materials.frame)
			box(world,Vector3(x+side*3.3,0.47,-0.2),Vector3(0.25,0.94,0.25),materials.yellow)
		sign3d(world,"DEPO  %02d" % (n+1),Vector3(x,3.65,-0.77),0.42)
		var door = box(world,Vector3(x,1.57,-1),Vector3(6.6,3.12,0.16),materials.metal)
		door.set_meta("kind","door")
		door.set_meta("index",n)
		doors.append(door)
		for j in range(15):
			box(door,Vector3(0,-1.45+j*0.205,0.10),Vector3(6.55,0.032,0.05),materials.frame,false)
		box(door,Vector3(0,-1.19,0.18),Vector3(0.46,0.10,0.16),materials.yellow,false)
		lamp(Vector3(x,3.75,-6),3.7)
		lamp(Vector3(x,3.75,-9),2.0)
		# industrial shelving
		for shelf in range(2):
			var sx = x + (-2.8 if shelf == 0 else 2.8)
			for side in [-1,1]:
				for end in [-1,1]:
					box(world,Vector3(sx+side*0.48,1.10,-8+end*1.12),Vector3(0.075,2.2,0.075),materials.frame)
			for h in [0.28,1.04,1.85]:
				box(world,Vector3(sx,h,-8),Vector3(1.12,0.07,2.4),materials.metal)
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
		box(world,Vector3(x,1.1,45),Vector3(26,2.2,0.22),materials.frame)
	for z in [-32.0,25.0]:
		box(world,Vector3(-54,1.1,z),Vector3(0.22,2.2,26),materials.frame)
		box(world,Vector3(54,1.1,z),Vector3(0.22,2.2,26),materials.frame)
	box(world,Vector3(0,1.1,-45),Vector3(110,2.2,0.22),materials.frame)
	for side in [-1,1]:
		box(world,Vector3(side*180,1.1,0),Vector3(0.4,2.2,360),materials.frame)
		box(world,Vector3(0,1.1,side*180),Vector3(360,2.2,0.4),materials.frame)
	sign3d(world,"STORAGE EMPIRE",Vector3(0,5.0,-0.75),0.65)
	sign3d(world,"İHALE SAHASI  /  A BLOK",Vector3(0,4.5,-0.75),0.24)
	expand_world()
	detail_world()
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
	var x = unit_x(index)
	var pos = Vector3(x-1.8+(idx%4)*1.2,0.0,-3.8-float(idx/4)*1.6)
	var sz = Vector3(0.82,0.75,0.79)
	var root = StaticBody3D.new()
	world.add_child(root)
	root.position = pos
	root.set_meta("kind","crate")
	root.set_meta("index",index)
	root.set_meta("item",idx)
	var collider = CollisionShape3D.new()
	var bs = BoxShape3D.new()
	bs.size = sz
	collider.shape = bs
	collider.position.y = 0.37
	root.add_child(collider)
	var asset = "cardboard_box_01" if idx%3 != 1 else "wooden_crate_02"
	if not imported(root,asset,Vector3.ZERO,0.85):
		box(root,Vector3(0,0.37,0),sz,materials.box,false)
		box(root,Vector3(0,0.75,0),Vector3(0.13,0.012,0.78),materials.tape,false)
		box(root,Vector3(0,0.37,0.402),Vector3(0.13,0.75,0.013),materials.tape,false)
	sign3d(root,"#%02d" % (idx+1),Vector3(0,0.52,0.42),0.14)
	prop_nodes[str(index)+":"+str(idx)] = root

func refresh_props():
	for p in prop_nodes.values():
		if is_instance_valid(p):
			p.queue_free()
	prop_nodes.clear()
	for n in range(lots.size()):
		var open = lots[n].status == "owned" or lots[n].status == "cleared"
		if n < doors.size():
			doors[n].position.y = 4.8 if open else 1.57
		for idx in range(lots[n].items.size()):
			if not lots[n].items[idx].opened:
				make_crate(n,idx,lots[n].items[idx])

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

func _process(delta):
	update_cinematic(delta)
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

func find_target():
	target = null
	var from = camera.global_position
	var to = from - camera.global_transform.basis.z*4.6
	var query = PhysicsRayQueryParameters3D.create(from,to)
	query.exclude = [player.get_rid()]
	var result = get_world_3d().direct_space_state.intersect_ray(query)
	if not result.is_empty() and result.collider.has_meta("kind"):
		target = result.collider
		var k = target.get_meta("kind")
		if k == "door":
			prompt.text = "[E]   DEPO İHALESİ"
		elif k == "crate":
			prompt.text = "[E]   KUTUYU AÇ / EŞYAYI AL" if lots[target.get_meta("index")].status == "owned" else "Bu depo sana ait değil."
		else:
			prompt.text = "[E]   "+str(target.get_meta("label","İKİNCİ EL SATIŞ"))
	else:
		prompt.text = "[TAB] İhale   [G] Harita   [I] Envanter   [V] Araç   [L] Yük"
	if player.position.distance_to(pickup.position)<4.8:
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

func unit_x(n):
	return (float(n)-2.5)*8.0

func category(item):
	var t = str(item.get("type","crate"))
	if t in ["watch","art","collect","book"]:
		return "Antika"
	if t in ["radio","tv","tech","camera"]:
		return "Elektronik"
	if t == "tool":
		return "Alet"
	return "Ev eşyası"

func new_lot(n):
	var items = []
	var preferred = [["crate","chair","book"],["chair","crate","art"],["tech","radio","tv","camera"],["tool","crate"],["collect","book","art","watch"],["watch","art","camera","tech"]][n]
	var pool = []
	for c in CATALOG:
		if c[3] in preferred:
			pool.append(c)
	for i in range(rng.randi_range(5,8)+int(n/3)):
		var c = CATALOG[rng.randi_range(0,CATALOG.size()-1)]
		if rng.randf()<0.72 and not pool.is_empty():
			c = pool[rng.randi_range(0,pool.size()-1)]
		if c[1]>=3500 and rng.randf()>0.16+float(n)*0.08:
			c = CATALOG[rng.randi_range(0,4)]
		items.append({"name":c[0],"value":rng.randi_range(c[1],c[2]),"cond":rng.randi_range(30,100),"opened":false,"type":c[3],"appraised":false,"fake":c[1]>=3500 and rng.randf()<0.12})
	var total = 0
	for item in items:
		total += value_of(item)
	return {"status":"open","items":items,"start":700+n*380+250*rng.randi_range(0,3),"limit":max(1000,int(total*rng.randf_range(0.35,0.78)/250)*250),"paid":0,"bid":0,"leader":"","clue":category(items[0])}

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
		f.store_string(JSON.stringify({"cash":cash,"day":day,"rep":reputation,"sold":sold,"won":won,"inventory":inventory,"lots":lots,"market":market,"demand":demand,"day_time":day_time,"expenses":expenses,"revenue":revenue,"expert":expert,"repair_skill":repair_skill,"dealer":dealer,"cargo":cargo,"truck_pos":[pickup_saved.x,pickup_saved.y,pickup_saved.z],"truck_yaw":pickup_yaw,"fuel":fuel,"vehicle_condition":vehicle_condition,"odometer":odometer,"job_day":job_day,"held":carried_item,"shop_stock":shop_stock,"shop_level":shop_level,"sound":sound_enabled}))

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
		sound_enabled = bool(d.get("sound",true))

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
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_stylebox_override("normal",style(Color(0.20,0.24,0.25),Color(0.34,0.38,0.36),8))
	b.add_theme_stylebox_override("hover",style(Color(0.32,0.38,0.33),Color(0.78,0.65,0.43),8))
	b.add_theme_stylebox_override("pressed",style(Color(0.42,0.43,0.29),Color(0.78,0.65,0.43),8))
	b.disabled = disabled
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func build_ui():
	ui = CanvasLayer.new()
	add_child(ui)
	var root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	menu_backdrop = ColorRect.new()
	root.add_child(menu_backdrop)
	menu_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_backdrop.color = Color(0.015,0.02,0.025,0.36)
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
	label(content,subtitle,17,Color(0.67,0.71,0.70))
	refresh_hud()

func close_panel():
	if not started:
		return
	overlay = ""
	panel.hide()
	menu_backdrop.hide()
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
	panel_start("menu","STORAGE\nEMPIRE","DEPO AVCILIĞI  /  TİCARET SİMÜLASYONU")
	title_label.add_theme_font_size_override("font_size",82)
	label(content,"Her kapının ardında başka bir hikâye.",21,Color(0.90,0.78,0.56))
	label(content,"GÜN %d   •   %s   •   İTİBAR %d" % [day,cash_text(cash),reputation],16)
	button(content,"KARİYERE DEVAM ET" if day > 1 or won > 0 else "YENİ KARİYERE BAŞLA",func(): started=true; close_panel(); toast("TAB: ihaleler  /  G: harita"))
	button(content,"Grafik ve ses ayarları",show_settings)
	button(content,"Oynanış rehberi",show_help)
	button(content,"Oyundan çık",func(): get_tree().quit())
	label(content,"EARLY ACCESS  /  v0.4A  •  OPEN ROADS",12)

func show_help():
	panel_start("help","Saha rehberi","Depo satın al, kutuları aç, yükleme alanına teslim et ve değerinde sat.")
	label(content,"WASD • Yürü / Shift • Koş / Fare • Bak / E • Etkileşim\nTAB • İhaleler / I • Envanter / M • Pazar / J • İşletme\nG • Harita / N • Yeni gün / F • El feneri / F11 • Tam ekran\nV • Araca bin/in / C • Kamera / Space • Fren\nR • Yükle / L • Yük işlemleri / T • Çekici")
	button(content,"Ana menü",show_menu)

func show_pause():
	panel_start("pause","Mola","Kariyerin otomatik kaydediliyor.")
	button(content,"Devam et",close_panel)
	button(content,"Grafik ayarları",show_settings)
	button(content,"Kaydet ve ana menü",return_to_menu)
	button(content,"Kaydet ve çık",func(): save_game(); get_tree().quit())

func show_settings():
	panel_start("settings","Grafik ayarları","RTX 2050 için önce 1080p dengeli ayarı dene. F11 tam ekran.")
	for preset in [ ["Performans",0.65,false],["Dengeli",0.85,true],["Yüksek",1.0,true] ]:
		var p = preset
		button(content,p[0],func(): get_viewport().scaling_3d_scale=p[1]; environment.ssao_enabled=p[2]; environment.glow_enabled=p[2]; environment.ssil_enabled=p[2]; toast("Grafik ayarı: "+p[0]))
	button(content,"Tam ekran / pencere",func(): get_window().mode=Window.MODE_WINDOWED if get_window().mode!=Window.MODE_WINDOWED else Window.MODE_FULLSCREEN)
	for resolution in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]:
		var r = resolution
		button(content,"%d × %d" % [r.x,r.y],func(): get_window().mode=Window.MODE_WINDOWED; get_window().size=r; toast("Çözünürlük değiştirildi."))
	button(content,"Ses: "+("Açık" if sound_enabled else "Kapalı"),func(): sound_enabled=not sound_enabled; save_game(); show_settings())
	button(content,"Geri",func(): if_back_settings())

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
		button(content,"%02d  •  %s  •  %s  •  %s" % [idx+1,ZONES[idx],cash_text(max(lot.start,lot.get("bid",0))),status_text(lot.status)],func(): show_auction(idx))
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
	bid_log = ["İhale başladı. Üç rakip teklif bekliyor."]
	render_auction()

func render_auction():
	panel_start("auction","Depo %02d  /  %s" % [auction_index+1,ZONES[auction_index]],"Görünür ipucu: "+str(lots[auction_index].get("clue","Karışık eşya"))+". Teklifler gerçek değer garantisi değildir.")
	label(content,"MEVCUT TEKLİF   "+cash_text(bid_price),29,Color(0.96,0.77,0.44))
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
		bid_log.append(["Selim","Derya","Cem"][rng.randi_range(0,2)]+": "+cash_text(counter))
		bid_price = counter+250
		lots[auction_index].bid = bid_price
		save_game()
		play_chime(330.0)
		render_auction()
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
	play_chime(740.0)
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
	save_game()
	panel_start("reveal","Eşya bulundu!", "Depo %02d  /  %d kutu kaldı" % [n+1,remaining])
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
	panel.offset_left = -740 if is_menu else -400
	panel.offset_right = -130 if is_menu else 400
	panel.offset_top = -335 if is_menu else -350
	panel.offset_bottom = 335 if is_menu else 350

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
	intro_label.text = "E M P I R E   S T U D I O\n\n[ Bir tuşa basarak geç ]"
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)

func start_intro():
	overlay = "intro"
	intro_time = 0
	panel.hide()
	hud.hide()
	crosshair.hide()
	intro_cover.show()

func finish_intro():
	intro_cover.hide()
	show_menu()
	play_chime(220.0)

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
		cinematic.position = Vector3(24.0+sin(menu_clock*0.12)*8.0,7.2+sin(menu_clock*0.08)*1.5,19.0+cos(menu_clock*0.12)*5.0)
		cinematic.look_at(Vector3(2.0,1.8,-3.0))
	if overlay == "intro":
		intro_time += delta
		if intro_time < 1.8:
			intro_cover.color.a = 1.0
		elif intro_time < 4.7:
			intro_label.text = "STORAGE EMPIRE\n\nHer kapının ardında bir fırsat."
			intro_cover.color.a = clamp(1.0-(intro_time-1.8)*0.34,0.12,1.0)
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
	var n = Node3D.new()
	world.add_child(n)
	n.position = pos
	var body = mat(shirt,0.93)
	var skin = mat(Color(0.65,0.46,0.35),0.9)
	box(n,Vector3(0,1.13,0),Vector3(0.42,0.55,0.25),body,false)
	var head = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radius = 0.145
	sphere.height = 0.31
	head.mesh = sphere
	head.material_override = skin
	n.add_child(head)
	head.position.y = 1.62
	var limbs = []
	for side in [-1,1]:
		limbs.append(box(n,Vector3(side*0.115,0.70,0),Vector3(0.16,0.62,0.18),materials.blue,false))
		limbs.append(box(n,Vector3(side*0.29,1.12,0),Vector3(0.13,0.5,0.15),body,false))
	visitors.append({"node":n,"base":pos,"offset":offset,"limbs":limbs})

func animate_visitors(_delta):
	var t = Time.get_ticks_msec()*0.001
	for visitor in visitors:
		var phase = t*0.33+visitor.offset
		var n = visitor.node
		n.position = visitor.base+Vector3(sin(phase)*2.4,0,cos(phase)*1.1)
		n.rotation.y = atan2(cos(phase)*2.4,-sin(phase)*1.1)
		for j in range(visitor.limbs.size()):
			visitor.limbs[j].rotation.x = sin(t*5.0+float(j%2)*PI+float(j/2)*PI)*0.19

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
	generate_lots()
	player.position = Vector3(0,0.05,7.5)
	player.velocity = Vector3.ZERO
	refresh_props()
	save_game()
	close_panel()
	refresh_hud()
	toast("Yeni ihaleler hazır.")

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
	var alias = prop_alias.get(str(carried_item.get("type","crate")),"crate")
	if not imported(held_node,alias,Vector3.ZERO,0.48):
		if not imported(held_node,"cardboard_box_01",Vector3.ZERO,0.48):
			box(held_node,Vector3(0,0.19,0),Vector3(0.48,0.38,0.45),materials.box,false)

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
		sign3d(world,ZONES[n].to_upper(),Vector3(x,3.15,-0.71),0.21)
		box(world,Vector3(x,0.04,0.5),Vector3(6.6,0.06,0.22),materials.yellow,false)
		imported(world,"pallet",Vector3(x+2.0,0.04,-9.7),1.2)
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
	panel_start("shop","EMPIRE MAĞAZA","Ürünlerini raflara yerleştir. Yeni gün başladığında müşteriler talebe göre alışveriş yapar.")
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
			button(row,"Geri al",func(): unstock(idx))
		if shop_level<3:
			var cost = shop_level*6500
			button(content,"Mağazayı genişlet  •  "+cash_text(cost),func(): buy_shop(cost),cash<cost)
		button(content,"Envanterden raflara ekle",show_inventory)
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
		var alias = prop_alias.get(str(item.get("type","crate")),"crate")
		if not imported(n,alias,Vector3.ZERO,0.53):
			if not imported(n,"cardboard_box_01",Vector3.ZERO,0.45):
				box(n,Vector3(0,0.18,0),Vector3(0.45,0.36,0.42),materials.box,false)
		shop_visuals.append(n)

func settle_shop_day():
	var kept = []
	var earned = 0
	for item in shop_stock:
		var chance = clamp(0.38*float(demand.get(category(item),1.0))+shop_level*0.08,0.1,0.85)
		if rng.randf()<chance:
			var amount = int(item.get("ask",sale_value(item)))
			cash += amount
			revenue += amount
			earned += amount
			sold += 1
			reputation += 1
		else:
			kept.append(item)
	shop_stock = kept
	refresh_shop()
	if earned>0:
		toast("Mağaza satışları: "+cash_text(earned))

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
	var alias = prop_alias.get(str(item.get("type","crate")),"crate")
	if not imported(turn,alias,Vector3.ZERO,0.8):
		if not imported(turn,"wooden_crate_02",Vector3.ZERO,0.8):
			box(turn,Vector3(0,0.32,0),Vector3(0.8,0.64,0.7),materials.box,false)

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

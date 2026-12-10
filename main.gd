extends Node3D

const SAVE = "user://career.json"
const CATALOG = [
	["El aletleri", 450, 1000, "tool"], ["Eski radyo", 250, 900, "radio"],
	["Deri koltuk", 900, 2200, "chair"], ["Ahşap sandık", 300, 1300, "crate"],
	["Retro televizyon", 1500, 4500, "tv"], ["Koleksiyon saati", 4000, 14000, "watch"],
	["Eski fotoğraf makinesi", 1800, 6500, "camera"], ["Antika tablo", 5000, 20000, "art"],
	["Nadir koleksiyon", 13000, 35000, "crate"], ["Kitap koleksiyonu", 300, 1800, "book"]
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

func _ready():
	rng.randomize()
	load_game()
	if lots.is_empty():
		generate_lots()
	make_materials()
	build_world()
	build_player()
	build_ui()
	show_menu()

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
		"white": mat(Color(0.9,0.89,0.81),0.7)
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
	box(world,Vector3(0,-0.25,0),Vector3(62,0.5,48),materials.ground)
	box(world,Vector3(0,0.005,10),Vector3(54,0.03,8),materials.asphalt,false)
	for n in range(-5,6):
		box(world,Vector3(n*4.4,0.03,10),Vector3(2.4,0.03,0.11),materials.white,false)
	for n in range(3):
		var x = (n-1)*8.0
		box(world,Vector3(x,0.02,-6),Vector3(7.8,0.04,10),materials.ground,false)
		box(world,Vector3(x,2.0,-11),Vector3(8,4,0.32),materials.wall)
		box(world,Vector3(x-3.95,2,-6),Vector3(0.25,4,10),materials.wall)
		box(world,Vector3(x+3.95,2,-6),Vector3(0.25,4,10),materials.wall)
		box(world,Vector3(x,4.06,-6),Vector3(8,0.22,10.2),materials.roof)
		box(world,Vector3(x,3.65,-1),Vector3(8,0.7,0.38),materials.frame)
		for side in [-1,1]:
			box(world,Vector3(x+side*3.65,1.55,-0.94),Vector3(0.52,3.1,0.55),materials.frame)
			box(world,Vector3(x+side*3.3,0.47,-0.2),Vector3(0.25,0.94,0.25),materials.yellow)
		sign3d(world,"UNIT  %02d" % (n+1),Vector3(x,3.65,-0.77),0.42)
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
	box(world,Vector3(16,1.7,-6),Vector3(6,3.4,0.35),materials.wall)
	box(world,Vector3(16,3.15,-2.8),Vector3(6.5,0.2,6.5),materials.roof)
	for sx in [13.0,19.0]:
		box(world,Vector3(sx,1.5,-3),Vector3(0.25,3,6),materials.wall)
	var counter = box(world,Vector3(16,0.62,-3.7),Vector3(3.9,1.24,0.85),materials.wood)
	counter.set_meta("kind","market")
	sign3d(world,"EMPIRE  /  SECOND HAND",Vector3(16,2.65,-0.5),0.31)
	sign3d(world,"E  •  SATIŞ NOKTASI",Vector3(16,1.75,-3.2),0.22)
	lamp(Vector3(16,2.95,-3.4),4.0)
	for n in range(12):
		box(world,Vector3(-26+n*4.6,1.2,19),Vector3(0.15,2.4,0.15),materials.frame)
		if n < 11:
			box(world,Vector3(-23.7+n*4.6,1.0,19),Vector3(4.6,0.12,0.12),materials.frame)
			box(world,Vector3(-23.7+n*4.6,2.05,19),Vector3(4.6,0.12,0.12),materials.frame)
	for n in range(8):
		box(world,Vector3(-26,1.2,-13+n*4.6),Vector3(0.16,2.4,0.16),materials.frame)
	box(world,Vector3(0,1.2,23),Vector3(60,2.4,0.2),materials.frame)
	box(world,Vector3(29,1.2,0),Vector3(0.2,2.4,46),materials.frame)
	box(world,Vector3(-29,1.2,0),Vector3(0.2,2.4,46),materials.frame)
	box(world,Vector3(0,1.2,-22),Vector3(60,2.4,0.2),materials.frame)
	sign3d(world,"STORAGE EMPIRE",Vector3(0,5.0,-0.75),0.65)
	sign3d(world,"İHALE SAHASI  /  A BLOK",Vector3(0,4.5,-0.75),0.24)
	refresh_props()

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
	var x = (index-1)*8.0
	var pos = Vector3(x-1.35+(idx%3)*1.35,0.0,-4.15-float(idx/3)*1.35)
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
	var moving = overlay == ""
	var v = input_vector() if moving else Vector2.ZERO
	if v.length() > 1:
		v = v.normalized()
	var direction = player.transform.basis * Vector3(v.x,0,v.y)
	var speed = 6.7 if Input.is_physical_key_pressed(KEY_SHIFT) else 3.7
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
	if toast_time > 0:
		toast_time -= delta
		if toast_time <= 0:
			notice.text = ""

func _unhandled_input(event):
	if event is InputEventMouseMotion and started and overlay == "":
		player.rotate_y(-event.relative.x*mouse_speed)
		pitch = clamp(pitch-event.relative.y*mouse_speed,-1.35,1.35)
		camera.rotation.x = pitch
	if event is InputEventKey and event.pressed and not event.echo:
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
			prompt.text = "[E]   KUTUYU AÇ" if lots[target.get_meta("index")].status == "owned" else "Bu depo sana ait değil."
		else:
			prompt.text = "[E]   İKİNCİ EL SATIŞ"
	else:
		prompt.text = "[TAB] İhaleler    [I] Envanter    [M] Pazar    [N] Yeni gün    [F] Fener"

func interact():
	if not is_instance_valid(target):
		return
	match target.get_meta("kind"):
		"door": show_auction(target.get_meta("index"))
		"crate": open_crate(target.get_meta("index"),target.get_meta("item"))
		"market": show_market()

func generate_lots():
	lots = []
	market = rng.randf_range(0.84,1.19)
	for n in range(3):
		var items = []
		for i in range(rng.randi_range(5,8)):
			var roll = rng.randf()
			var index = rng.randi_range(0,3) if roll < 0.54 else rng.randi_range(4,6)
			if roll > 0.91:
				index = rng.randi_range(7,9)
			var c = CATALOG[index]
			items.append({"name":c[0],"value":rng.randi_range(c[1],c[2]),"cond":rng.randi_range(40,100),"opened":false,"type":c[3]})
		var total = 0
		for item in items:
			total += value_of(item)
		lots.append({"status":"open","items":items,"start":rng.randi_range(8,18)*100,"limit":max(1000,int(total*rng.randf_range(0.35,0.82)/250)*250),"paid":0})

func value_of(item):
	return int(item.value*(0.4+0.6*float(item.cond)/100.0))

func sale_value(item):
	return int(value_of(item)*market)

func save_game():
	var f = FileAccess.open(SAVE,FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"cash":cash,"day":day,"rep":reputation,"sold":sold,"won":won,"inventory":inventory,"lots":lots,"market":market}))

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
	hud = Label.new()
	root.add_child(hud)
	hud.position = Vector2(34,24)
	hud.add_theme_font_size_override("font_size",23)
	hud.add_theme_color_override("font_color",Color(1,0.9,0.68))
	hud.add_theme_constant_override("outline_size",7)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cross = Label.new()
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
	var scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",10)
	scroll.add_child(content)
	refresh_hud()

func refresh_hud():
	if hud:
		hud.text = "STORAGE EMPIRE     |     GÜN %d\n%s   •   İtibar %d   •   %d eşya" % [day,cash_text(cash),reputation,inventory.size()]

func panel_start(id, title, subtitle):
	overlay = id
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	panel.visible = true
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
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func show_menu():
	panel_start("menu","STORAGE EMPIRE","Bir depo. Bilinmeyen bir servet. Kendi ticaret hikâyeni yaz.")
	label(content,"İHALE  /  KEŞİF  /  TİCARET",22,Color(0.9,0.77,0.52))
	label(content,"WASD yürü · Fare bak · E etkileşim · TAB ihaleler · I envanter · M pazar · N yeni gün · F fener")
	button(content,"Kariyere devam et" if day > 1 or won > 0 else "Kariyere başla",func(): started=true; close_panel())
	button(content,"Grafik ayarları",show_settings)
	button(content,"Oyundan çık",func(): get_tree().quit())
	label(content,"Erken geliştirme sürümü • Godot 4 • Powered by Poly Haven",13)

func show_pause():
	panel_start("pause","Mola","Kariyerin otomatik kaydediliyor.")
	button(content,"Devam et",close_panel)
	button(content,"Grafik ayarları",show_settings)
	button(content,"Kaydet ve ana menü",func(): save_game(); started=false; show_menu())
	button(content,"Kaydet ve çık",func(): save_game(); get_tree().quit())

func show_settings():
	panel_start("settings","Grafik ayarları","RTX 2050 için önce 1080p dengeli ayarı dene. F11 tam ekran.")
	for preset in [ ["Performans",0.65,false],["Dengeli",0.85,true],["Yüksek",1.0,true] ]:
		var p = preset
		button(content,p[0],func(): get_viewport().scaling_3d_scale=p[1]; environment.ssao_enabled=p[2]; environment.glow_enabled=p[2]; toast("Grafik ayarı: "+p[0]))
	button(content,"Tam ekran / pencere",func(): get_window().mode=Window.MODE_WINDOWED if get_window().mode!=Window.MODE_WINDOWED else Window.MODE_FULLSCREEN)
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
		button(content,"DEPO %02d  •  %s  •  %s" % [idx+1,cash_text(lot.start),lot.status],func(): show_auction(idx))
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
	bid_price = int(lot.start)
	bidder_limit = int(lot.limit)
	bid_log = ["İhale başladı. Üç rakip teklif bekliyor."]
	render_auction()

func render_auction():
	panel_start("auction","Depo %02d" % (auction_index+1),"Teklifini artır veya risk alma, ihaleden çekil.")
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
		render_auction()
		return
	var lot = lots[auction_index]
	lot.status = "owned"
	lot.paid = bid_price
	cash -= bid_price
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
	var item = lot.items[idx]
	item.opened = true
	inventory.append(item.duplicate(true))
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
	label(content,"Kondisyon: %d%%   •   Tahmini satış: %s" % [int(item.cond),cash_text(sale_value(item))],23)
	button(content,"Envantere al ve devam et",close_panel)

func show_inventory():
	panel_start("inventory","Envanter","Eşyalarını yenile veya pazarda sat. Her işlem otomatik kaydedilir.")
	if inventory.is_empty():
		label(content,"Henüz eşyan yok. Bir depoyu kazan ve kutularını aç.")
	for i in range(inventory.size()):
		var idx = i
		var item = inventory[idx]
		label(content,item.name+"  /  %d%%  /  " % int(item.cond)+cash_text(sale_value(item)),17)
		var cost = int(item.value*(100-item.cond)/100.0*0.24)+50
		var row = HBoxContainer.new()
		content.add_child(row)
		button(row,"Tamir: "+cash_text(cost),func(): repair_item(idx),cash<cost or item.cond>=100)
		button(row,"Sat: "+cash_text(sale_value(item)),func(): sell_item(idx))
	button(content,"Geri dön",close_panel)

func repair_item(idx):
	if idx >= inventory.size():
		return
	var item = inventory[idx]
	var cost = int(item.value*(100-item.cond)/100.0*0.24)+50
	if cash >= cost and item.cond < 100:
		cash -= cost
		item.cond = 100
		save_game()
	show_inventory()

func sell_item(idx):
	if idx >= inventory.size():
		return
	cash += sale_value(inventory[idx])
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
	button(content,"Tümünü sat  •  "+cash_text(value),func(): cash+=value; sold+=inventory.size(); reputation+=inventory.size(); inventory.clear(); save_game(); show_market(),inventory.is_empty())
	button(content,"Geri dön",close_panel)

func show_day():
	panel_start("day","Yeni gün","Açılmamış kutular ve bugünün ihaleleri kapanacak. Envanterin ve paran korunur.")
	button(content,"Yeni güne geç",func(): day+=1; generate_lots(); refresh_props(); save_game(); close_panel(); refresh_hud(); toast("Yeni ihaleler hazır."))
	if cash < 1000 and inventory.is_empty():
		button(content,"Nakliye işi +2000 TL",func(): cash+=2000; save_game(); show_day())
	button(content,"Vazgeç",close_panel)

func toast(text):
	notice.text = text
	toast_time = 3.5

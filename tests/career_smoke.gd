extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.finish_intro()
	assert(g.stream_for("menu_theme",true)!=null)
	assert(g.stream_for("town_ambient",true)!=null)
	assert(g.stream_for("voice_auction_start")!=null)
	assert(g.stream_for("step_0")!=null)
	g.show_settings()
	assert(g.overlay=="settings")
	g.show_menu()
	g.started = true
	g.close_panel()
	g.cash = 100000
	assert(g.visitors.size()>=15)
	assert(g.npc_model_count>=15 and g.npc_animation_count>=15)
	g.animate_visitors(0.1,false)
	g.talk_to_person(0)
	assert(g.overlay=="talk")
	g.close_panel()
	g.sound_enabled = false
	g.pickup.position = Vector3(-19,0.05,22)
	g.pickup.rotation.y = 0
	g.generate_lots()
	g.refresh_props()
	assert(g.lots.size()==6)
	assert(g.interior_nodes.size()>30)
	assert(g.prop_nodes.size()>=42)
	var positions = g.layout_positions.duplicate(true)
	g.refresh_props()
	assert(positions==g.layout_positions)
	for n in range(6):
		assert(g.lots[n].has("layout_seed") and g.lots[n].has("theme"))
		for k in range(g.lots[n].items.size()):
			var placement = g.storage_layout(n,k)
			assert(abs(placement.x)>1.35 and placement.z>-10.2)
	assert(ResourceLoader.exists("res://assets/asphalt_real_diff.png"))
	print("REALISM_SMOKE_PASS items=",g.prop_nodes.size()," decor=",g.interior_nodes.size()," imported=",g.realism_imports)
	g.show_auction(0)
	g.bidder_limit = 0
	g.place_bid()
	assert(g.lots[0].status=="owned")
	g.open_crate(0,0)
	assert(not g.carried_item.is_empty())
	g.player.position = Vector3(-17,0.4,22)
	g.drop_to_load()
	assert(g.carried_item.is_empty() and g.cargo.size()==1)
	g.enter_pickup()
	assert(g.drive_mode)
	g.switch_drive_camera()
	assert(g.cockpit)
	g.switch_drive_camera()
	g.pickup.position = Vector3(0,0.05,70)
	g.pickup.rotation.y = -PI/2
	g.started = false
	var initial = g.pickup.position
	for step in range(90):
		await physics_frame
		g.drive_tick(1.0/60.0,Vector2(0,-1),false)
	assert(g.pickup.position.distance_to(initial)>2.0)
	assert(g.fuel<60.0 and g.odometer>0.0)
	for step in range(60):
		await physics_frame
		g.drive_tick(1.0/60.0,Vector2.ZERO,true)
	assert(abs(g.drive_speed)<1.3)
	g.started = true
	g.pickup.position = Vector3(98,0.05,-64)
	g.exit_pickup()
	assert(not g.drive_mode and g.player.collision_layer==1)
	g.deliver_cargo()
	assert(g.cargo.is_empty() and g.inventory.size()==1)
	g.buy_shop(7500)
	g.stock_item(0)
	assert(g.shop_stock.size()==1 and g.inventory.is_empty())
	g.hire_staff()
	assert(g.shop_staff)
	g.change_ask(0,0.9)
	g.show_people()
	assert(g.overlay=="people")
	g.show_map()
	await process_frame
	g.unstock(0)
	g.appraise_item(0)
	assert(g.inventory[0].appraised)
	var before = g.cash
	g.sell_item(0)
	assert(g.cash>before and g.inventory.is_empty())
	g.shop_stock.append({"name":"Test ürün","value":1000,"cond":100,"type":"tool","ask":1,"appraised":true})
	var cash_before_customer = g.cash
	var bought = false
	for i in range(20):
		if g.customer_purchase("Test müşteri","Alet",3.0):
			bought = true
			break
	assert(bought and g.cash>cash_before_customer and g.shop_stock.is_empty())
	assert(g.buyer_history.size()>0)
	g.advance_day()
	assert(g.day>=2 and g.lots.size()==6)
	print("PRESENTATION_SMOKE_PASS")
	print("NPC_SMOKE_PASS imported=",g.npc_model_count," animated=",g.npc_animation_count)
	print("DRIVE_SMOKE_PASS")
	print("CAREER_SMOKE_PASS")
	quit(0)

extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.finish_intro()
	g.started = true
	g.close_panel()
	g.cash = 100000
	g.generate_lots()
	g.refresh_props()
	assert(g.lots.size()==6)
	g.show_auction(0)
	g.bidder_limit = 0
	g.place_bid()
	assert(g.lots[0].status=="owned")
	g.open_crate(0,0)
	assert(not g.carried_item.is_empty())
	g.player.position = Vector3(-19,0.4,22)
	g.drop_to_load()
	assert(g.carried_item.is_empty() and g.cargo.size()==1)
	g.deliver_cargo()
	assert(g.cargo.is_empty() and g.inventory.size()==1)
	g.buy_shop(7500)
	g.stock_item(0)
	assert(g.shop_stock.size()==1 and g.inventory.is_empty())
	g.show_map()
	await process_frame
	g.unstock(0)
	g.appraise_item(0)
	assert(g.inventory[0].appraised)
	var before = g.cash
	g.sell_item(0)
	assert(g.cash>before and g.inventory.is_empty())
	g.advance_day()
	assert(g.day>=2 and g.lots.size()==6)
	print("CAREER_SMOKE_PASS")
	quit(0)

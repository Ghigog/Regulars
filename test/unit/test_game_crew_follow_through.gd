extends "res://test/helpers/game_case.gd"
## A hired cook serves a burger + soda order: every task they begin for it comes before any
## task for another order, and the chef touches none of it.

const PERSON := 5
const DUTIES := ["stove", "assemble", "serve_tables", "dispenser"]


func test_a_cook_finishes_one_order_before_another():
	_to_build()
	game.day.start_day()
	game.menu.items.clear()
	game.menu.add("main", ["bun", "patty"], "Burger")
	game.menu.add("drink", ["soda"], "Soda")
	game.menu_board.refresh(game.menu_stock.tonight_menu())
	game.menu_stock.stock_box("bun", Vector2i(1, 6))
	game.menu_stock.stock_box("patty", Vector2i(2, 6))
	game.world.add_station("stove", Vector2i(5, 5))
	game.world.add_station("dispenser", Vector2i(6, 5))
	game.arrivals.assign([{"time": 99999.0, "idx": 13}])
	game.crew.ahead.enabled = false   # this is about two real orders
	game.crew.crew_demos.demo_hire(PERSON, "Cook", DUTIES, Vector2i(3, 3))
	var g := _ordered_guest()
	var began: Array = []   # tickets of the tasks begun, in order
	for i in 3000:
		game.step(0.1)
		var t: Dictionary = game.crew.board.task_of(PERSON)
		if t.has("ticket") and (began.is_empty() or began.back() != t.ticket):
			began.append(t.ticket)
		if g.state in ["eating", "paying"]:
			break
	assert_true(g.state in ["eating", "paying"], "the guest is served")
	assert_eq(began.size(), 1, "one order, never left for another: %s" % [began])
	assert_eq(game.player.held, "", "the chef touched none of it")

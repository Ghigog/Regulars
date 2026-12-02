extends "res://test/helpers/game_case.gd"
## A hire whose only cooking duty is the Chopping board (and who plates up and carries plates out) works out the rest of an order for sliced
## cheese: fetches the cheese from storage, slices it, leaves it loose, then plates it up on
## a plate from the rack at the end. The chef touches none of it.

const PERSON := 5


func test_a_board_hire_slices_cheese_onto_the_orders_plate():
	_to_build()
	game.day.start_day()
	game.menu.items.clear()
	game.menu.add("main", ["cheese"], "Cheese plate")
	game.menu_board.refresh(game.menu_stock.tonight_menu())
	game.menu_stock.stock_box("cheese", Vector2i(1, 6))
	game.world.add_station("board", Vector2i(5, 5))
	game.arrivals.assign([{"time": 99999.0, "idx": 13}])
	game.crew.ahead.enabled = false   # the order is made to order here, not ahead
	game.crew.crew_demos.demo_hire(PERSON, "Prep", ["board", "assemble", "serve_tables"], Vector2i(3, 3))
	var g := _ordered_guest()
	var sliced := false
	for i in 2400:
		game.step(0.1)
		if game.crew.helpers[0].held == "prep:cheese":
			sliced = true
		if g.state in ["eating", "paying"]:
			break
	assert_eq(game.player.held, "", "the chef never touched it")
	assert_true(sliced, "the hire sliced the cheese")
	assert_true(g.state in ["eating", "paying"], "and the plate went out finished")

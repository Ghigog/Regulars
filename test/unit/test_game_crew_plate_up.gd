extends "res://test/helpers/game_case.gd"
## Plate up is its own job, done at the end (PRD 10.7): a cook cooks a burger loose, and the
## hire with Plate up ticked plates it. With nobody ticked, the burger waits for the player.

const COOK := 5
const SERVER := 9


func _burger_room() -> void:
	_to_build()
	game.day.start_day()
	game.menu.items.clear()
	game.menu.add("main", ["bun", "patty"], "Burger")
	game.menu_board.refresh(game.menu_stock.tonight_menu())
	game.menu_stock.stock_box("bun", Vector2i(1, 6))
	game.menu_stock.stock_box("patty", Vector2i(2, 6))
	game.world.add_station("stove", Vector2i(5, 5))
	game.arrivals.assign([{"time": 99999.0, "idx": 13}])
	game.crew.crew_demos.demo_hire(COOK, "Grill", ["stove"], Vector2i(3, 3))


## Runs service; returns {"empty_plate": a plate was ever out with nothing on it for the
## ticket, "loose": a loose burger stood on a worktop, "plated": a plated burger was seen}.
func _watch(g: Guest, seconds: int) -> Dictionary:
	var seen := {"empty_plate": false, "loose": false, "plated": false}
	for i in seconds * 10:
		game.step(0.1)
		for st: Station in game.stations.values():
			if st.item == "dish" and st.dish != null:
				if st.dish.vessel == "" and st.dish.ings.size() >= 2:
					seen.loose = true
				elif st.dish.vessel != "" and st.dish.ings.is_empty():
					seen.empty_plate = true
				elif st.dish.vessel != "" and st.dish.ings.size() >= 2:
					seen.plated = true
		if g.state in ["eating", "paying"]:
			break
	return seen


func test_a_server_with_plate_up_plates_the_loose_burger_at_the_end():
	_burger_room()
	game.crew.crew_demos.demo_hire(SERVER, "Server", ["assemble", "serve_tables"], Vector2i(4, 3))
	var g := _ordered_guest()
	var seen := _watch(g, 240)
	assert_false(seen.empty_plate, "no empty plate was ever set out first")
	assert_true(seen.loose, "the burger was combined loose on a worktop")
	assert_true(seen.plated, "and plated at the end")
	assert_eq(game.player.held, "", "the chef never touched it")
	assert_true(g.state in ["eating", "paying"], "the plate went out finished")


func test_with_nobody_on_plate_up_the_loose_burger_waits_for_the_player():
	_burger_room()
	game.crew.crew_demos.demo_hire(SERVER, "Server", ["serve_tables"], Vector2i(4, 3))
	var g := _ordered_guest()
	var seen := _watch(g, 120)
	assert_true(seen.loose, "the burger is made loose")
	assert_false(seen.plated, "and nobody plates it")
	assert_false(seen.empty_plate)
	assert_false(g.state in ["eating", "paying"], "it waits on the worktop")

extends "res://test/helpers/game_case.gd"
## A dish rack or cup stack goes in a storage slot like an ingredient box, or stands on its
## own cell as before (T-142).

const A := Vector2i(2, 5)   # a counter
const B := Vector2i(3, 5)   # a counter with a wall cabinet over it


## No standing rack or cup stack: only what the test stores.
func _bare_kitchen() -> void:
	for type in ["dish_rack", "cups"]:
		var st: Station = game.world.find_station(type)
		while st != null:
			game.world._unregister(st)
			st.queue_free()
			st = game.world.find_station(type)
	game.world.add_station("counter", A, 1, 0, "double_counter")
	game.world.add_station("counter", B)
	game.world.add_high("cabinet", B)


func _spot() -> Vector3i:
	return Vector3i(A.x, A.y, 0)


func test_bought_rack_goes_beside_the_ingredient_and_stands_on_the_worktop() -> void:
	_to_build()
	_bare_kitchen()
	game.ledger.money = 500
	game.kitchen.store(A, "box_bun")
	assert_true(game.placing.pick_catalog("dish_rack"))
	assert_eq(game.placing.place_refusal(_spot()), "")
	assert_true(game.placing.place(_spot()))
	assert_eq(game.kitchen.dishes_at(A, "dish_rack"), Station.PLATES)
	assert_eq(game.stations[A].type, "counter", "the cell stays a counter")
	assert_eq(game.stations[A].boxes, ["box_bun", "dish_rack"])
	assert_not_null(game.stations[A].get_node_or_null("crates"), "it stands inside the counter")
	assert_eq(game.world.dish_home("dish_rack").cell, A)


func test_a_rack_on_an_empty_floor_cell_still_stands_alone() -> void:
	_to_build()
	_bare_kitchen()
	game.ledger.money = 500
	var free := Vector3i(-1, -1, 0)
	for x in range(game.lot.bounds().position.x, game.lot.bounds().end.x):
		for y in range(game.lot.bounds().position.y, game.lot.bounds().end.y):
			game.placing.pick_catalog("dish_rack")
			if free.x < 0 and not game.stations.has(Vector2i(x, y)) and game.placing.place_refusal(Vector3i(x, y, 0)) == "":
				free = Vector3i(x, y, 0)
	game.placing.pick_catalog("dish_rack")
	assert_true(game.placing.place(free))
	assert_eq(game.stations[Vector2i(free.x, free.y)].type, "dish_rack")
	assert_eq(game.kitchen.stock(Vector2i(free.x, free.y)), [])


func test_stored_pieces_are_used_like_standing_ones() -> void:
	_bare_kitchen()
	game.kitchen.store_dish(A, "dish_rack", 3)
	game.kitchen.store_dish(B, "cups", 2)
	assert_false(game.placing.missing("dish_rack"), "a stored rack counts")
	assert_not_null(game.world.dish_home("cups"))
	assert_eq(game.cooking.use_station(game.stations[B], true), "Take cup")
	game.cooking.use_station(game.stations[B])
	assert_eq(game.kitchen.dishes_at(B, "cups"), 1)
	assert_eq(game.player.dishes.size(), 1)
	game.player.set_held("")
	assert_eq(game.cooking.use_station(game.stations[A], true), "Take plate")
	game.cooking.use_station(game.stations[A])
	assert_eq(game.kitchen.dishes_at(A, "dish_rack"), 2)
	game.cooking.use_station(game.stations[A])   # a second plate
	game.cooking.use_station(game.stations[A], false)
	assert_eq(game.cooking.use_station(game.stations[A], true), "Put back", "an empty plate in hand goes back")


func test_refusals_read_as_for_a_box() -> void:
	_to_build()
	_bare_kitchen()
	game.kitchen.store_dish(A, "dish_rack", 8)
	game.player.hand = {"id": "dish_rack", "tier": 1, "price": 0, "facing": 0}
	assert_eq(game.placing.place_refusal(_spot()), "One of each a cell")
	game.player.hand = {"id": Treatments.box_id("cleaner"), "tier": 1, "price": 0, "facing": 0}
	assert_eq(game.placing.place_refusal(_spot()), "No chemicals with food")
	game.kitchen.store(B, Treatments.box_id("cleaner"))
	game.player.hand = {"id": "cups", "tier": 1, "price": 0, "facing": 0}
	assert_eq(game.placing.place_refusal(Vector3i(B.x, B.y, 0)), "No food with chemicals")


func test_lifting_a_stored_rack_takes_it_with_its_count_and_name() -> void:
	_to_build()
	_bare_kitchen()
	game.kitchen.store_dish(A, "dish_rack", 5)
	assert_true(game.placing.pick_up(Grid.center(A), game.player))
	assert_eq(game.player.hand.id, "dish_rack")
	assert_eq(game.player.hand.node.count, 5)
	assert_eq(GamePlacing.piece_name(game.player.hand), "Dish rack")
	assert_eq(game.kitchen.stock(A), [])
	assert_true(game.placing.place(_spot()), "back in the same slot")
	assert_eq(game.kitchen.dishes_at(A, "dish_rack"), 5)


func test_the_night_tidy_puts_dishes_back_in_the_stored_stacks() -> void:
	_bare_kitchen()
	game.kitchen.store_dish(A, "dish_rack", 1)
	game.kitchen.store_dish(B, "cups", 1)
	game.tidy._tidy_dish(Dish.make(Dish.PLATE, true), Grid.center(A))
	game.tidy._tidy_dish(Dish.make(Dish.CUP, true), Grid.center(A))
	assert_eq(game.kitchen.dishes_at(A, "dish_rack"), 2)
	assert_eq(game.kitchen.dishes_at(B, "cups"), 2)
	game.tidy._moves.clear()


func test_counts_survive_a_save() -> void:
	_bare_kitchen()
	game.kitchen.store_dish(A, "dish_rack", 4)
	var held: Dictionary = str_to_var(var_to_str(game.kitchen.take_stock(A)))
	game.kitchen.give_stock(A, {"base": [], "high": []})
	game.kitchen.give_stock(A, held)
	assert_eq(game.kitchen.dishes_at(A, "dish_rack"), 4)

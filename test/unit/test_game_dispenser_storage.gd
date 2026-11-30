extends "res://test/helpers/kitchen_case.gd"
## A drink machine stacked on a fridge: empty hands take from the fridge, a cup pours.

const CELL := Vector2i(2, 5)


func _stack(with_fridge := true) -> Station:
	_game(false)
	game.menu.add("drink", ["soda"], "Soda")
	game.phase = Game.Phase.SERVICE
	if with_fridge:
		var fr: Station = game.world.add_station("counter", CELL)
		fr.set_base("fridge")
		game.kitchen.set_cell(CELL, "fridge")
		game.kitchen.store(CELL, "box_patty")
	game.world._show_boxes(CELL)
	return _top()


func _top() -> Station:
	game.world.add_station("fountain", CELL)
	return game.stations[CELL]


func test_empty_hands_take_the_patty_not_a_cup_refusal():
	var st := _stack()
	var act: String = game.cooking.use_station(st)
	assert_true(act.begins_with("Take"), act)
	assert_ne(game.player.held, "")


func test_a_cup_pours_and_leaves_the_box():
	var st := _stack()
	game.player.set_held("dishes", 1.0, [Dish.make(Dish.CUP)])
	var act: String = game.cooking.use_station(st)
	assert_true(act.begins_with("Fill") or act.begins_with("Pour"), act)
	assert_eq((game.kitchen.take_stock(CELL).get("base", []) as Array).size(), 1)


func test_the_patty_goes_back():
	var st := _stack()
	game.cooking.use_station(st)
	assert_eq(game.cooking.use_station(st), "Put back")
	assert_eq(game.player.held, "")


func test_a_plain_fountain_still_asks_for_a_cup():
	var st := _stack(false)
	assert_eq(game.cooking.use_station(st), "Bring a cup for the soda")
	assert_eq(game.player.held, "")

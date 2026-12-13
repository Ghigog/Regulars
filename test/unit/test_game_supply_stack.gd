extends "res://test/helpers/game_case.gd"
## Two supply blocks stacked: plain use takes the lower kind, Reach (the `reach` meta
## stands in for the held key, as in test_game_reach.gd) looks up and takes the upper.

const C := Vector2i(0, 6)


func _reach(on: bool) -> void:
	game.player.set_meta("reach", on)


func _stack(boxes: Array) -> void:
	var old: Station = game.stations.get(C)
	if old != null:
		game.world._unregister(old)
		old.queue_free()
	for b: String in boxes:
		assert_true(game.world.set_down_box(C, b), "%s set down" % b)
	assert_eq(game.stations[C].type, "crate")
	game.player.position = Grid.center(Vector2i(1, 6))
	game.player.look(Vector2i(-1, 0))


func _try(dry := false) -> String:
	var st: Station = game.world.station_at(C, game.player)
	return "" if st == null else game.cooking.use_station(st, dry, game.player)


func test_plain_takes_the_first_kind():
	_stack(["box_patty", "box_cheese"])
	assert_eq(_try(true), "Take patty")
	_try()
	assert_eq(game.player.held, Tray.kind("raw", "patty"))


func test_reach_takes_the_second_kind():
	_stack(["box_patty", "box_cheese"])
	_reach(true)
	assert_eq(game.world.station_at(C, game.player), game.stations[C])
	assert_eq(_try(true), "Take cheese")
	_try()
	assert_eq(game.player.held, Tray.kind("raw", "cheese"))


func test_put_back_and_swap_per_level():
	_stack(["box_patty", "box_cheese"])
	_try()
	_reach(true)
	assert_eq(_try(true), "Swap for cheese")
	_reach(false)
	assert_eq(_try(true), "Put back")
	_try()
	assert_eq(game.player.held, "")


func test_one_kind_has_no_chip_and_reach_does_nothing():
	_stack(["box_patty"])
	assert_eq(game.card.reach_action(game.player), "")
	_reach(true)
	assert_eq(_try(true), "")
	_try()
	assert_eq(game.player.held, "")


func test_two_kinds_show_the_chip():
	_stack(["box_patty", "box_cheese"])
	assert_eq(game.card.reach_action(game.player), "Take cheese")


func test_lifting_a_stack_takes_the_top_box_then_the_last_takes_the_block():
	_to_build()
	_stack(["box_patty", "box_cheese"])
	assert_true(game.placing.pick_up(Grid.center(C)))
	assert_eq(game.player.hand.id, "box_cheese", "the upper box comes up first")
	assert_eq(game.stations[C].type, "crate", "the lower block stays")
	game.player.hand = {}
	assert_true(game.placing.pick_up(Grid.center(C)))
	assert_eq(game.player.hand.id, "box_patty")
	assert_false(game.stations.has(C), "the last box takes the block with it")
	game.placing.cancel_hand()
	assert_eq(game.kitchen.stock(C), ["box_patty"], "Esc sets it down again as a block")


func test_a_dish_rack_is_not_kept_in_a_counter():
	_to_build()
	game.ledger.money = 500
	var c: Station = game.menu_stock.stations_of("counter").filter(func(st: Station) -> bool: return not st.has_node("till"))[0]
	assert_true(game.placing.pick_catalog("dish_rack"))
	assert_false(game.placing.can_place(Vector3i(c.cell.x, c.cell.y, 0)), "a rack stands on the floor only")
	assert_eq(game.stations[c.cell], c)

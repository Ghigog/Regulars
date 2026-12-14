extends GutTest
## The saved game (written at the start of the night) and the pause menu.

const SAVE_TEST_PATH := "user://regulars_save_test.dat"
var game


func before_each():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_TEST_PATH))
	game = load("res://game/main.tscn").instantiate()
	game.first_night = false
	add_child_autofree(game)
	game.set_process(false)
	game.best_path = "user://regulars_best_test.json"
	game.theme_path = "user://regulars_theme_test.cfg"
	game.save_path = SAVE_TEST_PATH


func after_each():
	get_tree().paused = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_TEST_PATH))


func test_no_save_is_empty():
	assert_true(SaveGame.read(SAVE_TEST_PATH).is_empty())


func test_capture_round_trips_through_the_file():
	game.ledger.money = 321
	game.ledger.day = 4
	game.session.autosave()
	var d := SaveGame.read(SAVE_TEST_PATH)
	assert_false(d.is_empty())
	assert_eq(int(d.ledger.money), 321)
	assert_eq(int(d.ledger.day), 4)
	assert_true(SaveGame.blurb(d).begins_with("Day 4"))
	assert_gt(d.pieces.size(), 0)


func test_restore_rebuilds_the_room():
	game.ledger.money = 77
	game.world.add_station("table", Vector2i(7, 4), 1, 0)
	var data := SaveGame.capture(game)
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	assert_eq(other.ledger.money, 77)
	assert_true(other.stations.has(Vector2i(7, 4)))
	assert_eq(other.stations.size(), game.stations.size())
	assert_eq(other.highs.size(), game.highs.size())
	assert_eq(other.phase, other.Phase.BUILD)
	assert_ne(other.paying.till_cell(), other.NO_CELL)


func test_bought_block_survives_a_save():
	game.lot.buy(Vector2i(-2, 0))
	var data := SaveGame.capture(game)
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	assert_true(other.lot.blocks.has(Vector2i(-2, 0)))
	assert_eq(other.lot.bought, 1)


func test_a_window_survives_a_save():
	var edge := Vector3i(7, 4, 0)
	game.plan.windows[edge] = true
	var data := SaveGame.capture(game)
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	assert_true(other.plan.windows.has(edge), "the window is still in the wall")


func test_save_without_a_lot_loads_the_default():
	var data := SaveGame.capture(game)
	data.erase("lot")
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	assert_eq(other.lot.bounds(), Lot.new().bounds())
	assert_eq(other.plan.floors, game.plan.floors)


func test_closing_down_deletes_the_save():
	game.session.autosave()
	assert_true(SaveGame.exists(SAVE_TEST_PATH))
	game.day._close_down()
	assert_false(SaveGame.exists(SAVE_TEST_PATH))


func test_pause_menu_opens_and_resumes():
	game.hud.options_ui.toggle_pause()
	assert_true(game.hud.options_ui.pause_open())
	assert_true(get_tree().paused)
	game.coop.act(0, "down")
	assert_eq(game.hud.options_ui.pause.sel, 1)
	game.coop.act(0, "back")
	assert_false(game.hud.options_ui.pause_open())
	assert_false(get_tree().paused)


func test_pause_options_returns_to_pause():
	game.hud.options_ui.toggle_pause()
	game.hud.options_ui.pause.press_id("options")
	assert_true(game.hud.options_ui.options_open())
	game.hud.options_ui.toggle_options()
	assert_true(game.hud.options_ui.pause_open())
	assert_true(get_tree().paused)
	game.hud.options_ui.toggle_pause()


func test_quit_asks_first():
	game.hud.options_ui.toggle_pause()
	game.hud.options_ui.pause.press_id("quit")
	assert_true(game.hud.options_ui.pause.confirming)
	game.hud.options_ui.pause.press_id("no")
	assert_false(game.hud.options_ui.pause.confirming)
	game.hud.options_ui.toggle_pause()


func test_turned_till_round_trips_and_old_saves_face_as_before():
	var till: Node3D = game.stations[Vector2i(4, 2)].get_node("till")
	BuildStations.face_till(till, 3)
	var data := SaveGame.capture(game)
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	var back: Node3D = other.stations[Vector2i(4, 2)].get_node("till")
	assert_eq(int(back.get_meta("facing")), 3)
	assert_almost_eq(back.rotation.y, PI / 2 + 3 * PI / 2, 0.001)
	for p: Dictionary in data.pieces:
		p.erase("till_facing")
	var old = load("res://game/main.tscn").instantiate()
	old._resume_data = data
	add_child_autofree(old)
	old.set_process(false)
	assert_almost_eq(old.stations[Vector2i(4, 2)].get_node("till").rotation.y, PI / 2, 0.001)


func test_old_cheese_block_box_becomes_the_cheese_box():
	game.menu_stock.test_kitchen()
	var data := SaveGame.capture(game)
	var cells: Array = game.kitchen.cells.keys().filter(func(c: Vector2i) -> bool: return game.kitchen.has_crate(c))
	var a: Vector2i = cells[0]
	var b: Vector2i = cells[1]
	data.stock[a] = {"base": ["box_shredded_cheese"], "high": []}
	data.stock[b] = {"base": ["box_cheese", "box_shredded_cheese"], "high": []}
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	assert_eq(other.kitchen.take_stock(a).base, ["box_cheese"])
	assert_eq(other.kitchen.take_stock(b).base, ["box_cheese"], "one box of a kind per cell")


func test_an_old_plate_stack_loads_as_a_dish_rack_and_old_rack_cups_go_to_the_cup_stack():
	game.world.add_station("cups", Vector2i(2, 5))
	game.world.add_station("dish_rack", Vector2i(2, 4))
	var data := SaveGame.capture(game)
	for p: Dictionary in data.pieces:
		if p.cell == Vector2i(2, 2):
			p.type = "plates"   # a plate stack, as an old save has it
			p.count = 12
		elif p.cell == Vector2i(2, 4):
			p.count = 4
			p.rack_cups = 2   # an old rack held cups among its dishes
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	assert_eq(other.stations[Vector2i(2, 2)].type, "dish_rack", "the plate stack is a rack in the same cell")
	assert_eq(other.stations[Vector2i(2, 2)].count, Station.RACK_CAPACITY, "its plates, capped at what a rack holds")
	assert_eq(other.stations[Vector2i(2, 4)].count, 2, "the old rack keeps only its plates")
	assert_eq(other.stations[Vector2i(2, 5)].count, Station.CUPS + 2, "its cups went to the cup stack")


func _saved_cells() -> Array:
	var cells := []
	for p in SaveGame.read(SAVE_TEST_PATH).pieces:
		cells.append(p.cell)
	return cells


func test_build_quit_saves_changes_made_after_the_night_opened():
	game.phase = Game.Phase.BUILD
	game.session.autosave()
	game.ledger.money -= 55
	game.world.add_station("table", Vector2i(7, 4), 1, 0)
	game.session.save_night()
	var d := SaveGame.read(SAVE_TEST_PATH)
	assert_eq(int(d.ledger.money), game.ledger.money)
	assert_true(_saved_cells().has(Vector2i(7, 4)))


func test_build_quit_puts_a_lifted_piece_back():
	game.phase = Game.Phase.BUILD
	var c := Vector2i(7, 4)
	game.world.add_station("table", c, 1, 0)
	game.placing.pick_up(Grid.center(c), game.player)
	assert_true(game.player.hand.get("moving", false), "the table is lifted")
	game.session.save_night()
	assert_true(game.player.hand.is_empty())
	assert_true(_saved_cells().has(c))


func test_opening_the_door_saves_the_night_as_built():
	game.phase = Game.Phase.BUILD
	game.flyers_out = true
	var fryer := Vector2i(2, 5)
	game.world.add_station("fryer", fryer)
	var moved := Vector2i(7, 4)
	game.world.add_station("table", moved, 1, 0)
	game.placing.pick_up(Grid.center(fryer), game.player)
	var money: int = game.ledger.money
	game.day.start_day()
	assert_eq(game.phase, Game.Phase.SERVICE)
	var d := SaveGame.read(SAVE_TEST_PATH)
	assert_true(_saved_cells().has(moved), "the new table is saved")
	assert_true(_saved_cells().has(fryer), "the lifted fryer is back in its cell")
	assert_eq(int(d.ledger.money), money, "money is from before the stock was paid")
	assert_true(bool(d.flyers_out))
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = d
	add_child_autofree(other)
	other.set_process(false)
	assert_eq(other.phase, other.Phase.BUILD)
	assert_true(other.stations.has(moved))


func test_service_quit_leaves_the_save_alone():
	game.phase = Game.Phase.BUILD
	game.session.autosave()
	var before := FileAccess.get_file_as_string(SAVE_TEST_PATH)
	game.phase = Game.Phase.SERVICE
	game.ledger.money -= 10
	game.session.save_night()
	assert_eq(FileAccess.get_file_as_string(SAVE_TEST_PATH), before)


func test_pause_quit_label_differs_by_phase():
	game.phase = Game.Phase.BUILD
	game.hud.options_ui.toggle_pause()
	assert_eq(game.hud.options_ui.pause.buttons[3].text, "Save and quit")
	game.hud.options_ui.toggle_pause()
	game.phase = Game.Phase.SERVICE
	game.hud.options_ui.toggle_pause()
	assert_eq(game.hud.options_ui.pause.buttons[2].text, "Quit to title")
	game.hud.options_ui.toggle_pause()


func test_a_post_put_up_tonight_has_no_applicants_after_continue():
	for p in game.town.people:
		p.affinity = 0.5
	game.world.add_station("desk", Vector2i(8, 6))
	game.desk.desk_post("Grill cook", ["stove"], 0, 0)
	var data := SaveGame.capture(game)
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	var opened := int(other.staff.posts.values()[0].opened)
	assert_eq(opened, game.ledger.day, "the posting day round-trips")
	for i in 20:
		other.session._open_night()
	assert_true(other.applicants.is_empty())
	assert_true(other.staff.cvs.is_empty())


func test_a_save_from_before_the_warning_key_still_gives_a_headline():
	var data := SaveGame.capture(game)
	for p: Dictionary in data.town.people:
		p.erase("warning")
	var old = load("res://game/main.tscn").instantiate()
	old._resume_data = data
	add_child_autofree(old)
	old.set_process(false)
	for p: Dictionary in old.town.people:
		assert_true(p.has("warning"))
	assert_true(old.town.headline() is String)


func test_an_old_save_with_potato_fries_loads_as_fries():
	var fries: Dictionary = game.menu.add("side", ["fries"], "Fries")
	var cheesy: Dictionary = game.menu.add("side", ["fries", "cheese"], "Cheesy Fries")
	var data := SaveGame.capture(game)
	for it: Dictionary in data.menu.items:
		if it.id in [fries.id, cheesy.id]:
			it.ingredients = it.ingredients.map(func(i: String) -> String: return "potato" if i == "fries" else i)
	data.town.people[0].likes = ["potato"]
	data.town.people[0].dislikes = ["potato", "soda"]
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	var names := {}
	for it: Dictionary in other.menu.items:
		names[it.name] = it.ingredients
	assert_eq(names["Fries"], ["fries"])
	assert_eq(names["Cheesy Fries"], ["fries", "cheese"])
	assert_eq(other.menu.items.size(), game.menu.items.size())
	assert_eq(other.town.people[0].likes, ["fries"])
	assert_eq(other.town.people[0].dislikes, ["fries", "soda"])
	assert_eq(other.town.people.size(), game.town.people.size())


func test_a_supply_block_survives_a_save():
	game.menu_stock.stock_box("patty", Vector2i(6, 6))
	game.world.set_down_box(Vector2i(6, 6), "box_bun")
	var other = _reload(SaveGame.capture(game))
	assert_eq(other.stations[Vector2i(6, 6)].type, "crate")
	assert_eq(other.kitchen.stock(Vector2i(6, 6)), ["box_patty", "box_bun"], "both boxes, lower first")


func test_an_old_fridge_becomes_a_counter_and_its_box_a_block_of_its_own():
	game.menu_stock.test_kitchen()
	var at: Vector2i = game.menu_stock.storage_of("patty").cell
	var data: Dictionary = SaveGame.capture(game)
	for p in data.pieces:
		if p.cell == at:
			p.type = "counter"
			p.base = "fridge"
			p.node = "fridge"
	var other = _reload(data)
	assert_eq(other.stations[at].type, "counter", "fridges retire to counters")
	var block: Station = other.menu_stock.storage_of("patty")
	assert_not_null(block, "its patty box is set out")
	assert_eq(block.type, "crate", "as a supply block of its own")


# ---------------------------------------------------------------- tools and dishes left out

func _reload(data: Dictionary):
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	return other


func _spot(g, type_: String) -> Station:
	for st: Station in g.stations.values():
		if st.type == type_:
			return st
	return null


func _empty_counter(g, type_: String) -> Station:
	for st: Station in g.stations.values():
		if st.type == type_ and st.item == "":
			return st
	return null


func _free_cell(g) -> Vector2i:
	for c: Vector2i in g.plan.floors:
		if g.plan.has_floor(c) and not g.grid.is_blocked(c) and not g.clean_kit.lying.has(c):
			return c
	return Vector2i.ZERO


func test_sponge_on_a_sink_survives_and_still_speeds_washing():
	var sink := _spot(game, "sink")
	sink.set_item(CleanKit.PREFIX + "sponge", CleanTools.cleanness("sponge", 1))
	var other = _reload(SaveGame.capture(game))
	var s: Station = other.stations[sink.cell]
	assert_eq(s.item, "tool:sponge")
	assert_eq(CleanTools.used_from("sponge", s.quality), 1)
	assert_almost_eq(other.cooking.wash_hold(s), other.cooking.WASH_HOLD * CleanTools.SPONGE_WASH, 0.001)


func test_sponge_on_a_counter_survives_and_food_does_not():
	var sink := _spot(game, "sink")
	var cs: Array = game.stations.values().filter(func(st): return st.type == "counter" and st.item == "")
	cs[0].set_item("tool:sponge", 1.0)
	cs[1].set_item("raw_patty")
	var other = _reload(SaveGame.capture(game))
	assert_eq(other.stations[cs[0].cell].item, "tool:sponge")
	assert_eq(other.stations[cs[1].cell].item, "")
	assert_eq(other.clean_kit.sponge_near(other.stations[sink.cell]), game.clean_kit.sponge_near(sink))


func test_held_tool_survives():
	CleanKit.hold(game.player, "mop", 2)
	var other = _reload(SaveGame.capture(game))
	assert_eq(CleanKit.held_tool(other.player), "mop")
	assert_eq(CleanKit.held_used(other.player), 2)


func test_second_chefs_tool_is_not_lost_with_one_chef():
	var d := SaveGame.capture(game)
	d["held_tools"] = [{"tool": "", "used": 0}, {"tool": "scrubber", "used": 0}]
	var other = _reload(d)
	assert_eq(other.clean_kit.lying.size(), 1)
	var l: Dictionary = other.clean_kit.lying.values()[0]
	assert_eq(l.tool, "scrubber")
	d["held_tools"] = [{"tool": "", "used": 0}, {"tool": "sponge", "used": 2}]
	var third = _reload(d)
	var n := 0
	for st: Station in third.stations.values():
		if st.item == "tool:sponge":
			n += 1
	assert_eq(n, 1, "the sponge sits on a counter")


func test_lying_tool_survives():
	var c := _free_cell(game)
	game.clean_kit.put_down("mop", 3, c)
	var other = _reload(SaveGame.capture(game))
	assert_true(other.clean_kit.lying.has(c))
	assert_eq(other.clean_kit.lying[c].tool, "mop")
	assert_eq(int(other.clean_kit.lying[c].used), 3)


func test_dirty_dishes_survive_and_clean_ones_do_not():
	var cs: Array = game.stations.values().filter(func(st): return st.type == "counter" and st.item == "")
	cs[0].set_dish(Dish.make(Dish.PLATE, true))
	cs[1].set_dish(Dish.make(Dish.CUP, true))
	cs[2].set_dish(Dish.make(Dish.PLATE, false))
	var other = _reload(SaveGame.capture(game))
	var a: Station = other.stations[cs[0].cell]
	var b: Station = other.stations[cs[1].cell]
	assert_true(a.item == "dish" and a.dish.dirty and a.dish.vessel == Dish.PLATE)
	assert_true(b.item == "dish" and b.dish.dirty and b.dish.vessel == Dish.CUP)
	assert_eq(other.stations[cs[2].cell].item, "")


func test_an_older_save_without_the_new_keys_loads_empty():
	var d := SaveGame.capture(game)
	d.erase("held_tools")
	d.erase("lying_tools")
	for p: Dictionary in d.pieces:
		for k in ["counter_tool", "counter_used", "counter_dish"]:
			p.erase(k)
	var other = _reload(d)
	assert_eq(other.clean_kit.lying.size(), 0)
	assert_false(CleanKit.holding(other.player))

extends "res://test/helpers/game_case.gd"
## Helpers see the night out (T-123): cleaning in hand is finished, anything else is let go,
## nobody takes a new task, and each stops by a desk for their things and walks out.

const PERSON := 9
const WASHER := ["wash_up", "empty_bin", "clear_tables", "mop"]
const COOK := ["fetch", "grill", "assemble"]


func _day_with(duties: Array, at := Vector2i(3, 3)) -> Helper:
	_to_build()
	game.day.start_day()
	game.arrivals.assign([{"time": 99999.0, "idx": 13}])
	return game.crew.crew_demos.demo_hire(PERSON, "Staff", duties, at)


func _end() -> void:
	game.arrivals.clear()
	game.guests.clear()
	game.day._end_day()


func _desk() -> void:
	if game.world.find_station("desk") == null:
		game.world.add_station("desk", Vector2i(8, 6))


func _rack(sink: Station) -> Station:
	var rack: Station = game.world.find_station("dish_rack")
	if rack == null:
		rack = game.world.add_station("dish_rack", sink.cell + Vector2i(0, 1))
	rack.count = 0
	return rack


func test_a_washer_mid_wash_finishes_it_after_the_day_ends():
	var h := _day_with(WASHER)
	var sink: Station = game.world.find_station("sink")
	var rack := _rack(sink)
	sink.dirty = 3
	sink.refresh()
	var n := 0
	while n < 300 and not (not h.steps.is_empty() and str(h.steps[0].do) == "wash" and h.step_started):
		game.step(0.1)
		n += 1
	assert_lt(n, 300, "the washer started washing")
	_end()
	assert_true(h.night_clean, "a cleaner stays after closing")
	assert_false(h.task.is_empty(), "the wash is kept")
	for i in 400:
		game.step(0.1)
		if not game.crew.helpers.has(h):
			break
	assert_false(game.crew.helpers.has(h), "then they went home")
	assert_gt(rack.count, 0, "the clean plates went on the rack")
	assert_eq(sink.dirty + rack.count, 3, "none lost, and no new dish taken up")


func test_a_sink_removed_while_washing_at_night_drops_the_task_and_they_go_home():
	var h := _day_with(WASHER)
	var sink: Station = game.world.find_station("sink")
	_rack(sink)
	sink.dirty = 3
	sink.refresh()
	var n := 0
	while n < 300 and not (not h.steps.is_empty() and str(h.steps[0].do) == "wash" and h.step_started):
		game.step(0.1)
		n += 1
	assert_lt(n, 300, "the washer started washing")
	_end()
	game.phase = Game.Phase.BUILD   # the night's build phase: the sink is sold while they wash
	sink.dirty = 0   # a messy piece is not sold; the plates are in the washer's hands
	sink.refresh()
	assert_true(game.placing.pick_up(Grid.center(sink.cell)), "the sink was lifted")
	assert_true(game.placing.sell_hand(), "the sink was sold")
	for i in 600:
		game.step(0.1)
		if not game.crew.helpers.has(h):
			break
	assert_false(game.crew.helpers.has(h), "they went home")
	assert_true(h.task.is_empty(), "the wash was dropped")


func test_a_food_task_is_dropped_at_nightfall():
	var h := _day_with(COOK)
	h.task = {"type": "fetch", "key": "x"}
	h.steps = [{"do": "cook"}]
	game.crew.end_day()
	assert_true(h.task.is_empty(), "let go")
	assert_true(h.steps.is_empty(), "no steps left")


func _gone(h: Helper, steps := 3000) -> bool:
	for i in steps:
		game.step(0.1)
		if not game.crew.helpers.has(h):
			return true
	return false


func test_a_mopper_stays_until_the_floor_is_clean_then_goes_home():
	var h := _day_with(["mop"])
	_desk()
	_end()
	assert_false(h.going_home, "a cleaner stays after closing")
	var mess: FloorMess = game.floor_dirt.mess
	mess.dirt[Vector2i(6, 6)] = 2
	mess.dirt[Vector2i(5, 7)] = 1
	var left_early := false
	for i in 3000:
		game.step(0.1)
		if not game.crew.helpers.has(h):
			break
		if h.going_home and (mess.level(Vector2i(6, 6)) > 0 or mess.level(Vector2i(5, 7)) > 0):
			left_early = true
	assert_false(left_early, "no going home while dirt they can clean is left")
	assert_eq(mess.level(Vector2i(6, 6)), 0)
	assert_eq(mess.level(Vector2i(5, 7)), 0)
	assert_false(game.crew.helpers.has(h), "then they went home")


func test_a_washer_washes_and_empties_the_bin_before_going_home():
	var h := _day_with(["wash_up", "empty_bin"])
	var sink: Station = game.world.find_station("sink")
	_rack(sink)
	var bin: Station = game.world.find_station("bin")
	_end()
	sink.dirty = 3
	sink.refresh()
	bin.count = Crew.BIN_FULL
	bin.refresh()
	assert_true(_gone(h), "they went home")
	assert_eq(sink.dirty, 0, "the sink is empty")
	assert_eq(bin.count, 0, "the bin is empty")


func test_a_server_leaves_at_once_and_takes_no_task_at_night():
	var h := _day_with(["take_orders", "carry_trays"])
	_end()
	assert_true(h.going_home)
	game.floor_dirt.mess.dirt[Vector2i(6, 6)] = 2
	for i in 30:
		game.step(0.1)
		assert_true(h.task.is_empty(), "no task at night")
	assert_eq(game.floor_dirt.mess.level(Vector2i(6, 6)), 2)


func test_a_cleaner_goes_home_when_nothing_is_left_their_duties_allow():
	var h := _day_with(["empty_bin"])
	_end()
	game.floor_dirt.mess.dirt[Vector2i(6, 6)] = 2   # a mess, but no mop among their duties
	assert_true(_gone(h, 1500), "they did not wait all night")
	assert_eq(game.floor_dirt.mess.level(Vector2i(6, 6)), 2, "the floor is left")


func test_a_free_helper_stops_at_the_desk_gets_the_bag_and_is_freed_at_the_exit():
	var h := _day_with(WASHER, Vector2i(5, 3))
	_desk()
	_end()
	assert_null(h.bag)
	var collected := false
	var near_desk := false
	for i in 600:
		game.step(0.1)
		if not is_instance_valid(h) or not game.crew.helpers.has(h):
			break
		if h.home_stage == "collect":
			near_desk = true
			assert_null(h.bag, "no bag before the pause ends")
		if h.bag != null:
			collected = true
	assert_true(near_desk, "stopped at the desk")
	assert_true(collected, "carried a bag")
	assert_eq(game.crew.helpers.size(), 0, "freed at the exit")


func test_with_no_desk_they_walk_straight_out():
	var h := _day_with(WASHER, Vector2i(5, 3))
	for st: Station in game.stations.values().duplicate():
		if st.type == "desk":
			game.world.remove_station(st.cell)
	_end()
	for i in 600:
		game.step(0.1)
		assert_ne(h.home_stage, "collect")
	assert_eq(game.crew.helpers.size(), 0)


func test_opening_the_door_while_one_walks_out_leaves_no_helper():
	_day_with(WASHER, Vector2i(5, 3))
	_end()
	game.step(0.1)
	assert_eq(game.crew.helpers.size(), 1)
	game.session.open_build()
	game.day.start_day()
	var n := 0
	for h in game.crew.helpers:
		n += 1
	assert_lte(n, game.staff.employees.size(), "the day's staff only, no duplicate")
	var ids := {}
	for h in game.crew.helpers:
		assert_false(ids.has(h.person), "one helper per person")
		ids[h.person] = true

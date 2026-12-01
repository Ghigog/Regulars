extends "res://test/helpers/game_case.gd"
## A server on their way to a plated dish follows it when it is moved to another counter,
## waits while a chef holds it, and finds a way round a cell that has been shut (PRD 10.6).

const PERSON := 5
const OLD := Vector2i(4, 5)
const NEW := Vector2i(4, 3)


## A server far from the pass, a seated guest whose order is taken, and a burger plated on
## OLD. Steps until the server has the carry task and is walking.
func _walking_server(start := Vector2i(1, 6)) -> Dictionary:
	_to_build()
	game.day.start_day()
	game.crew.crew_demos.demo_hire(PERSON, "Server", ["serve_tables"], start)
	var h: Helper = game.crew.helpers[0]
	var g := _ordered_guest()
	_cook_burger()
	game.cooking.use_station(game.stations[OLD])   # put down on a counter
	assert_eq(game.stations[OLD].item, "dish")
	for i in 100:
		game.step(0.1)
		if h.task.get("type", "") == "carry" and not h.path.is_empty():
			break
	assert_eq(h.task.get("type", ""), "carry", "the server took the carry")
	return {"h": h, "g": g}


func _move_dish(from: Vector2i, to: Vector2i) -> void:
	var d: Dish = game.stations[from].dish
	game.stations[from].set_item("")
	game.stations[to].set_item("dish")
	game.stations[to].dish = d


func test_a_server_follows_a_moved_plate_and_serves_it():
	var r := _walking_server()
	var h: Helper = r.h
	var key: String = h.task.key
	_move_dish(OLD, NEW)
	game.step(0.1)
	var near := func(c: Vector2i) -> bool: return absi(h.stand.x - c.x) + absi(h.stand.y - c.y) == 1
	assert_true(near.call(NEW), "the stand moved to the new counter within a rebuild")
	var desk_trips := 0
	for i in 600:
		game.step(0.1)
		if absi(h.stand.x - OLD.x) + absi(h.stand.y - OLD.y) == 1 or h.task.is_empty() and r.g.state == "waiting":
			desk_trips += 1   # stood for the old counter, or let the task go and went back to the desk
		if h.task.has("key"):
			assert_eq(h.task.key, key, "the same task throughout")
		if r.g.state in ["eating", "paying"]:
			break
	assert_eq(game.crew.board.task_of(PERSON).get("key", key), key)
	assert_eq(desk_trips, 0, "never set out for the old counter or the desk")
	assert_true(r.g.state in ["eating", "paying"], "the guest was served")


func test_the_carry_key_follows_the_dish_not_its_cell():
	var r := _walking_server()
	var before: String = (r.h as Helper).task.key
	_move_dish(OLD, NEW)
	game.crew.board.rebuild(game.crew.room_view.world())
	assert_true(game.crew.board.tasks.has(before), "the same key on the board after the move")


func test_a_server_waits_while_a_chef_holds_the_plate():
	var r := _walking_server()
	var h: Helper = r.h
	var d: Dish = game.stations[OLD].dish
	game.stations[OLD].set_item("")
	game.player.dishes.append(d)
	for i in 10:
		game.step(0.1)
	var held_at := h.cell()
	for i in 20:
		game.step(0.1)
	assert_eq(h.task.get("type", ""), "carry", "still on the task")
	assert_lt(h.cell().distance_to(held_at), 1.5, "stopped where they were")
	game.player.dishes.clear()
	game.stations[NEW].set_item("dish")
	game.stations[NEW].dish = d
	game.step(0.1)
	assert_false(h.path.is_empty() and h.stand == h.cell(), "heads for the new counter")
	for i in 600:
		game.step(0.1)
		if r.g.state in ["eating", "paying"]:
			break
	assert_true(r.g.state in ["eating", "paying"], "the guest was served")


func test_a_server_drops_a_plate_that_was_binned():
	var r := _walking_server()
	var h: Helper = r.h
	game.stations[OLD].set_item("")
	for i in 60:
		game.step(0.1)
	assert_ne(h.task.get("type", ""), "carry", "the task was dropped after the grace")


func test_a_helper_walks_round_a_cell_that_becomes_blocked():
	var r := _walking_server(Vector2i(1, 3))
	var h: Helper = r.h
	assert_gt(h.path.size(), 2, "a path ahead")
	var shut: Vector2i = h.path[1]
	game.grid.blocked[shut] = true
	var key: String = h.task.key
	for i in 600:
		game.step(0.1)
		assert_ne(h.cell(), shut, "never walked into the shut cell")
		if r.g.state in ["eating", "paying"]:
			break
	assert_true(r.g.state in ["eating", "paying"], "still arrived and served")

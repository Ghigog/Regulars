extends "res://test/helpers/game_case.gd"
## With no order open, a hired cook builds whole menu dishes ahead through the usual crew steps,
## leaves them on a worktop untagged (-1), and the next guest who orders one is served it.

const DUTIES := ["stove", "board", "assemble", "serve_tables"]


func _open() -> void:
	_to_build()
	game.day.start_day()
	game.crew.crew_demos.demo_hire(5, "Cook", DUTIES, Vector2i(3, 3))


func _unclaimed_plates() -> int:
	var n := 0
	for st: Station in game.stations.values():
		if st.item == "dish" and st.dish != null and st.dish.ticket == -1 and st.dish.is_ready(game.menu.items):
			n += 1
	return n


func test_a_cook_makes_a_whole_dish_ahead_and_leaves_it_untagged():
	_open()
	for i in 1500:
		game.step(0.1)
		if _unclaimed_plates() > 0:
			break
	assert_gt(_unclaimed_plates(), 0, "a finished dish waits on a worktop with ticket -1")
	assert_true(game.tickets.is_empty(), "no order was ever on the rail for it")
	assert_eq(game.player.held, "", "the chef touched nothing")


func test_the_next_guest_is_served_the_dish_made_ahead():
	_open()
	for i in 1500:
		game.step(0.1)
		if _unclaimed_plates() > 0:
			break
	game.crew.crew_demos.demo_hire(6, "Server", ["serve_tables"], Vector2i(1, 6))
	var g := _ordered_guest()
	var served := false
	for i in 600:
		game.step(0.1)
		if g.state in ["eating", "paying"]:
			served = true
			break
	assert_true(served, "the guest eats the waiting plate")

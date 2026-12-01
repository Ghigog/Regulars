extends "res://test/helpers/game_case.gd"
## T-177: when not every wage can be paid, opening up asks who goes unpaid first.


func _hire3() -> Array:
	var ids: Array = []
	for person in [2, 5, 9]:
		var pid: int = game.staff.add_post("Job", ["stove"], 0, 0, 99)
		var cv: Dictionary = game.staff._make_cv(person, Staff.skills_from(EVEN), 3, 1.0, pid)
		game.staff.cvs.append(cv)
		game.staff.hire(cv.id, -1, 1)
		ids.append(person)
	return ids


const EVEN := {"food": 3, "service": 3, "clean": 3}


func _short_door() -> Array:
	var ids := _hire3()
	_to_door()
	game.ledger.money = game.menu_stock.night_cost() + game.staff.wages_due() - 1
	game.day.use_door(game.player)
	return ids


func _to_door() -> void:
	game.arrivals.clear()
	for i in 12:
		game.step(0.2)   # the empty day ends: the receipt
	game.session.open_build()
	game.player.position = Game.DOORWAY + Vector3(-0.6, 0, 0)
	assert_eq(game.menu_stock.open_block(), "", "set-up: the door can open")


func test_short_money_opens_the_card_not_the_day():
	var ids := _short_door()
	assert_true(game.hud.wages_ui.is_open())
	assert_eq(game.phase, Game.Phase.BUILD)
	assert_eq(game.hud.wages_ui.unpaid, [ids[2]] as Array[int], "the last hired is pre-ticked")
	game.hud.wages_ui.close()


func test_choosing_a_hire_leaves_exactly_that_hire_unpaid():
	var ids := _short_door()
	var ui = game.hud.wages_ui
	ui.toggle(ids[2])
	assert_false(ui.fits(), "nobody ticked: too much")
	ui.toggle(ids[0])
	assert_true(ui.fits())
	var money: int = game.ledger.money
	ui.press_id("open")
	assert_false(ui.is_open())
	assert_ne(game.phase, Game.Phase.BUILD)
	assert_true(game.staff.employee(ids[0]).unpaid_last)
	assert_false(game.staff.employee(ids[1]).unpaid_last)
	assert_false(game.staff.employee(ids[2]).unpaid_last)
	assert_lt(game.ledger.money, money)


func test_open_up_refused_while_too_few_are_ticked():
	var ids := _short_door()
	var ui = game.hud.wages_ui
	ui.toggle(ids[2])
	ui.press_id("open")
	assert_true(ui.is_open())
	assert_eq(game.phase, Game.Phase.BUILD)
	ui.close()


func test_back_closes_with_nothing_paid():
	_short_door()
	var money: int = game.ledger.money
	game.hud.wages_ui.press_id("back")
	assert_false(game.hud.wages_ui.is_open())
	assert_eq(game.phase, Game.Phase.BUILD)
	assert_eq(game.ledger.money, money)
	assert_false(game.get_tree().paused)


func test_enough_money_opens_with_no_card():
	_hire3()
	_to_door()
	game.ledger.money = game.menu_stock.night_cost() + game.staff.wages_due() + 100
	game.day.use_door(game.player)
	assert_false(game.hud.wages_ui.is_open())
	assert_ne(game.phase, Game.Phase.BUILD)

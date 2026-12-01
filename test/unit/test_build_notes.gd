extends "res://test/helpers/game_case.gd"


func test_restock_note_is_a_basket_with_the_cost_over_it():
	_to_build()
	game.hud.menu_notes.refresh()
	var n = game.hud.menu_notes
	assert_eq(n.cost_tag.text, "−$%d" % game.menu_stock.night_cost())
	assert_false(n.open)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	n._clicked(click)
	assert_true(n.open, "a tap opens the breakdown")
	n._clicked(click)
	assert_false(n.open, "a second tap closes it")
	game.ledger.money = game.menu_stock.night_cost() - 1
	n.refresh()
	assert_eq(n.cost_tag.get_theme_color("font_color"), Hud.CORAL)


func test_restock_note_stays_away_during_service():
	_to_build()
	assert_not_null(game.hud.menu_notes)
	game.day.open_room()
	game.hud.hints_ui.show_build()
	assert_null(game.hud.build_bar, "service draws no build bar, however it is asked")
	game.hud.hints_ui.show_build()
	assert_null(game.hud.build_bar)


func test_restock_note_returns_with_the_next_build_phase():
	_to_build()
	game.day.open_room()
	game.hud.hints_ui.show_build()
	game.phase = Game.Phase.SUMMARY   # the day ended and its receipt closes
	game.session.open_build()
	assert_not_null(game.hud.build_bar)
	assert_true(game.hud.menu_notes.is_visible_in_tree())
	assert_eq(game.hud.menu_notes.cost_tag.text, "−$%d" % game.menu_stock.night_cost())

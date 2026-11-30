extends "res://test/helpers/game_case.gd"
## Practice from the build-phase pause menu: service with no guests in the player's own
## kitchen, nothing kept, ended from the pause menu back to the saved night.

const SAVE := "user://regulars_practice_test.json"


func before_each():
	super.before_each()
	DirAccess.remove_absolute(SAVE)
	game.save_path = SAVE
	_to_build()
	game.hud.options_ui.toggle_pause()


func after_each():
	DirAccess.remove_absolute(SAVE)


func _pause() -> PauseMenu:
	return game.hud.options_ui.pause


func _texts(p: PauseMenu) -> Array:
	return p.buttons.map(func(b: Button) -> String: return b.text)


func test_pause_menu_lists_practice_in_the_build_phase():
	assert_eq(game.phase, Game.Phase.BUILD)
	assert_eq(_texts(_pause()), ["Resume", "Options", "Practice", "Save and quit"])


func test_pause_menu_has_no_practice_in_service():
	game.hud.options_ui.toggle_pause()
	game.phase = Game.Phase.SERVICE
	game.hud.options_ui.toggle_pause()
	assert_false(_texts(_pause()).has("Practice"))


func test_practice_starts_service_with_no_guests_in_the_players_kitchen():
	var stations: int = game.stations.size()
	_pause().press_id("practice")
	assert_null(_pause())
	assert_true(game.practice)
	assert_eq(game.phase, Game.Phase.SERVICE)
	assert_true(game.door_open)
	assert_eq(game.stations.size(), stations)
	assert_true(FileAccess.file_exists(SAVE))
	assert_true(game.arrivals.is_empty())
	game.step(5.0)
	assert_true(game.guests.is_empty())


func test_pause_menu_has_no_practice_during_practice():
	_pause().press_id("practice")
	game.hud.options_ui.toggle_pause()
	assert_false(_texts(_pause()).has("Practice"))
	assert_eq(_pause().quit_label(), "End practice")


func test_practice_does_not_end_or_change_anything():
	var money: int = game.ledger.money
	var day: int = game.ledger.day
	var rep = game.ledger.reputation
	_pause().press_id("practice")
	game.step(game.day.day_length() + 30.0)
	assert_eq(game.phase, Game.Phase.SERVICE)
	assert_eq(game.ledger.money, money)
	assert_eq(game.ledger.day, day)
	assert_eq(game.ledger.reputation, rep)
	assert_ne(game.day.door_action(game.player), "Close early")


func test_end_practice_returns_to_the_saved_night_without_confirming():
	_pause().press_id("practice")
	game.hud.options_ui.toggle_pause()
	var pause := _pause()
	pause.press_id("quit")   # the scene reload has no tree to run in here
	assert_engine_error("current_scene")
	assert_false(pause.confirming)
	assert_false(Game._resume_data.is_empty())
	Game._resume_data = {}

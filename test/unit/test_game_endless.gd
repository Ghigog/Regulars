extends "res://test/helpers/game_case.gd"
## Endless mode: after the critic's five stars the player may keep playing the same run.

const SAVE_TEST_PATH := "user://regulars_endless_test.dat"


func before_each():
	super.before_each()
	game.save_path = SAVE_TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.best_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_TEST_PATH))


func after_each():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_TEST_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.best_path))


func _five_star_receipt() -> void:
	game.ledger.day = 6
	game.ledger.money = 345
	game.phase = Game.Phase.SUMMARY
	game.last_day = {"review": {"stars": 5}}
	game.session.open_build()


func _button_texts(node: Node, out: Array) -> Array:
	if node is Button:
		out.append(node.text)
	for c in node.get_children():
		_button_texts(c, out)
	return out


func test_won_card_offers_both_buttons_and_does_not_end_the_run():
	game.session.autosave()
	_five_star_receipt()
	var texts := _button_texts(game.hud.center, [])
	assert_eq(texts.size(), 2)
	assert_true(texts[0].begins_with("Keep playing"))
	assert_true(texts[1].begins_with("Play again"))
	assert_true(game.won_pending)
	assert_ne(game.phase, Game.Phase.CLOSED)
	assert_true(SaveGame.exists(SAVE_TEST_PATH), "the run has not ended yet")
	assert_eq(int(game.day.load_best().won_by.easy.days), 6, "the best won run is recorded")


func test_keep_playing_opens_the_build_night_intact():
	_five_star_receipt()
	game.session.keep_playing()
	assert_eq(game.phase, Game.Phase.BUILD)
	assert_true(game.endless)
	assert_false(game.won_pending)
	assert_eq(game.ledger.day, 6)
	assert_eq(game.ledger.money, 345)
	assert_true(SaveGame.exists(SAVE_TEST_PATH))
	assert_eq(_button_texts(game.hud.center, []).size(), 0, "the card is gone")
	assert_not_null(game.hud.build_bar)


func test_second_five_stars_in_endless_goes_to_the_night():
	_five_star_receipt()
	game.session.keep_playing()
	game.phase = Game.Phase.SUMMARY
	game.last_day = {"review": {"stars": 5}}
	game.session.open_build()
	assert_eq(game.phase, Game.Phase.BUILD)
	assert_false(game.won_pending)


func test_endless_survives_save_and_load():
	game.endless = true
	var data := SaveGame.capture(game)
	var other = load("res://game/main.tscn").instantiate()
	other._resume_data = data
	add_child_autofree(other)
	other.set_process(false)
	assert_true(other.endless)
	data.erase("endless")
	var old = load("res://game/main.tscn").instantiate()
	old._resume_data = data
	add_child_autofree(old)
	old.set_process(false)
	assert_false(old.endless, "an old save is not endless")


func test_losing_in_endless_keeps_best_won_run():
	_five_star_receipt()
	game.session.keep_playing()
	game.ledger.day = 12
	game.day._close_down()
	assert_eq(game.phase, Game.Phase.CLOSED)
	assert_eq(int(game.day.load_best().won_by.easy.days), 6)
	assert_false(SaveGame.exists(SAVE_TEST_PATH))


func test_play_again_ends_the_run():
	_five_star_receipt()
	# play_again is _end_run then restart (a scene reload, not driven here)
	game.day._end_run()
	assert_eq(game.phase, Game.Phase.CLOSED)
	assert_false(SaveGame.exists(SAVE_TEST_PATH))

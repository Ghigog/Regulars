extends "res://test/helpers/game_case.gd"
## The run's goals in the scene: ticking, winning on all of them, and the save.

const SAVE_TEST_PATH := "user://regulars_goals_test.dat"


func before_each():
	super.before_each()
	game.save_path = SAVE_TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.best_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_TEST_PATH))


func after_each():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_TEST_PATH))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.best_path))
	Game._difficulty = "easy"


func _receipt(stars: int) -> void:
	game.phase = Game.Phase.SUMMARY
	game.last_day = {"review": {"stars": stars}}
	game.session.open_build()


func test_easy_wins_on_five_stars():
	game.goals_state = Goals.new("easy")
	_receipt(5)
	assert_true(game.won_pending)


func test_medium_with_five_stars_but_too_few_seats_goes_on():
	game.goals_state = Goals.new("medium")
	_receipt(5)
	assert_false(game.won_pending)
	assert_eq(game.phase, Game.Phase.BUILD)


func test_hard_ticks_rep_with_toast_and_wins_after_receipt():
	game.goals_state = Goals.new("hard")
	for id in [Goals.STARS, Goals.SEATS, Goals.AT_ONCE]:
		game.goals_state.ticked.append(id)
	game.phase = Game.Phase.SERVICE
	game.ledger.reputation = 91.0
	game.audio.last_sfx = ""
	game.goals.check()
	assert_true(game.goals_state.is_ticked(Goals.REP))
	assert_eq(game.audio.last_sfx, "perfect")
	assert_eq(game.last_day.get("goals"), [Goals.REP])
	game.phase = Game.Phase.SUMMARY
	game.session.open_build()
	assert_true(game.won_pending)


func test_goals_ticked_in_service_reach_the_receipt():
	game.goals_state = Goals.new("hard")
	game.phase = Game.Phase.SERVICE
	game.ledger.reputation = 91.0
	game.goals.check()
	game.last_day = {}
	game.goals.stamp_day()
	assert_eq(game.last_day.get("goals"), [Goals.REP])
	game.goals.stamp_day()
	assert_eq(game.last_day.get("goals"), [])


func test_goals_survive_a_save():
	game.goals_state = Goals.new("medium")
	game.goals_state.ticked.append_array([Goals.SEATS, Goals.AT_ONCE])
	var d := SaveGame.capture(game)
	game.goals_state = Goals.new("easy")
	SaveGame.restore_world(game, d)
	assert_eq(game.goals_state.difficulty, "medium")
	assert_eq(game.goals_state.ticked, [Goals.SEATS, Goals.AT_ONCE])


func test_old_save_restores_as_easy():
	var d := SaveGame.capture(game)
	d.erase("goals")
	game.goals_state = Goals.new("hard")
	SaveGame.restore_world(game, d)
	assert_eq(game.goals_state.difficulty, "easy")
	assert_false(game.goals_state.is_ticked(Goals.STARS))

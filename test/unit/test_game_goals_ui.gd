extends "res://test/helpers/game_case.gd"
## The goals card of the build night and the goal stamps on the receipt.


func after_each():
	Game._difficulty = "easy"


func _build_night(difficulty: String) -> void:
	game.goals_state = Goals.new(difficulty)
	game.phase = Game.Phase.BUILD
	game.hud.hints_ui.show_build()
	game.hud.update_status()


func _texts() -> Array[String]:
	var out: Array[String] = []
	for r in game.hud.goals_ui.rows():
		out.append(r.text)
	return out


func test_medium_card_reads_progress_and_a_tick():
	game.goals_state = Goals.new("medium")
	game.goals_state.ticked.append(Goals.STARS)
	game.goals_state.best = {Goals.STARS: 5.0, Goals.SEATS: 7.0, Goals.AT_ONCE: 6.0}
	game.phase = Game.Phase.BUILD
	game.hud.hints_ui.show_build()
	game.hud.update_status()
	assert_not_null(game.hud.goals_ui.card)
	assert_eq(_texts(), ["Stars 5/5", "Seats 7/10", "Most at once 6/10"] as Array[String])
	assert_true(game.hud.goals_ui.rows()[0].done)
	assert_false(game.hud.goals_ui.rows()[1].done)


func test_easy_card_shows_only_the_star_goal():
	_build_night("easy")
	assert_eq(game.hud.goals_ui.rows().size(), 1)
	assert_eq(game.hud.goals_ui.card.get_child(0).get_child_count(), 1)


func test_card_is_rebuilt_only_when_a_value_changes_and_goes_with_the_build_bar():
	_build_night("medium")
	var first = game.hud.goals_ui.card
	game.hud.update_status()
	assert_eq(game.hud.goals_ui.card, first)
	game.goals_state.best[Goals.SEATS] = 8.0
	game.hud.update_status()
	assert_ne(game.hud.goals_ui.card, first)
	game.hud.hide_build()
	assert_null(game.hud.goals_ui.card)


func test_receipt_stamps_only_goals_ticked_today():
	game.goals_state = Goals.new("medium")
	game.goals_state.ticked.append(Goals.SEATS)   # ticked on an earlier day
	game.phase = Game.Phase.SERVICE
	game.goals_state.best[Goals.AT_ONCE] = 9.0
	game.goals.today.clear()
	game.goals_state.ticked.append(Goals.AT_ONCE)
	game.goals._announce(Goals.AT_ONCE)
	game.day._end_day()
	assert_eq(game.last_day.goals, [Goals.AT_ONCE])
	var found := []
	_collect(game.hud.center, found)
	assert_eq(found.filter(func(t): return t == HudGoals.NAMES[Goals.AT_ONCE]).size(), 1)
	assert_false(HudGoals.NAMES[Goals.SEATS] in found)
	assert_true(game.goals.today.is_empty())


func _collect(n: Node, out: Array) -> void:
	if n is Label:
		out.append(n.text)
	for c in n.get_children():
		_collect(c, out)

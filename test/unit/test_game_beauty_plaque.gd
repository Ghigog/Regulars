extends "res://test/helpers/game_case.gd"
## The beauty plaque follows the points as pieces are placed and sold.

func _jukebox() -> Station:
	var st := Station.new()
	st.type = "jukebox"
	st.cell = Vector2i(1, 1)
	return st


func test_plaque_follows_placing_and_selling() -> void:
	game.phase = Game.Phase.BUILD   # the plaque belongs to the night
	game.hud.hints_ui.show_build()
	var ui: HudBeauty = game.hud.beauty_ui
	assert_true(ui.is_open())
	var before: int = game.decor.beauty_points()
	var st := _jukebox()
	game.stations[st.cell] = st
	ui.refresh()
	var pts: int = game.decor.beauty_points()
	assert_gt(pts, before)
	assert_true(ui._points.text.begins_with(str(pts)))
	assert_eq(ui._grade.text, Beauty.grade_for(pts).name)
	game.stations.erase(st.cell)
	ui.refresh()
	assert_true(ui._points.text.begins_with(str(before)))
	st.free()


func test_new_grade_stamps_and_hide_frees() -> void:
	game.phase = Game.Phase.BUILD   # the plaque belongs to the night
	game.hud.hints_ui.show_build()
	var ui: HudBeauty = game.hud.beauty_ui
	var made: Array[Station] = []
	var n := 0
	while Beauty.grade_for(game.decor.beauty_points()).index == 0 and n < 300:
		var st := _jukebox()
		st.cell = Vector2i(100 + n, 100)
		game.stations[st.cell] = st
		made.append(st)
		n += 1
	var g := Beauty.grade_for(game.decor.beauty_points())
	assert_gt(int(g.index), 0, "the room reaches a grade above Plain")
	ui._shown_grade = int(g.index) - 1   # as if the plaque showed the grade below
	ui._shown = 0
	ui.refresh()
	assert_true(ui._stamp.visible, "the grade stamp presses on")
	assert_eq(game.audio.last_sfx, "ding")
	assert_eq(ui._mult.text, "Prices x%s" % Beauty.mult_text(Beauty.mult_for(game.decor.beauty_points())))
	for st in made:
		game.stations.erase(st.cell)
		st.free()
	game.hud.hide_build()
	await get_tree().process_frame
	assert_false(ui.is_open())

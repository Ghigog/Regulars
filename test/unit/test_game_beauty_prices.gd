extends "res://test/helpers/game_case.gd"
## Beauty raises every menu price; tonight's multiplier is fixed when the door opens.


func _decorate(n: int) -> Array[Station]:
	var out: Array[Station] = []
	for i in n:
		var st := Station.new()
		st.type = "jukebox"
		st.cell = Vector2i(30 + i, 30)
		game.stations[st.cell] = st
		out.append(st)
	return out


func _undecorate(list: Array[Station]) -> void:
	for st in list:
		game.stations.erase(st.cell)
		st.free()


func test_price_of_applies_multiplier_after_level() -> void:
	var soda := {"ingredients": ["lettuce"], "price_level": "cheap"}
	assert_eq(Menu.price_of(soda, 1.0), 1)
	assert_eq(Menu.price_of(soda, 4.0), 4)
	var burger := {"ingredients": ["patty", "bun", "cheese"], "price_level": "dear"}
	assert_eq(Menu.price_of(burger, 2.5), roundi(Menu.price_of(burger) * 2.5))
	var prev := 0
	for lvl in Menu.LEVELS:
		burger.price_level = lvl
		assert_gte(Menu.price_of(burger, 4.0), prev, "cheap <= fair <= dear")
		prev = Menu.price_of(burger, 4.0)


func test_save_round_trip_and_old_saves() -> void:
	game.price_mult = 2.5
	game.price_grade = "Smart"
	var data := SaveGame.capture(game)
	assert_eq(float(data.price_mult), 2.5)
	data.erase("price_mult")
	data.erase("price_grade")
	game.price_mult = 9.0
	SaveGame.restore_world(game, data)
	assert_eq(game.price_mult, 1.0)
	assert_eq(game.price_grade, "Plain")


func test_start_day_fixes_the_multiplier_and_service_decor_does_not_move_it() -> void:
	_to_build()
	var list := _decorate(60)
	var pts: int = game.decor.beauty_points()
	assert_gt(Beauty.mult_for(pts), 1.0)
	game.day.start_day()
	assert_eq(game.price_mult, Beauty.mult_for(pts))
	assert_eq(game.price_grade, game.decor.beauty_grade().name)
	var fixed: float = game.price_mult
	_undecorate(list)
	assert_lt(game.decor.beauty_points(), pts)
	assert_eq(game.price_mult, fixed, "selling decor mid-service changes nothing tonight")
	game.day._end_day()
	assert_eq(game.last_day.beauty_grade, game.price_grade)
	assert_eq(float(game.last_day.price_mult), fixed)

extends "res://test/helpers/game_case.gd"
## Placing a piece raises the restaurant's beauty points.

func test_placing_a_piece_raises_beauty() -> void:
	var before: int = game.decor.beauty_points()
	game.ledger.money = 900
	game.ledger.xp = 100000
	var st := Station.new()
	st.type = "jukebox"
	st.cell = Vector2i(1, 1)
	game.stations[st.cell] = st
	assert_gt(game.decor.beauty_points(), before)
	assert_true(game.decor.beauty_grade().has("name"))
	game.stations.erase(st.cell)
	st.free()

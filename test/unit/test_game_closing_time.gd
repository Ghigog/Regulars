extends "res://test/helpers/game_case.gd"
## The closing-time chime: once per service day, when the clock reaches day_length.


func _service() -> void:
	game.phase = Game.Phase.SERVICE
	game.door_open = true
	game.practice = false
	game.clock = game.day.day_length() - 0.1
	game.audio.last_sfx = ""


func test_chime_plays_once_when_clock_crosses_day_length():
	_service()
	game.step(0.2)
	assert_eq(game.audio.last_sfx, "close")
	assert_true(game.door_open)
	assert_eq(game.phase, Game.Phase.SERVICE)


func test_chime_does_not_repeat_on_later_frames():
	_service()
	game.step(0.2)
	game.audio.last_sfx = ""
	game.step(0.2)
	assert_ne(game.audio.last_sfx, "close")


func test_chime_plays_again_next_day():
	_service()
	game.step(0.2)
	game.audio.last_sfx = ""
	game.clock = game.day.day_length() - 0.1
	game.step(0.2)
	assert_eq(game.audio.last_sfx, "close")


func test_no_chime_after_close_early():
	_service()
	game.door_open = false
	game.step(0.2)
	assert_ne(game.audio.last_sfx, "close")


func test_no_chime_on_practice_day():
	_service()
	game.practice = true
	game.step(0.2)
	assert_ne(game.audio.last_sfx, "close")

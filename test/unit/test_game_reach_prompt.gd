extends "res://test/helpers/game_case.gd"
## Where the prompt bubble sits: over the door only for a door action, and over the shelf
## it reaches when the Reach chip is all there is.

const C := Vector2i(0, 6)


func _counter_with_shelf() -> void:
	if not game.stations.has(C):
		game.world.add_station("counter", C)
	if not game.highs.has(C):
		game.world.add_high("shelf", C)
	game.kitchen.cells[C].stock.high.assign(["box_cheese"])
	game.player.position = Grid.center(Vector2i(1, 6))
	game.player.look(Vector2i(-1, 0))


func _shelf_anchor() -> Vector2:
	return game.cam.unproject_position(Grid.center(C) + Vector3(0, BuildStations.HIGH_Y0 + 0.9, 0))


func _bubble_foot() -> Vector2:
	var s: Control = game.hud._prompts[0].sheet
	return Vector2(s.position.x + s.size.x / 2.0, s.position.y + s.size.y)


func _door_anchor() -> Vector2:
	return game.cam.unproject_position(Game.DOORWAY + Vector3(0, 2.9, 0))


func test_service_reach_chip_sits_over_the_shelf_not_the_door():
	_counter_with_shelf()
	game._update_cursor(game.player)
	assert_true(game.hud._prompts[0].sheet.visible)
	assert_lt(_bubble_foot().distance_to(_shelf_anchor()), 130.0)   # the stack may nudge it above the walk keys
	assert_gt(_bubble_foot().distance_to(_door_anchor()), 300.0)


func test_night_reach_chip_sits_over_the_wall_shelf():
	_counter_with_shelf()
	game.phase = Game.Phase.BUILD
	assert_true(game.card.reach_action(game.player).begins_with("Pick up"))
	game._update_cursor(game.player)
	assert_true(game.hud._prompts[0].sheet.visible)
	assert_lt(_bubble_foot().distance_to(_shelf_anchor()), 130.0)   # the stack may nudge it above the walk keys
	assert_gt(_bubble_foot().distance_to(_door_anchor()), 300.0)


func test_night_at_the_door_still_opens_up_over_the_door():
	game.phase = Game.Phase.BUILD
	game.player.position = Game.DOORWAY - Vector3(0.5, 0, 0)
	game._update_cursor(game.player)
	assert_eq(game.hud.last_action, "Open up")
	assert_lt(_bubble_foot().distance_to(_door_anchor()), 60.0)


func test_nothing_reachable_away_from_the_door_shows_no_bubble():
	game.player.position = Grid.center(Vector2i(3, 3))
	game._update_cursor(game.player)
	assert_false(game.hud._prompts[0].sheet.visible)

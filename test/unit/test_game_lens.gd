extends "res://test/helpers/game_case.gd"
## The tilt-shift keeps the room sharp: the region follows the room's box on screen.


func _uv(p: Vector3) -> Vector2:
	return game.cam.unproject_position(p) / Vector2(game.get_viewport().get_visible_rect().size)


func _tops_inside() -> bool:
	var b: Rect2i = game.plan.bounds()
	for c in [Vector2(b.position), Vector2(b.end.x, b.position.y), Vector2(b.end), Vector2(b.position.x, b.end.y)]:
		if not game.audio.lens_contains(_uv(Vector3(c.x, Scenery.WALL_H, c.y)) ):
			return false
	return true


func _frames(n := 4) -> void:
	for i in n:
		game._update_camera(0.1)


func test_wall_tops_are_sharp_and_far_pavement_is_blurred() -> void:
	_frames()
	assert_true(_tops_inside())
	assert_false(game.audio.lens_contains(_uv(Grid.center(game.spawn_cell()))))


func test_region_follows_an_enlarged_room() -> void:
	_frames()
	var b: Rect2i = game.plan.bounds()
	game.plan.fill(Rect2i(b.position - Vector2i(2, 2), b.size + Vector2i(2, 2)), "tile")
	assert_gt(game.plan.bounds().size.x, b.size.x, "the room grew")
	game.world._rebuild_room()
	_frames(60)
	assert_true(_tops_inside())
	assert_false(game.audio.lens_contains(_uv(Grid.center(game.spawn_cell()))))

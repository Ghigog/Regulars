extends "res://test/helpers/game_case.gd"

# The camera follows the chefs while they play: every chef, and the floor a few
# cells round them, stays on screen, zoomed in as close as that allows.

const ASPECT := 1440.0 / 900.0


## Puts the camera where it wants to be, as after a second or two.
func _settle() -> void:
	var want: Array = game.camera.target()
	game.cam.position = want[0] + game.CAM_OFFSET
	game.cam.size = want[1]


## Whether a world point lands on the screen.
func _on_screen(p: Vector3) -> bool:
	var s: Vector2 = game.cam.unproject_position(p)
	var r: Vector2 = game.get_viewport().get_visible_rect().size
	return s.x >= 0.0 and s.y >= 0.0 and s.x <= r.x and s.y <= r.y


func test_one_chef_is_framed_close():
	game.player.position = Grid.center(Vector2i(4, 4))
	_settle()
	assert_lt(game.cam.size, game.CLOSE_SIZE, "closer than the old service view")
	for p in game.camera.chef_points():
		assert_true(_on_screen(p), "%s round the chef is on screen" % p)


func test_two_chefs_apart_both_stay_on_screen():
	game.player.position = Grid.center(Vector2i(1, 1))
	var two = game.add_chef(Vector2i(7, 5))
	two.position = Grid.center(Vector2i(7, 5))
	_settle()
	assert_gt(game.cam.size, GameCamera.MIN_SIZE, "zoomed out to take both in")
	for p in game.camera.chef_points():
		assert_true(_on_screen(p), "%s is on screen" % p)


func test_zoom_out_stops_at_the_limit():
	var far: Array[Vector3] = [Vector3(-30, 0, -30), Vector3(30, 0, 30)]
	var got: Array = game.camera.fit(far, ASPECT, Vector3.ZERO, 100.0)
	assert_eq(got[1], GameCamera.MAX_SIZE)


func test_close_view_does_not_pan_past_the_wide_view():
	# A chef at the far edge of the wide view: the close view stops at that edge
	# instead of centring on them over bare paper.
	var wide_focus := Vector3(5, 0, 5)
	var edge: Array[Vector3] = [Vector3(40, 0, 5)]
	var got: Array = game.camera.fit(edge, ASPECT, wide_focus, 12.0)
	var gap: float = (got[0] - wide_focus).length()
	assert_gt(gap, 0.5, "it pans toward the chef")
	assert_lt(gap, 12.0 * ASPECT / 2.0, "but not past the wide view's edge")


func test_focus_is_on_the_ground():
	var got: Array = game.camera.fit([Vector3(3, 0, 4)] as Array[Vector3], ASPECT, Vector3(3, 0, 4), 100.0)
	assert_almost_eq(got[0].y, 0.0, 0.001)
	assert_almost_eq(got[0].x, 3.0, 0.001)
	assert_almost_eq(got[0].z, 4.0, 0.001)


func test_between_days_the_camera_sits_wide():
	game.phase = game.Phase.SUMMARY
	assert_eq(game.camera.target(), [game._frame[0], game._frame[1]])


func test_a_held_demo_frame_wins():
	game.camera.follow = false
	assert_eq(game.camera.target(), [game._frame[2], game._frame[3]])

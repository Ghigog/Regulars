class_name GameCamera
extends RefCounted
## The camera follows the chefs while they play: it zooms in as far as it can
## while every chef, and the floor a few cells round each, stays on screen, and
## out (to a limit) as they spread apart. Between days, and in a held demo
## close-up, it sits on the fitted frame (`Game._frame`) instead.

const MARGIN := 2.5      # cells of floor kept on screen round each chef
const HEAD := 2.2        # how tall a chef stands, cap included, so a head is never cut off
const PAD := 1.15        # room above and below for the status bar and the prompts
const MIN_SIZE := 7.0    # closest the camera comes (vertical world units on screen)
const MAX_SIZE := 14.0   # farthest it goes: past this a big room no longer reads
const EASE := 2.5        # how quickly the camera catches up, per second

var game: Game
var follow := true   # false holds the fitted frame (demos set a close-up by hand)
## The camera's screen axes in the world: right and up. The camera never turns,
## so these are fixed.
var _right: Vector3
var _up: Vector3
var _fwd: Vector3


func _init(game_: Game) -> void:
	game = game_
	var b := Basis.looking_at(-Game.CAM_OFFSET)
	_right = b.x
	_up = b.y
	_fwd = -b.z


## Moves the camera a step toward where it wants to be.
func update(delta: float) -> void:
	var want := target()
	var k := 1.0 - exp(-EASE * delta)
	game.cam.size = lerpf(game.cam.size, want[1], k)
	game.cam.position = game.cam.position.lerp(want[0] + Game.CAM_OFFSET, k)
	game.audio.update_lens()


## Where the camera wants to be now: [focus on the ground, size].
func target() -> Array:
	var f: Array = game._frame
	var playing := game.phase in [Game.Phase.SERVICE, Game.Phase.BUILD]
	if not playing:
		return [f[0], f[1]]
	if not follow or game.chefs.is_empty():
		return [f[2], f[3]] if game.phase == Game.Phase.SERVICE else [f[0], f[1]]
	return fit(chef_points(), _aspect(), f[0], f[1])


## The points that must be seen round each chef: the floor MARGIN cells out on
## every side, and the top of their head.
func chef_points() -> Array[Vector3]:
	var pts: Array[Vector3] = []
	for ch in game.chefs:
		var p := Vector3(ch.position.x, 0.0, ch.position.z)
		for dx in [-MARGIN, MARGIN]:
			for dz in [-MARGIN, MARGIN]:
				pts.append(p + Vector3(dx, 0.0, dz))
		pts.append(p + Vector3(0.0, HEAD, 0.0))
	return pts


## The smallest frame [focus, size] that shows every point, kept between
## MIN_SIZE and MAX_SIZE, and panned no further than the wide frame (`wide_focus`,
## `wide_size`) reaches, so a close-up never drifts out over empty paper.
func fit(pts: Array[Vector3], aspect: float, wide_focus: Vector3, wide_size: float) -> Array:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in pts:
		var s := _screen(p)
		lo = Vector2(minf(lo.x, s.x), minf(lo.y, s.y))
		hi = Vector2(maxf(hi.x, s.x), maxf(hi.y, s.y))
	var span := hi - lo
	var size := clampf(maxf(span.y, span.x / aspect) * PAD, MIN_SIZE, MAX_SIZE)
	var c := (lo + hi) / 2.0
	# Keep inside the wide view where the close view is the smaller of the two.
	var w := _screen(wide_focus)
	var room := Vector2(wide_size * aspect, wide_size) / 2.0
	var half := Vector2(size * aspect, size) / 2.0
	for i in 2:
		var slack := room[i] - half[i]
		c[i] = clampf(c[i], w[i] - slack, w[i] + slack) if slack > 0.0 else w[i]
	return [_ground(c), size]


## A world point's place on the screen plane, in world units.
func _screen(p: Vector3) -> Vector2:
	return Vector2(p.dot(_right), p.dot(_up))


## The point on the ground (y = 0) that sits at screen place `s`.
func _ground(s: Vector2) -> Vector3:
	var p := _right * s.x + _up * s.y
	return p - _fwd * (p.y / _fwd.y)


func _aspect() -> float:
	var r := game.get_viewport().get_visible_rect().size
	return r.x / r.y if r.y > 0.0 else 1.6

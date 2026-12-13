class_name Player
extends Node3D
## The chef you control directly. WASD to move; main.gd handles interaction.

const SPEED := 4.4
const RADIUS := 0.28
const REACH := 1.3   # how far from a station's centre (or a seated guest) the chef can use it
const GROSS_ITEMS: Array[String] = ["dirty_dishes", "rubbish_bag"]   # and anything burnt
const HANDS := 2      # plates or cups carried in the hands
const ON_TRAY := 4    # plates or cups carried on a tray
const REACH_LEAN := deg_to_rad(-9.0)   # tips back while Reach is held; positive x is the forward run lean

var game
var held := ""
var held_quality := 1.0
var held_marinated := false   # the held piece came from a Marinated box
## Plates, cups and loose stacks in hand: held is "dishes" (clean, with or without food)
## or "dirty_dishes" (eaten off) while there are any; "tray" for an empty tray in hand.
var dishes: Array[Dish] = []
var on_tray := false              # they are carried on a tray, which takes ON_TRAY
var bill: Bill                    # the printed bill in hand, when held is "bill" (PRD 11)
var give_t := 0.0                 # seconds E has been held handing the bill over
var give_at: Node3D               # the table (or the till) it is being handed over at
var demo_giving := -1.0           # demos: the hand-over bar frozen this full (-1: off)
var _give_bar: Node3D
var facing := Vector2i(0, 1)      # nearest grid direction to `aim`
const SNAP_HOLD := 5.0   # degrees past a slice edge before the heading changes
var aim := Vector3(0, 0, 1)       # the way the chef is really looking (any of 8 ways)
var _velocity := Vector3.ZERO
var _held_node: Node3D
var _held_size := 1.0   # the carried item's pop factor, 0.4 to 1.0
const HELD_TILT := 25.0   # degrees a carried item tips its top to the front of the chef
var _held_fit := 1.0    # the carried item's scale (BuildFood.item_fit); dish groups carry their own
var _body: Peg
var _stride := 0.0
var boost_speed := 1.0   # times SPEED: a prep minigame's burst (1.5) or penalty (0.5)
var boost_left := 0.0    # seconds of it left
var _boost_fx: Node3D    # speed lines and a star, or a sweat drop
var _boost_age := 0.0
## What belongs to this chef's player rather than to the game (PRD 4): the build
## hand and its drag, where they aim, and the marks drawn for them in the room.
var trim := 0                     # which PLAYER_TRIM colour the chef wears
var hand := {}                    # build phase: the piece or tool in hand ({} for none)
var strip_pick := 0               # the lifted piece's strip: which choice Z and X are on
var drag := {}                    # a mouse drag with a build tool: {"from": Vector3, "remove": bool}
var aim_mouse := false            # build phase: the mouse, not the chef, says where things go
var aiming := false               # Shift (a trigger, the touch Aim button) held: standing still, turning
var mouse_point := Vector3.INF
var paint_wait := false   # a floor tool was taken while Use was held: no paving until it is let go
var last_paint := Vector3i(-999, -999, -1)   # the spot Use last built on while held
var demo_hover := Vector3.INF     # demos and tests: where the hand is held
var ghost: Node3D                 # the piece in hand, held over its spot
var ghost_key := ""
var tool_ghost: Node3D            # a build tool's tiles or bars
var tool_key := ""
var no_mark: Node3D               # the cross where the piece in hand cannot go
var range_marks: Node3D           # floor marks for the reach of the piece being carried
var range_key := ""
var cursor: Node3D                # the frame on the station this chef would use
var cursor_key := ""
var aim_mark: Node3D             # the faint mark where Aim or Reach points


func setup(game_, start: Vector2i, trim_ := 0) -> void:
	game = game_
	position = Grid.center(start)
	set_trim(trim_)


## Dresses the chef in a player's trim colour (a new body; what is carried stays).
func set_trim(t: int) -> void:
	trim = t
	var rig: Node3D = _body.get_parent() if _body else null
	_body = Peg.chef(t)
	if rig:
		var at := get_children().find(rig)
		_held_node = null   # it goes with the old body
		rig.queue_free()
		remove_child(rig)
		var fresh := Peg.rigged(_body)
		add_child(fresh)
		move_child(fresh, at)
		if held != "":
			set_held(held, held_quality, dishes, on_tray, held_marinated)
	else:
		add_child(Peg.rigged(_body))


## What is in hand. For "dishes" and "dirty_dishes", `dishes_` are the dishes and
## `tray_` whether they ride on a tray ("tray" alone is an empty tray). Anything else
## empties the hands of dishes and tray.
func set_held(kind: String, quality := 1.0, dishes_: Array = [], tray_ := false, marinated := false) -> void:
	if kind in ["dishes", "dirty_dishes"] and dishes_.is_empty():
		kind = "tray" if tray_ else ""
	held = kind
	held_quality = quality
	held_marinated = marinated and kind != ""
	var ds: Array[Dish] = []
	if kind in ["dishes", "dirty_dishes"]:
		ds.assign(dishes_)
	dishes = ds
	on_tray = tray_ and kind in ["dishes", "dirty_dishes", "tray"]
	if kind != "bill":
		bill = null
		stop_giving()
	if _held_node:
		_held_node.queue_free()
		_held_node = null
	_body.pose = "carry" if kind != "" else "idle"
	if kind != "":
		_held_node = BuildFood.carried(dishes, on_tray) if kind in ["dishes", "dirty_dishes", "tray"] else BuildFood.item(kind, quality, "", held_marinated)
		# On both mittens (0.17 either side); a hand tool is gripped in the right one.
		var in_right_hand := kind.begins_with("tool:") and not kind in BuildFood.MOPS
		_held_node.position = Vector3(0.17 if in_right_hand else 0.0, 0.42, 0.34)
		_body.add_child(_held_node)
		_held_fit = 1.0 if kind in ["dishes", "dirty_dishes", "tray"] else BuildFood.item_fit(kind)   # carried dishes are scaled one by one
		_held_size = 0.4
		_held_node.create_tween().tween_property(self, "_held_size", 1.0, 0.18) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Handing a bill over (PRD 11): the fill bar over `at` (a table or the till), `share`
## of the way full.
func show_giving(at: Node3D, share: float) -> void:
	show_hold(at.global_position, share, "bill")


## The one fill bar every held action shows (review, item 11): handing a bill, holding E
## to move a piece, helping someone up. Over `at`, `share` full, `icon` at its left end.
var _bar_icon := ""
func show_hold(at: Vector3, share: float, icon := "bill") -> void:
	if _give_bar != null and _bar_icon != icon:
		_give_bar.queue_free()
		_give_bar = null
	if _give_bar == null:
		_give_bar = hold_bar(icon)
		_bar_icon = icon
		add_child(_give_bar)
	_give_bar.visible = true
	_give_bar.global_position = at + Vector3(0, 2.05, 0)
	set_hold(_give_bar, share)


## A hold bar: wider and taller than a patience bar, with an icon at its left end, so the
## two never read as one another. Top level, facing the camera; fill it with set_hold.
static func hold_bar(icon: String) -> Node3D:
	var bar := Node3D.new()
	bar.top_level = true
	bar.basis = Build.CAM_BASIS
	Build.flat(bar, Icons.rect(0, 0, 1.0, 0.24), Build.TRIM)
	Build.flat(bar, Icons.rect(0, 0, 0.92, 0.15), "#6b5647", 0.003)
	var fill := Build.flat(bar, Icons.rect(0, 0, 0.92, 0.15), Build.GOOD, 0.006)
	fill.name = "fill"
	var mark := Node3D.new()
	mark.position = Vector3(-0.62, 0, 0.009)
	bar.add_child(mark)
	var layers := Icons.icon(icon)
	for i in layers.size():
		Build.flat(mark, Icons._moved([layers[i]], Vector2.ZERO, 0.2)[0][0], layers[i][1], i * 0.002)
	Build.on_top(bar, 0.0)
	return bar


static func set_hold(bar: Node3D, share: float) -> void:
	var fill: Node3D = bar.get_node("fill")
	var k := clampf(share, 0.001, 1.0)
	fill.scale.x = k
	fill.position.x = (k - 1.0) * 0.46


func stop_giving() -> void:
	give_t = 0.0
	give_at = null
	if _give_bar != null:
		_give_bar.visible = false


## A prep minigame's reward ("burst") or penalty ("penalty"): faster or slower for
## a moment, shown on the chef by shape and motion (speed lines and a spinning star;
## a sweat drop and a wobble), not only colour.
func boost(kind: String) -> void:
	boost_speed = Prep.BURST_SPEED if kind == "burst" else Prep.PENALTY_SPEED
	boost_left = Prep.BOOST_TIME
	_boost_age = 0.0
	if _boost_fx:
		_boost_fx.queue_free()
	_boost_fx = Node3D.new()
	_boost_fx.basis = Build.CAM_BASIS
	add_child(_boost_fx)
	if kind == "burst":
		var star := Node3D.new()
		star.name = "star"
		star.position = Vector3(0.0, 1.95, 0.0)
		_boost_fx.add_child(star)
		Build.flat(star, Build.star_pts(0.13, 5, 0.48), Build.TRIM)
		Build.flat(star, Build.star_pts(0.095, 5, 0.48), "#f2b632", 0.004)
		var lines := Node3D.new()
		lines.name = "lines"
		_boost_fx.add_child(lines)
		for k in 3:
			Build.flat(lines, Icons.rect(0.0, 0.55 + k * 0.22, 0.34 - k * 0.06, 0.05), Build.PAPER, 0.002 * k)
	else:
		var drop := Node3D.new()
		drop.name = "drop"
		drop.position = Vector3(0.3, 1.6, 0.0)
		_boost_fx.add_child(drop)
		var pts := Build.disc_pts(0.07, Vector2.ZERO, 14)
		Build.flat(drop, pts, Build.TRIM)
		Build.flat(drop, PackedVector2Array([Vector2(-0.06, 0.03), Vector2(0.06, 0.03), Vector2(0, 0.15)]), Build.TRIM)
		Build.flat(drop, Build.disc_pts(0.05, Vector2.ZERO, 14), "#8fc6e8", 0.004)
		Build.flat(drop, PackedVector2Array([Vector2(-0.042, 0.02), Vector2(0.042, 0.02), Vector2(0, 0.12)]), "#8fc6e8", 0.004)
	Build.on_top(_boost_fx)


## Ends a burst or penalty at once: back to normal speed, upright, effects gone.
func end_boost() -> void:
	boost_left = 0.0
	boost_speed = 1.0
	_body.rotation.z = 0.0
	if _boost_fx:
		_boost_fx.queue_free()
		_boost_fx = null


## Runs down a burst or penalty. Called every step of service.
func tick(delta: float) -> void:
	if boost_left <= 0.0:
		return
	boost_left -= delta
	_boost_age += delta
	if boost_left <= 0.0:
		end_boost()
		return
	if _boost_fx == null:
		return
	if boost_speed > 1.0:
		_boost_fx.get_node("star").rotation.z = _boost_age * 6.0
		# The lines trail behind: to the side of the screen the chef is running from.
		var lines: Node3D = _boost_fx.get_node("lines")
		var side := -signf(aim.dot(Vector3(1, 0, -1)))
		lines.position.x = (0.42 if side >= 0.0 else -0.42)
	else:
		_body.rotation.z = sin(_boost_age * 22.0) * 0.12   # the wobble
		_boost_fx.get_node("drop").position.y = 1.6 - fmod(_boost_age * 0.3, 0.12)


func speed() -> float:
	return SPEED * boost_speed * game.seating.floor_speed(position) * CleanKit.walk_factor(self)   # a scrubber is slow (PRD 9.5)


## A quick squash and stretch whenever the chef does something.
func punch() -> void:
	_body.scale = Vector3(1.15, 0.85, 1.15)
	_body.create_tween().tween_property(_body, "scale", Vector3.ONE, 0.25) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Arms out while a piece of furniture is being carried in the build phase.
func carry(on: bool) -> void:
	if held == "":
		_body.pose = "carry" if on else "idle"


## How many plates or cups the hands take now: more on a tray.
func capacity() -> int:
	return ON_TRAY if on_tray else HANDS


## Room for one more dish of this kind (clean or dirty) in hand.
func has_room(dirty := false) -> bool:
	if held == "" or (held == "tray" and on_tray):
		return true
	return held == ("dirty_dishes" if dirty else "dishes") and dishes.size() < capacity()


## Adds a dish to the hands (see `has_room`).
func take_dish(d: Dish) -> void:
	var ds: Array = dishes.duplicate()
	ds.append(d)
	set_held("dirty_dishes" if d.dirty else "dishes", 1.0, ds, on_tray)


## Takes a dish out of the hands, keeping the rest (and the tray).
func drop_dish(d: Dish) -> void:
	var ds: Array = dishes.duplicate()
	ds.erase(d)
	set_held(held, 1.0, ds, on_tray)


## Redraws what is held after a dish in hand changed.
func show_held() -> void:
	set_held(held, held_quality, dishes, on_tray, held_marinated)


func carrying_something_gross() -> bool:
	return GROSS_ITEMS.has(held) or held.begins_with("burnt:")


## Carrying dirty dishes is ordinary service: mild clutter, not rubbish.
func carrying_dirty_dishes() -> bool:
	return held == "dirty_dishes"


func cell() -> Vector2i:
	return Grid.to_cell(position)


## The cell the chef would use right now. While Aim is held, exactly the one of the 8
## cells around the chef that they face (see `aimed_cell`). Otherwise chosen by nearness:
## any station within REACH that has something to do, the closest winning, with a small
## nudge toward the one the chef faces. A table also counts as near when one of its
## seated guests is, so walking up to the guest is enough to serve them. With nothing
## useful in reach, the cell straight ahead.
func target_cell() -> Vector2i:
	if aiming:
		return aimed_cell()
	var here := cell()
	var best := here + facing
	var best_score := -INF
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			var n := here + Vector2i(dx, dy)
			var st: Station = game.world.station_at(n, self)   # reaching: only the wall pieces. A piece hung over bare floor too (PRD 8.5)
			if st == null:
				continue
			if not game.grid.reach_open(here, n):
				continue   # a wall or partition is in the way
			var to := Grid.center(n) - position
			to.y = 0.0
			var dist := to.length()
			for s in st.seats:
				if game.seat_taken.has(s):
					dist = minf(dist, (Grid.center(s) - position).length())
			var action: String = game.cooking.prompt_for(st, self)
			if dist > REACH or action == "":
				continue
			var score := -dist + 0.4 * to.normalized().dot(aim)
			if action.begins_with("Serve"):
				score += 0.5   # a waiting guest beats a counter to put the plate on
			if score > best_score:
				best_score = score
				best = n
	return best


## The neighbour cell the chef faces, diagonals included: the cell they stand on plus
## `aim_dir(aim)`, never one further and never by distance, so where in their own cell
## they stand does not matter. Facing a seated guest's chair points at that guest's
## table. A piece behind a wall or partition is never aimed at; the cell itself still is.
func aimed_cell() -> Vector2i:
	var here := cell()
	var n := here + aim_dir(aim)
	if game.seat_taken.has(n):
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				var t := n + Vector2i(dx, dy)
				var st: Station = game.world.station_at(t, self)
				if st != null and st.seats.has(n):
					return t
	if game.world.station_at(n, self) != null and not game.grid.reach_open(here, n):
		return here
	return n


## The grid direction, diagonals included, nearest a look direction: each of the 8 ways
## takes a 45 degree slice. On screen, W alone faces the cell straight up.
static func aim_dir(dir: Vector3) -> Vector2i:
	var s := sin(PI / 8.0)
	return Vector2i(signi(roundi(dir.x)) if absf(dir.x) > s else 0, signi(roundi(dir.z)) if absf(dir.z) > s else 0)


## `dir` snapped to the nearest of the 8 grid ways. The way already faced is kept until
## `dir` is SNAP_HOLD past its slice, so a stick on a boundary does not flicker.
func _snapped_aim(dir: Vector3) -> Vector3:
	var held := aim_dir(aim)
	var held_v := Vector3(held.x, 0, held.y).normalized()
	if held != Vector2i.ZERO and aim.dot(held_v) > 0.999 and dir.dot(held_v) > cos(deg_to_rad(22.5 + SNAP_HOLD)):
		return held_v
	var d := aim_dir(dir)
	return Vector3(d.x, 0, d.y).normalized()


## Turns the chef to look along a grid direction (used by tests and demos).
func look(dir: Vector2i) -> void:
	facing = dir
	aim = Vector3(dir.x, 0, dir.y).normalized()


func _can_stand(from: Vector3, to: Vector3) -> bool:
	var g: Grid = game.grid
	var c := Grid.to_cell(to)
	var c0 := Grid.to_cell(from)
	if g.chef_blocked(c):
		return false
	if c != c0 and (absi(c.x - c0.x) + absi(c.y - c0.y) != 1 or not g.edge_open(c0, c)):
		return false
	for d in Grid.DIRS:
		var n := Grid.to_cell(to + Vector3(d.x, 0, d.y) * RADIUS)
		if n != c and (g.chef_blocked(n) or not g.edge_open(c, n)):
			return false
	return true


## True when the chef overlaps something solid: a piece put down right beside
## them, or on top of them. From there every step would be refused.
func stuck() -> bool:
	return not _can_stand(position, position)


## Where a stuck chef should go: the middle of their own cell if it is clear
## (that is always a legal spot), or else of the nearest clear cell.
func _way_out() -> Vector3:
	var here := cell()
	var best := here
	var best_d := INF
	for dx in range(-3, 4):
		for dy in range(-3, 4):
			var c := here + Vector2i(dx, dy)
			var d := (Grid.center(c) - position).length()
			if d < best_d and not game.grid.chef_blocked(c):
				best_d = d
				best = c
	return Grid.center(best)


## Slipped on the floor (9.3): down on the cell until helped or after GET_UP_ALONE_CHEF.
func fall() -> void:
	_velocity = Vector3.ZERO
	_body.create_tween().tween_property(_body, "rotation:x", Guest.DOWN_TILT, 0.22) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_body.position.y = Guest.DOWN_LIFT
	_body.set_face("dazed")


func rise() -> void:
	_body.position.y = 0.0
	_body.set_face("neutral")
	_body.create_tween().tween_property(_body, "rotation:x", 0.0, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Turns the chef towards a cell (helping someone up there).
func look_at_cell(c: Vector2i) -> void:
	var to := Grid.center(c) - position
	to.y = 0.0
	if to.length_squared() > 0.0001:
		aim = to.normalized()


## Moves by a screen-space input vector (x = right, y = up on screen). With `hold`
## (Shift, a trigger or the touch Aim button) the chef stays put and only turns; at
## night they may face a diagonal too, so every cell around them can be reached.
func move(input: Vector2, delta: float, hold := false) -> void:
	aiming = hold
	if game.floor_dirt.is_down(self):
		_velocity = Vector3.ZERO   # on the floor: no walking until up again
		return
	var lifting: Node3D = game.floor_dirt.helping(self)
	if lifting != null:   # bent over, both hands out, for the second it takes
		_velocity = Vector3.ZERO
		look_at_cell(Grid.to_cell(lifting.position))
		_body.pose = "help"
		_body.position.y = 0.0
		_body.rotation.x = lerpf(_body.rotation.x, 0.35, 1.0 - exp(-10.0 * delta))
		_body.rotation.y = lerp_angle(_body.rotation.y, atan2(aim.x, aim.z), 1.0 - exp(-18.0 * delta))
		return
	if _body.pose == "help":
		_body.pose = "carry" if held != "" else "idle"
	if stuck():   # slide out, through whatever is in the way, before anything else
		_velocity = Vector3.ZERO
		position = position.move_toward(_way_out(), SPEED * 1.2 * delta)
		return
	# The camera looks from +x/+z, so screen-up is (-1, -1) and screen-right is (1, -1).
	var dir := Vector3.ZERO
	if input != Vector2.ZERO:
		dir = (Vector3(1, 0, -1) * input.x + Vector3(-1, 0, -1) * input.y).normalized()
		aim = _snapped_aim(dir)   # turn to face the way we are going, onto one of the 8 grid ways
		if absf(dir.x) > absf(dir.z) + 0.01:
			facing = Vector2i(signi(roundi(dir.x)), 0)
		elif absf(dir.z) > absf(dir.x) + 0.01:
			facing = Vector2i(0, signi(roundi(dir.z)))
		elif facing.x != signi(roundi(dir.x)) and facing.y != signi(roundi(dir.z)):
			facing = Vector2i(signi(roundi(dir.x)), 0)
		if hold and game.phase == game.Phase.BUILD:
			facing = aim_dir(dir)
	if hold:
		dir = Vector3.ZERO
		_velocity = Vector3.ZERO   # planted: no glide
	_velocity = _velocity.lerp(dir * speed(), 1.0 - exp(-16.0 * delta))
	var step := _velocity * delta
	var next := position + Vector3(step.x, 0, 0)
	if _can_stand(position, next):
		position = next
	else:
		_velocity.x = 0.0
	next = position + Vector3(0, 0, step.z)
	if _can_stand(position, next):
		position = next
	else:
		_velocity.z = 0.0
	var pace := minf(_velocity.length() / SPEED, 1.4)
	var before := floori(_stride / PI)
	_stride += delta * 13.0 * pace
	if floori(_stride / PI) != before and pace > 0.3:
		game.audio.sfx("step", 0.15)
	_body.position.y = absf(sin(_stride)) * 0.07 * pace
	# Lean into a run (or back while reaching up), and tip whatever is carried so its top faces the camera.
	var lean := REACH_LEAN if game.card.reaching(self) else 0.3 * pace
	_body.rotation.x = lerpf(_body.rotation.x, lean, 1.0 - exp(-10.0 * delta))
	if _held_node:
		# In the body's own frame, so the item turns with the chef and never swings off the hands.
		_held_node.basis = Basis(Vector3.RIGHT, deg_to_rad(HELD_TILT)).scaled(Vector3.ONE * _held_size * _held_fit)
	_body.rotation.y = lerp_angle(_body.rotation.y, atan2(aim.x, aim.z), 1.0 - exp(-18.0 * delta))

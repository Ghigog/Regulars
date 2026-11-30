extends "res://test/helpers/game_case.gd"
## Every loose item is drawn one size, BuildFood.SPAN of a cell, wherever it sits.

const TOL := 0.08


## The on-screen horizontal span of `n` in world units: its meshes' AABBs times global scale.
func _span(n: Node3D) -> float:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var bb := mi.mesh.get_aabb()
		for i in 8:
			var p := mi.global_transform * bb.get_endpoint(i)
			lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.z))
			hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.z))
	return maxf(hi.x - lo.x, hi.y - lo.y)


func _counter() -> Station:
	var st: Station = game.world.add_station("counter", Vector2i(3, 3))
	return st


func test_a_patty_on_a_counter_spans_the_shared_size() -> void:
	var st := _counter()
	st.set_item("raw:patty")
	_step_tweens(0.4)
	assert_almost_eq(_span(st._item_node), BuildFood.SPAN, TOL)


func test_a_plated_burger_on_a_counter_spans_the_shared_size() -> void:
	var st := _counter()
	var d := Dish.make(Dish.PLATE)
	d = Dish.stack("prep:patty", 1.0, "prep:bun", 1.0)
	d.vessel = Dish.PLATE
	st.set_dish(d)
	_step_tweens(0.4)
	assert_almost_eq(_span(st._item_node), BuildFood.SPAN, TOL)


func test_a_cup_and_a_drink_on_a_counter_span_the_shared_size() -> void:
	var st := _counter()
	st.set_dish(Dish.make(Dish.CUP))
	_step_tweens(0.4)
	assert_almost_eq(_span(st._item_node), BuildFood.SPAN, TOL, "empty cup")
	var d := Dish.make(Dish.CUP)
	d.ings = ["cola"]
	d.qs = [1.0]
	st.set_dish(d)
	_step_tweens(0.4)
	assert_almost_eq(_span(st._item_node), BuildFood.SPAN, TOL, "filled drink")


func test_the_same_patty_is_the_same_size_held_and_on_a_table() -> void:
	game.player.set_held("raw:patty")
	_step_tweens(0.4)
	game.player.move(Vector2.ZERO, 0.016)
	var held := _span(game.player._held_node)
	assert_almost_eq(held, BuildFood.SPAN, TOL)
	var g: Guest = game.seating.spawn_guest(0)
	_run(12.0)
	g._set_meal("raw:patty", 1.0)
	assert_almost_eq(_span(g._meal), held, TOL)   # held is tipped 25 degrees to the camera


func test_a_sponge_is_the_same_size_on_a_counter_and_in_the_hands() -> void:
	var st := _counter()
	st.set_item("tool:sponge", 1.0)
	_step_tweens(0.4)
	game.player.set_held("tool:sponge")
	_step_tweens(0.4)
	game.player.move(Vector2.ZERO, 0.016)
	assert_almost_eq(_span(st._item_node), BuildFood.SPAN, TOL)
	assert_almost_eq(_span(game.player._held_node), _span(st._item_node), 0.15)   # tipped 25 degrees to the camera


func test_the_pop_starts_at_four_tenths_of_full_size() -> void:
	var st := _counter()
	st.set_item("raw:patty")
	var full := BuildFood.item_fit(st._item_node, "raw:patty", st._shown_look)
	assert_almost_eq(st._item_node.scale.x, 0.4 * full, 0.001)
	game.player.set_held("raw:patty")
	assert_almost_eq(game.player._held_size, 0.4, 0.001)


## The ground footprint of `n`'s meshes as a Rect2 (x, z), from their world AABBs.
func _foot(n: Node3D) -> Rect2:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var meshes := n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		meshes.append(n)
	for m: Node in meshes:
		var mi := m as MeshInstance3D
		for i in 8:
			var p := mi.global_transform * mi.mesh.get_aabb().get_endpoint(i)
			lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.z))
			hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.z))
	return Rect2(lo, hi - lo)


func _plates(n: int) -> Array:
	var out := []
	for i in n:
		out.append(Dish.make(Dish.PLATE))
	return out


func test_two_carried_dishes_overlap_by_less_than_a_third_of_their_width() -> void:
	var c := BuildFood.carried(_plates(2), false)
	add_child_autofree(c)
	var a := _foot(c.get_child(0))
	var b := _foot(c.get_child(1))
	var overlap := a.intersection(b)
	assert_gt(overlap.size.x, 0.0, "slightly overlapped")
	assert_lt(overlap.size.x, a.size.x / 3.0)


func test_a_tray_of_four_keeps_every_dish_on_the_board() -> void:
	var c := BuildFood.carried(_plates(4), true)
	add_child_autofree(c)
	var board := _foot(c.get_child(0))   # the board: its plank and four rim pieces come first
	for i in range(1, 5):
		board = board.merge(_foot(c.get_child(i)))
	for i in range(c.get_child_count() - 4, c.get_child_count()):
		var f := _foot(c.get_child(i))
		assert_true(board.grow(0.01).encloses(f), "dish %d inside the board %s" % [i, board])


func test_two_guests_at_one_table_keep_their_settings_apart_and_on_the_table() -> void:
	var t := Tray.new()
	t.assign(-1, [{"course": "main", "ingredients": ["patty", "bun"]}, {"course": "side", "ingredients": ["potato"]}, {"course": "drink", "ingredients": ["cola"]}])
	for l in t.lines:
		for k in l.have.size():
			l.have[k] = 1.0
	# Two guests face each other across a table tile centred on the origin, 1 cell from it.
	var feet := []
	for facing in [0.0, PI]:
		var root := Node3D.new()
		add_child_autofree(root)
		root.rotation.y = facing
		var m := BuildFood.meal(t)
		m.position = Vector3(0, 0, -1.0 + 0.5)   # the tile edge by the chair, as Guest._set_meal puts it
		root.add_child(m)
		var f := _foot(m)
		assert_true(Rect2(-0.5, -0.5, 1.0, 1.0).encloses(f), "setting on the table tile")
		feet.append(f)
	assert_false(feet[0].intersects(feet[1]), "settings do not meet")

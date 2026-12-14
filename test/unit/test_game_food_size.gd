extends "res://test/helpers/game_case.gd"
## Every loose item is drawn at BuildFood.ITEM_SCALE, so a plate is PLATE_WIDTH (0.5) of a cell wherever it sits
## and nothing rescales when it is plated or picked up.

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
	return game.world.add_station("counter", Vector2i(3, 3))


func _plated(top: String) -> Dish:
	var d := Dish.stack("prep:patty", 1.0, "prep:bun", 1.0) if top == "burger" else Dish.make(Dish.PLATE)
	d.vessel = Dish.PLATE
	return d


func test_a_plate_is_plate_width_on_a_counter_in_hands_and_on_a_table() -> void:
	var st := _counter()
	st.set_dish(Dish.make(Dish.PLATE))
	_step_tweens(0.4)
	assert_almost_eq(_span(st._item_node), BuildFood.PLATE_WIDTH, 0.01, "counter")
	var held := BuildFood.carried([Dish.make(Dish.PLATE)], false)
	add_child_autofree(held)
	assert_almost_eq(_span(held.get_child(0)), BuildFood.PLATE_WIDTH, 0.01 * 2.0 + 0.04, "hands (tipped)")
	var t := Tray.new()
	t.assign(-1, [{"course": "main", "ingredients": ["patty", "bun"]}])
	t.lines[0].have[0] = 1.0
	t.lines[0].have[1] = 1.0
	var m := BuildFood.meal(t)
	add_child_autofree(m)
	var plate: Node3D = m.get_child(0)
	var plate_mesh := plate.get_child(0) as MeshInstance3D
	var bb := plate_mesh.mesh.get_aabb()
	assert_almost_eq(bb.size.x * plate_mesh.global_transform.basis.get_scale().x, BuildFood.MEAL_SPOTS.main[1], 0.01, "table")


func test_a_loose_patty_matches_the_patty_on_a_plate() -> void:
	var st := _counter()
	st.set_item("prep:patty")
	_step_tweens(0.4)
	var loose := _span(st._item_node)
	var on_plate := _counter()
	var d := Dish.stack("prep:patty", 1.0, "prep:bun", 1.0)
	d.vessel = Dish.PLATE
	assert_gt(loose, 0.2)
	assert_almost_eq(st._item_node.scale.x, BuildFood.ITEM_SCALE, 0.001)
	on_plate.set_dish(d)
	_step_tweens(0.4)
	assert_almost_eq(on_plate._item_node.scale.x, st._item_node.scale.x, 0.001, "no rescale when plated")


func test_a_cup_is_small_next_to_the_chef() -> void:
	game.player.set_held("dishes", 1.0, [Dish.make(Dish.CUP)])
	_step_tweens(0.4)
	game.player.move(Vector2.ZERO, 0.016)
	var cup: Node3D = game.player._held_node.get_child(0)
	var box := AABB()
	var first := true
	for m: Node in cup.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var b := mi.global_transform * mi.mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	assert_lt(box.size.x, 0.3, "narrower than the chest")
	assert_lt(box.size.y, 0.5, "well under the chef's height")


func test_every_hand_tool_fits_the_chefs_shoulders() -> void:
	for kind in ["tool:sponge", "tool:scourer", "tool:grease_scraper", "tool:spill_kit", "bill", "raw:patty"]:
		game.player.set_held(kind)
		_step_tweens(0.4)
		game.player.move(Vector2.ZERO, 0.016)
		var b := AABB()
		var first := true
		for m: Node in game.player._held_node.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			var mb := mi.global_transform * mi.mesh.get_aabb()
			b = mb if first else b.merge(mb)
			first = false
		assert_lt(b.size.x, 0.58, kind + " fits across the shoulders")


func test_a_held_item_turns_with_the_chef_and_stays_level_whatever_way_they_face() -> void:
	game.player.set_held("tool:sponge")
	_step_tweens(0.4)
	for dir in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
		for i in 60:
			game.player.move(dir, 0.016)   # running, so the body leans forward
		var body: Basis = game.player._body.global_basis.orthonormalized()
		var held: Basis = game.player._held_node.global_basis.orthonormalized()
		assert_almost_eq(held.y.dot(Vector3.UP), 1.0, 0.001, "level while running %s" % dir)
		var facing := Vector3(body.z.x, 0, body.z.z).normalized()
		assert_almost_eq(Vector3(held.z.x, 0, held.z.z).normalized().dot(facing), 1.0, 0.001, "faces with the chef %s" % dir)


func test_the_pop_starts_at_four_tenths_of_full_size() -> void:
	var st := _counter()
	st.set_item("raw:patty")
	var full := BuildFood.item_fit("raw:patty")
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


func test_two_carried_plates_sit_one_over_each_mitten() -> void:
	var c := BuildFood.carried(_plates(2), false)
	assert_almost_eq(c.get_child(1).position.x - c.get_child(0).position.x, 0.34, 0.001)
	c.free()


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


## --- the red wear pip sits on its tool, not in the air ahead of the chef ---

func _aabb_of(n: Node, skip_pip: bool) -> AABB:
	var b := AABB()
	var first := true
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		var in_pip := false
		var up: Node = m
		while up != n and up != null:
			if up.name == "WearPip":
				in_pip = true
			up = up.get_parent()
		if in_pip != skip_pip:
			continue
		var mi := m as MeshInstance3D
		var mb := mi.global_transform * mi.mesh.get_aabb()
		b = mb if first else b.merge(mb)
		first = false
	return b


func _assert_pip_on_hand_tool(root: Node, what: String) -> void:
	var pip := _aabb_of(root, true)
	var tool := _aabb_of(root, false)
	assert_gt(pip.size.x, 0.0, what + " shows a pip")
	assert_lt(pip.position.x, tool.end.x, what + " pip overlaps the tool in x")
	assert_gt(pip.end.x, tool.position.x, what + " pip overlaps the tool in x")
	assert_lt(pip.position.z, tool.end.z, what + " pip overlaps the tool in z")
	assert_gt(pip.end.z, tool.position.z, what + " pip overlaps the tool in z")
	assert_lt(pip.position.y, tool.end.y + 0.02, what + " pip sits no more than a small gap above the top")


func test_a_dirty_sponge_in_hand_wears_its_pip_on_top() -> void:
	game.player.set_held("tool:sponge", 0.0)
	_step_tweens(0.4)
	game.player.move(Vector2.ZERO, 0.016)
	_assert_pip_on_hand_tool(game.player._held_node, "held sponge")
	game.player.set_held("tool:sponge", 1.0)
	assert_null(game.player._held_node.find_child("WearPip", true, false), "a clean sponge has no pip")


func test_a_dirty_sponge_on_a_counter_wears_its_pip_on_top() -> void:
	var st := _counter()
	st.set_item("tool:sponge", 0.0)
	_assert_pip_on_hand_tool(st._item_node, "counter sponge")


func test_a_dirty_mop_wears_its_pip_on_the_mop() -> void:
	game.player.set_held("tool:mop", 0.0)
	_step_tweens(0.4)
	game.player.move(Vector2.ZERO, 0.016)
	var root: Node = game.player._held_node
	var pip := _aabb_of(root, true)
	var mop := _aabb_of(root, false)
	assert_gt(pip.size.x, 0.0, "a pip shows")
	assert_true(pip.grow(0.01).intersects(mop), "the pip touches the mop")
	assert_lt(pip.get_center().y, mop.position.y + mop.size.y * 0.3, "low on the mop, at the head")

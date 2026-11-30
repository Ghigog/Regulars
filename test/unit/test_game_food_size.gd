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

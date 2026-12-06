extends "res://test/helpers/kitchen_case.gd"
## A chilled box can be set down out of the fridge in the build phase; the door will not
## open until it is back in one.

const A := Vector2i(2, 5)   # a fridge holding the cheese box
const B := Vector2i(4, 5)   # a bare counter
const F := Vector2i(6, 6)   # bare floor
const OUT := "Cheese is out of the fridge. Put it back in a fridge before opening."


func _fridge_with_cheese() -> void:
	_game()
	var st = game.world.add_station("counter", A, 1, 0)
	st.set_base("fridge")
	game.kitchen.set_cell(A, "fridge")
	game.kitchen.store(A, "box_cheese")
	game.world._show_boxes(A)
	game.player.position = _at(2, 6)


func _lift_cheese() -> void:
	assert_true(game.placing.pick_up(_at(A.x, A.y)))   # the box comes off first
	assert_eq(game.player.hand.id, "box_cheese")


func _floor(cell: Vector2i) -> void:
	assert_true(game.placing.place(Vector3i(cell.x, cell.y, 0)), "set down on the floor")


func test_a_box_set_on_the_floor_stays_while_its_fridge_moves_and_comes_back_up():
	_fridge_with_cheese()
	_lift_cheese()
	_floor(F)
	assert_eq(game.kitchen.floor_boxes[F], "box_cheese")
	assert_true(game.world.floor_crates.has(F), "drawn as a crate")
	assert_eq(game.kitchen.stocked().has("box_cheese"), false)
	assert_true(game.placing.pick_up(_at(A.x, A.y)), "the empty fridge lifts")
	assert_true(game.placing.can_place(Vector3i(8, 6, 0)), "no needs-a-fridge refusal")
	assert_true(game.placing.place(Vector3i(8, 6, 0)))
	assert_true(game.world.floor_crates.has(F), "the crate stays put")
	game.player.position = _at(6, 7)
	assert_true(game.placing.pick_up(_at(F.x, F.y)))
	assert_eq(game.player.hand.id, "box_cheese")
	assert_false(game.kitchen.floor_boxes.has(F))
	assert_false(game.world.floor_crates.has(F))


func test_hover_words_and_a_plain_counter_slot():
	_fridge_with_cheese()
	game.world.add_station("counter", B, 1, 0)
	game.kitchen.set_cell(B, "counter")
	_lift_cheese()
	game.player.demo_hover = _at(B.x, B.y)
	assert_eq(game.room_edit.build_action(), "Put down (out of the fridge)")
	game.player.demo_hover = _at(A.x, A.y)
	assert_eq(game.room_edit.build_action(), "Put in")
	game.player.demo_hover = _at(F.x, F.y)
	assert_eq(game.room_edit.build_action(), "Put down (out of the fridge)")
	assert_true(game.placing.place(Vector3i(B.x, B.y, 0)))
	assert_true(game.kitchen.stock(B).has("box_cheese"))
	assert_false(game.kitchen.floor_boxes.has(B))


func test_the_door_stays_shut_until_the_box_is_back_in_a_fridge():
	_fridge_with_cheese()
	assert_eq(game.menu_stock.open_block(), "")
	_lift_cheese()
	_floor(F)
	assert_eq(game.menu_stock.open_block(), OUT)
	game.player.position = _at(6, 7)
	game.placing.pick_up(_at(F.x, F.y))
	assert_true(game.placing.place(Vector3i(A.x, A.y, 0)))
	assert_eq(game.menu_stock.open_block(), "")


func test_undo_puts_the_box_back_in_its_slot():
	_fridge_with_cheese()
	_lift_cheese()
	_floor(F)
	assert_true(game.undo.undo(game.player))
	assert_false(game.kitchen.floor_boxes.has(F))
	assert_true(game.kitchen.stock(A).has("box_cheese"))


func test_a_floor_box_blocks_a_piece_but_not_the_walk():
	_fridge_with_cheese()
	_lift_cheese()
	_floor(F)
	game.placing.pick_up(_at(A.x, A.y))
	assert_ne(game.placing.place_refusal(Vector3i(F.x, F.y, 0)), "", "a piece does not stand on a crate")


func _danger_lined(n: Node) -> bool:
	if n == null:
		return false
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).material_override as ShaderMaterial
		if m and m.next_pass and (m.next_pass as ShaderMaterial).get_shader_parameter("line_color") == Color(Build.DANGER):
			return true
	return false


func test_a_chilled_box_out_of_the_cold_is_drawn_with_red_ink_until_it_is_back():
	_fridge_with_cheese()
	game.world.add_station("counter", B, 1, 0)
	game.kitchen.set_cell(B, "counter")
	_lift_cheese()
	_floor(F)
	assert_true(_danger_lined(game.world.floor_crates[F]), "red on the floor")
	assert_true(game.placing.pick_up(_at(F.x, F.y)))
	assert_true(game.placing.place(Vector3i(B.x, B.y, 0)))
	assert_false(game.world.floor_crates.has(F))
	assert_true(_danger_lined(game.stations[B]._crates), "red on a bare counter")
	assert_true(game.placing.pick_up(_at(B.x, B.y)))
	assert_true(game.placing.place(Vector3i(A.x, A.y, 0)))
	assert_true(game.stations[B]._crates == null or not _danger_lined(game.stations[B]._crates))
	assert_eq(game.kitchen.out_of_cold(), [], "the door would open")
	assert_false(_danger_lined(game.stations[A]._crates), "a fridge shows a tag, no crate")


func test_a_plain_box_on_a_counter_keeps_its_normal_ink():
	_fridge_with_cheese()
	game.world.add_station("counter", B, 1, 0)
	game.kitchen.set_cell(B, "counter")
	assert_true(game.kitchen.store(B, "box_bun", true))
	game.world._show_boxes(B)
	assert_not_null(game.stations[B]._crates)
	assert_false(_danger_lined(game.stations[B]._crates))


## Whether a tag card under `n` has a DANGER rim (a flat red layer, not the ink line).
func _red_rim(n: Node) -> bool:
	if n == null:
		return false
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).material_override as StandardMaterial3D
		if m and m.albedo_color == Color(Build.DANGER):
			return true
	return false


func test_a_tag_card_gets_a_red_rim_for_a_chilled_box_in_a_cabinet():
	_fridge_with_cheese()
	var cell := Vector2i(-99, -99)
	for c: Vector2i in game.kitchen.wall_cells:
		if not game.stations.has(c) and not game.highs.has(c) and game.kitchen.can_hang(c, "cabinet"):
			cell = c
			break
	assert_ne(cell, Vector2i(-99, -99), "a free wall cell")
	game.world.add_high("cabinet", cell)
	assert_true(game.kitchen.store(cell, "box_cheese", true), "set in a plain cabinet slot")
	assert_eq(game.kitchen.out_of_cold_at(cell), ["box_cheese"] as Array[String])
	game.world._show_boxes(cell)
	var cab: Station = game.highs[cell]
	assert_false(cab.stocks_inside(), "a cabinet shows a tag")
	assert_not_null(cab.get_node_or_null("box_tags"))
	assert_true(_red_rim(cab._tags), "red rim on the tag card")
	assert_false(_danger_lined(game.stations[A].get_node("crates")), "a cold fridge's box keeps its ink")


func test_a_crate_is_red_lined_for_ice_cream_in_a_plain_fridge():
	_fridge_with_cheese()
	game.kitchen.unstore(A, "box_cheese")   # the one slot is free for it
	game.kitchen.cells[A].stock["base"].append("box_ice_cream")   # the rules refuse it; a stale save may hold it
	assert_true(game.kitchen.out_of_cold_at(A).has("box_ice_cream"))
	game.world._show_boxes(A)
	assert_true(_danger_lined(game.stations[A].get_node("crates")), "the warm box inside the fridge is red-lined")
	game.kitchen.unstore(A, "box_ice_cream")
	game.kitchen.store(A, "box_cheese")
	game.world._show_boxes(A)
	assert_false(_danger_lined(game.stations[A].get_node("crates")), "cheese is cold enough in a fridge")

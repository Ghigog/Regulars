extends "res://test/helpers/game_case.gd"
## An item put down on a board or slicer rests on top of that station's block, not inside it:
## a flat sliced cheese (0.025 thick) used to vanish into the 0.9-high worktop level.

const TOL := 0.02


## The lowest world-space y of any mesh vertex box under `n`.
func _lowest(n: Node3D) -> float:
	var lo := INF
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var bb := mi.mesh.get_aabb()
		for i in 8:
			lo = minf(lo, (mi.global_transform * bb.get_endpoint(i)).y)
	return lo


func _put(type: String, kind: String) -> Node3D:
	var st: Station = game.world.add_station(type, Vector2i(3, 3))
	st.set_item(kind)
	_step_tweens(0.4)
	return st._item_node


func test_sliced_cheese_lies_on_top_of_the_board() -> void:
	assert_gte(_lowest(_put("board", "prep:cheese")), 0.925 - 0.001)


func test_sliced_cheese_lies_on_top_of_the_slicer() -> void:
	assert_gte(_lowest(_put("slicer", "prep:cheese")), 0.96 - 0.001)


func test_raw_cheese_is_not_lifted_off_the_board_or_slicer() -> void:
	assert_almost_eq(_lowest(_put("board", "raw:cheese")), 0.925, TOL)
	assert_almost_eq(_lowest(_put("slicer", "raw:cheese")), 0.96, TOL)

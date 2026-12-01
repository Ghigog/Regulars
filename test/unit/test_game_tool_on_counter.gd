extends "res://test/helpers/game_case.gd"
# A tool and the counter under it are two pieces: neither changes the other's look or facing.

const CELL := Vector2i(4, 3)


func _look(n: Node3D) -> Array:
	var out := []
	for c in n.get_children():
		var m := c as MeshInstance3D
		var col = null
		if m != null and m.material_override is ShaderMaterial:
			col = (m.material_override as ShaderMaterial).get_shader_parameter("albedo")
		out.append([c.position, col])
	return out


func _counter_look(st: Station) -> Array:
	return _look(st._under if st._under else st._vis)


func _new_tool(face := 0) -> Station:
	var t := Station.new()
	game.add_child(t)
	t.setup("board", CELL, 1, face)
	return t


func test_put_down_keeps_the_counter_look():
	var bare: Station = game.stations[CELL]
	var before := _counter_look(bare)
	assert_true(bare.pass_look, "the start counters are the pass")
	game.world._onto_counter(_new_tool(), CELL, 0)
	var st: Station = game.stations[CELL]
	assert_eq(st.type, "board")
	assert_eq(_counter_look(st), before)


func test_turned_tool_turns_alone_and_lift_restores_the_counter():
	var bare: Station = game.stations[CELL]
	var before := _counter_look(bare)
	game.world._onto_counter(_new_tool(2), CELL, 2)
	var st: Station = game.stations[CELL]
	assert_eq(st.facing, 2)
	assert_eq(st.base_facing, 0)
	assert_eq(st.get_node("under").rotation.y, 0.0)
	game.world._off_counter(st)
	var back: Station = game.stations[CELL]
	assert_eq(back.facing, 0, "the counter keeps its own facing")
	assert_eq(_counter_look(back), before)


func test_save_and_load_keep_both_facings():
	game.world._onto_counter(_new_tool(3), CELL, 3)
	var data := SaveGame.capture(game)
	SaveGame.restore_world(game, data)
	var st: Station = game.stations[CELL]
	assert_eq(st.type, "board")
	assert_eq(st.facing, 3)
	assert_eq(st.base_facing, 0)
	assert_true(st.pass_look)

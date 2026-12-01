extends GutTest
# A tool on a pass counter draws the counter's own look (the pass), not a plain cabinet.


func _count(n: Node3D) -> int:
	return n.get_child_count()


func test_station_with_pass_look_base_draws_the_pass_under_a_bare_tool():
	var bare := Node3D.new()
	add_child_autofree(bare)
	BuildStations.station(bare, "counter", 1, "counter", true, "counter")
	var st := Station.new()
	add_child_autofree(st)
	st.setup("board", Vector2i(4, 2), 1, 0, "counter", true)
	var under := st.get_node("under")
	assert_eq(_count(under), _count(bare), "the counter is drawn as the bare counter is")
	var plain := Node3D.new()
	add_child_autofree(plain)
	BuildStations.station(plain, "counter", 1, "counter", false, "counter")
	assert_ne(_count(under), _count(plain), "the pass, not a plain cabinet with doors")


func test_turning_the_tool_leaves_the_counter_alone():
	var st := Station.new()
	add_child_autofree(st)
	st.setup("board", Vector2i(4, 2), 1, 0, "counter", true)
	st.place_at(Vector2i(4, 2), 1)
	assert_eq(st.get_node("under").rotation.y, 0.0)
	assert_almost_eq(st._vis.rotation.y, PI / 2, 0.001)

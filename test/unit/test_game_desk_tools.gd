extends "res://test/helpers/game_case.gd"
## The post page's tool rows carry a drawing, and an empty column says why (EPIC-185 T3).


func _open_desk() -> DeskScreen:
	game.arrivals.clear()
	for i in 20:
		game.step(0.1)
	game.session.open_build()
	game.world.add_station("desk", Vector2i(8, 6))
	game.player.position = Grid.center(Vector2i(7, 6))
	game.player.look(Vector2i(1, 0))
	game.desk.open_desk()
	return game.hud.desk


func _find(node: Node, pred: Callable, out: Array) -> void:
	if pred.call(node):
		out.append(node)
	for c in node.get_children():
		_find(c, pred, out)


func _row(desk: DeskScreen, key: String) -> Button:
	for t in desk._targets:
		if t.get_meta("key") == key:
			return t
	return null


func test_every_duty_has_a_drawing():
	for d: String in Staff.DUTIES:
		var id := Icons.duty_icon(d)
		assert_ne(id, "", "%s has an icon" % d)
		assert_false(Icons.icon(id).is_empty(), "%s draws something" % d)


func test_tool_rows_hold_a_drawing_between_tick_and_name():
	var desk := _open_desk()
	desk.draft_post("Cook", ["stove"], 1, 1)
	var b := _row(desk, "duty:stove")
	assert_not_null(b)
	var icons := []
	_find(b, func(n: Node) -> bool: return n is HudWidgets.Icon, icons)
	assert_eq(icons.size(), 1)
	assert_eq(icons[0].id, "job_grill")


func test_empty_column_gives_a_note_and_no_rows():
	var desk := _open_desk()
	for st: Station in game.stations.values().duplicate():
		if st.type in ["sink", "bin"]:
			game.world._unregister(st)
			st.queue_free()
	for st: Station in game.highs.values():
		st.kit_tool = ""
	desk.draft_post("Washer", ["clear_tables"], 1, 1)
	var notes := []
	_find(desk, func(n: Node) -> bool: return n is Label and n.text == "No cleaning tools in the room yet: buy them in the shop", notes)
	assert_eq(notes.size(), 1)
	assert_null(_row(desk, "duty:sink"))
	assert_null(_row(desk, "duty:bin"))

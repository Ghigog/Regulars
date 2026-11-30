extends "res://test/helpers/game_case.gd"
## The left column of order notes: scrolling, arrows, and the disgust side bubble.


func _long_column() -> void:
	var g := _ordered_guest()
	var first: Dictionary = game.tickets[0]
	for k in 15:
		var copy := first.duplicate()
		copy.id = int(first.id) + 1000 + k
		game.tickets.append(copy)
	game.hud.day_ui.refresh_tickets()
	await get_tree().process_frame
	await get_tree().process_frame


func test_the_column_holds_every_ticket_with_the_bottom_arrow_first():
	await _long_column()
	var col: HudWidgets.OrderColumn = game.hud.order_column
	assert_eq(game.hud.ticket_rail.get_child_count(), 16, "every open ticket, no +N tab")
	assert_gt(col.max_scroll(), 0, "more than fits")
	assert_true(col.down.visible)
	assert_false(col.up.visible)


func test_pressing_the_bottom_arrow_scrolls_down_and_shows_the_top_arrow():
	await _long_column()
	var col: HudWidgets.OrderColumn = game.hud.order_column
	col.down.pressed.emit()
	await get_tree().create_timer(0.4).timeout
	assert_gt(col.scroll.scroll_vertical, 0)
	assert_true(col.up.visible)
	col.scroll.scroll_vertical = col.max_scroll()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(col.down.visible, "gone at the end of the list")


func test_disgust_shows_beside_the_request_not_over_it():
	var g := _ordered_guest()
	assert_eq(g.state, "waiting")
	g.mood.disgust = 0.9
	g.tick(0.1)
	assert_eq(g._gross_bubble.get_meta("icon"), "stink")
	assert_eq(g._order.get_meta("icon"), g.want_icon(), "the dish stays in the main bubble")
	assert_true(g._gross_bubble.position.x != g._order.position.x or g._gross_bubble.position.z != g._order.position.z)
	assert_ne(g._gross_bubble.position, g._order.position)


## A guest whose order has a main, a side and a drink, with the bubbles up.
func _three_item_guest() -> Guest:
	game.world.add_station("fountain", Vector2i(2, 5))
	game.world.add_station("cups", Vector2i(1, 6))
	game.menu.add("drink", ["soda"], "Soda")
	game.menu.add("side", ["bun"], "Bread")
	game.town.people[0].likes = ["soda", "bun"]
	var g := _ordered_guest()
	_run(0.5)
	return g


func _shown(g: Guest) -> Array:
	var out := []
	for b: Node3D in [g._order] + g._more:
		if b.visible:
			out.append(b)
	out.sort_custom(func(a, b): return a.position.dot(Build.CAM_BASIS.x) < b.position.dot(Build.CAM_BASIS.x))
	return out


func test_every_ordered_item_gets_its_own_bubble_left_to_right():
	var g := _three_item_guest()
	var icons := g.want_icons()
	assert_eq(icons.size(), g.ordered_items().size())
	assert_gt(icons.size(), 1, "the order has more than a main")
	var shown := _shown(g)
	assert_eq(shown.size(), icons.size())
	for i in shown.size():
		assert_eq(shown[i].get_meta("icon"), icons[i])


func test_serving_the_main_removes_only_its_bubble():
	var g := _three_item_guest()
	var before := g.want_icons()
	await get_tree().create_timer(0.4).timeout   # the pop is over
	_cook_burger()
	game.cooking.use_station(g.table)
	_run(0.1)
	var after := g.want_icons()
	assert_eq(after, before.slice(1))
	var shown := _shown(g)
	assert_eq(shown.size(), after.size())
	for i in shown.size():
		assert_eq(shown[i].get_meta("icon"), after[i])
		assert_lt(shown[i].scale.x, 0.31, "no bubble re-popped from the dots")
		assert_gt(shown[i].scale.x, 0.2)


func test_a_main_only_order_shows_one_full_size_bubble():
	var g := _ordered_guest()
	_run(0.5)
	await get_tree().create_timer(0.4).timeout
	assert_eq(_shown(g).size(), 1)
	assert_almost_eq(g._order.scale.x, 0.3, 0.001)

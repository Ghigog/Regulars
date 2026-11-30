extends GutTest
## Dear menus make guests slightly pickier, richer guests most (EPIC-159-T2).

func _items(level: String, n := 2) -> Array:
	var out: Array = []
	for i in n:
		out.append({"price_level": level})
	return out


func _mood(wealth: int, dearness: float) -> GuestMood:
	var m := GuestMood.new()
	m.wealth = wealth
	m.apply_price_pressure(dearness)
	return m


func test_dearness_is_mean_clamped() -> void:
	assert_eq(Menu.dearness(_items("dear")), 1.0)
	assert_eq(Menu.dearness(_items("fair")), 0.0)
	assert_eq(Menu.dearness(_items("cheap")), 0.0)
	assert_eq(Menu.dearness([{"price_level": "dear"}, {"price_level": "fair"}]), 0.5)
	assert_eq(Menu.dearness([]), 0.0)


func test_dear_scales_slightly_higher_but_not_wealth() -> void:
	var dear := _mood(3, Menu.dearness(_items("dear")))
	var fair := _mood(3, Menu.dearness(_items("fair")))
	for t in ["food", "service", "clean"]:
		assert_gt(dear.scale_for(t), fair.scale_for(t))
		assert_lt(dear.scale_for(t), fair.scale_for(t) * 1.15)
	assert_eq(dear.scale_for("wealth"), fair.scale_for("wealth"))


func test_richer_guest_is_pressed_more() -> void:
	var rich := _mood(5, 1.0)
	var poor := _mood(1, 1.0)
	assert_gt(rich.price_pressure, poor.price_pressure)
	for t in ["food", "service", "clean"]:
		assert_gt(rich.scale_for(t) / GuestMood.tolerance_scale(3), poor.scale_for(t) / GuestMood.tolerance_scale(3))


func test_thought_once_per_visit() -> void:
	var m := _mood(3, 1.0)
	m.wait(1000.0, 1000.0)   # a long wait: reacts on service
	m.see_gross(1.0, 0.1, "Ew")
	var n := 0
	for t in m.thoughts:
		if t == GuestMood.PRICE_PRESSURE_THOUGHT:
			n += 1
	assert_eq(n, 1)


func test_no_pressure_no_thought() -> void:
	var m := _mood(3, 0.0)
	assert_eq(m.price_pressure, 1.0)
	m.wait(1000.0, 1000.0)
	m.see_gross(1.0, 0.1, "Ew")
	assert_false(m.thoughts.has(GuestMood.PRICE_PRESSURE_THOUGHT))

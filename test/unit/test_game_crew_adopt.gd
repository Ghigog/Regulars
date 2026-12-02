extends "res://test/helpers/game_case.gd"
## Hired cooks count a plate the chef made early against a new order: a finished one is carried,
## a part-built one is only topped up, and one that fits no order stays where it is.

const OLD := Vector2i(4, 5)


func _kitchen_open() -> void:
	_to_build()
	game.day.start_day()


func _hire_crew() -> void:
	game.crew.ahead.enabled = false   # these are about plates made by hand, not by the cooks
	game.crew.crew_demos.demo_hire(5, "Cook", ["fetch", "stove", "assemble"], Vector2i(3, 3))
	game.crew.crew_demos.demo_hire(6, "Server", ["serve_tables"], Vector2i(1, 6))


func _put_on_counter(d: Dish) -> void:
	game.stations[OLD].set_item("dish")
	game.stations[OLD].dish = d


func _plate_of(ings: Array[String]) -> Dish:
	var d := Dish.new()
	d.vessel = Dish.PLATE
	for k in ings:
		d.add(k, 1.0)
	return d


## Steps until the guest eats; true when they did. `cooked` counts patties seen cooking.
func _until_eating(g: Guest, seen: Dictionary) -> bool:
	for i in 3000:
		game.step(0.1)
		for st: Station in game.stations.values():
			if st.item.begins_with("prep:") or st.item == "patty":
				seen.cooked = true
		if g.state in ["eating", "paying"]:
			return true
	return false


func test_a_finished_plate_made_early_serves_the_order():
	_kitchen_open()
	_cook_burger()
	game.cooking.use_station(game.stations[OLD])   # put down on a counter
	var made: Dish = game.stations[OLD].dish
	assert_not_null(made)
	_hire_crew()
	var g := _ordered_guest()
	var seen := {"cooked": false}
	assert_true(_until_eating(g, seen), "the guest is served")
	assert_false(seen.cooked, "no new patty was cooked")
	var dishes := 0
	for st: Station in game.stations.values():
		if st.item == "dish":
			dishes += 1
	assert_eq(dishes, 0, "no second plate was set out; the one made early was carried")


func test_a_part_built_plate_is_topped_up_not_replaced():
	_kitchen_open()
	var part := _plate_of(["raw:bun"])
	_put_on_counter(part)
	_hire_crew()
	var g := _ordered_guest()
	var seen := {"cooked": false}
	assert_true(_until_eating(g, seen), "the guest is served")
	assert_true(seen.cooked, "the missing patty was cooked")
	assert_eq(part.ings.count("bun"), 1, "the bun was not added twice")
	assert_true(part.ings.size() >= 2, "the patty went onto the same plate")


func test_a_plate_that_fits_no_order_stays_on_its_counter():
	_kitchen_open()
	var odd := _plate_of(["raw:bun", "raw:bun"])
	_put_on_counter(odd)
	_hire_crew()
	var g := _ordered_guest()
	var seen := {"cooked": false}
	assert_true(_until_eating(g, seen), "the guest is served another way")
	assert_eq(game.stations[OLD].item, "dish", "still on the counter")
	assert_same(game.stations[OLD].dish, odd, "never scraped or binned")
	assert_eq(odd.ings.size(), 2, "untouched")

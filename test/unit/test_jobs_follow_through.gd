extends GutTest
## A hired cook works one order through: follow-through to the order they are on, tool jobs
## before placed-only ingredients, and the same step for a second identical order.

const BOX := Vector2i(0, 0)
const STOVE := Vector2i(1, 0)
const SLICER := Vector2i(2, 0)
const PASS := Vector2i(6, 0)
const DUTIES := ["stove", "slicer", "assemble"]


func _world(tickets: Array, extra := {}) -> Dictionary:
	var w := {
		"stations": [{"id": STOVE, "cell": STOVE, "tool": "stove"}, {"id": SLICER, "cell": SLICER, "tool": "slicer"}],
		"storage": [{"cell": BOX, "kinds": ["patty", "cheese", "bun"]}],
		"tickets": tickets,
	}
	w.merge(extra, true)
	return w


func _ticket(id: int, lacks: Array) -> Dictionary:
	return {"id": id, "cell": PASS, "lacks": lacks}


## A cook who just finished `key` (taking it, then done).
func _after(b: JobBoard, key: String) -> void:
	b.reserve(1, b.tasks[key])
	b.done(1)


func test_a_cook_mid_order_prefers_that_order():
	# Order 2 is older by key, so a tie would go to order 1.
	var b := JobBoard.new()
	var w := _world([_ticket(2, ["patty", "cheese"]), _ticket(1, ["cheese"])])
	b.rebuild(w)
	_after(b, "fetch:2:0")
	b.rebuild(w)
	assert_eq(b.order_of[1], 2)
	assert_eq(b.best_for(DUTIES, BOX, 1).ticket, 2)


func test_a_fallen_guest_still_beats_follow_through():
	var b := JobBoard.new()
	var w := _world([_ticket(2, ["patty", "cheese"]), _ticket(1, ["cheese"])],
		{"fallen": [{"id": 77, "cell": Vector2i(0, 1)}]})
	b.rebuild(w)
	_after(b, "fetch:2:0")
	b.rebuild(w)
	assert_eq(b.best_for(DUTIES, BOX, 1).key, "help_up:77")


func test_the_memory_is_dropped_once_the_ticket_leaves_the_board():
	var b := JobBoard.new()
	var w := _world([_ticket(2, ["patty"])])
	b.rebuild(w)
	_after(b, "fetch:2:0")
	b.rebuild(w)
	assert_true(b.order_of.has(1))
	b.rebuild(_world([]))
	assert_false(b.order_of.has(1))


func test_the_memory_survives_losing_a_task_to_the_chef():
	var b := JobBoard.new()
	b.rebuild(_world([_ticket(2, ["patty", "bun"])]))
	b.reserve(1, b.tasks["fetch:2:0"])
	b.chef_takes("fetch:2:0")
	assert_eq(b.order_of[1], 2)


func test_tool_jobs_come_before_placed_only_ingredients():
	var b := JobBoard.new()
	b.rebuild(_world([_ticket(1, ["bun", "cheese", "patty"])]))
	var order: Array = []
	for i in 3:
		var t := b.best_for(DUTIES, BOX, 1)
		order.append(t.kind)
		b.reserve(1, t)
		b.done(1)
		b.reserved.clear()   # the fetch is made; keep the next one visible
		b.tasks.erase(t.key)
	assert_eq(order.back(), "bun", "the bun, which needs no tool, is last: %s" % [order])
	assert_has(order.slice(0, 2), "patty")
	assert_has(order.slice(0, 2), "cheese")


func test_the_same_prep_is_batched_across_two_identical_orders():
	var b := JobBoard.new()
	var stove2 := Vector2i(3, 0)
	var items := [
		{"id": "a", "kind": "patty", "cell": STOVE, "state": "raw", "station": STOVE},
		{"id": "b", "kind": "patty", "cell": stove2, "state": "raw", "station": stove2}]
	var stations := [{"id": STOVE, "cell": STOVE, "tool": "stove"}, {"id": stove2, "cell": stove2, "tool": "stove"}]
	b.rebuild(_world([_ticket(2, ["patty", "bun"]), _ticket(1, ["patty", "bun"])], {"items": items, "stations": stations}))
	_after(b, "prep:a")   # order 2's patty grilled
	b.rebuild(_world([_ticket(2, ["bun"]), _ticket(1, ["patty", "bun"])], {"items": [items[1]], "stations": stations}))
	var next := b.best_for(DUTIES, STOVE + Vector2i(1, 0), 1)
	assert_eq(next.key, "prep:b", "order 1's patty before order 2's bun")
	b.reserve(1, next)
	b.done(1)
	b.rebuild(_world([_ticket(2, ["bun"]), _ticket(1, ["bun"])], {"stations": stations}))
	assert_eq(b.best_for(DUTIES, STOVE + Vector2i(1, 0), 1).key, "fetch:1:0", "then on with the order they are on")


func _after_cheese_for_order_two(free_tops: int) -> JobBoard:
	var b := JobBoard.new()
	b.rebuild(_world([_ticket(2, ["cheese", "bun"]), _ticket(1, ["cheese"])], {"free_tops": 5}))
	_after(b, "fetch:2:0")   # order 2's cheese fetched
	b.rebuild(_world([_ticket(2, ["bun"]), _ticket(1, ["cheese"])], {"free_tops": free_tops}))
	return b


func test_the_same_fetch_is_batched_across_two_identical_orders():
	var b := _after_cheese_for_order_two(5)
	assert_eq(b.best_for(DUTIES, BOX, 1).key, "fetch:1:0", "order 1's cheese before order 2's bun")


func test_fetches_are_not_batched_when_no_worktop_is_free():
	var b := _after_cheese_for_order_two(0)
	assert_eq(b.best_for(DUTIES, BOX, 1).key, "fetch:2:0", "on with the order they are on")

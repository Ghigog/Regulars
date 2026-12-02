extends GutTest
## Plate up is its own job, done at the end (PRD 10.7): no empty plate is set out first, food
## is made loose, and a plate_up task appears once the ticket's food is all made.


func _board(world: Dictionary) -> JobBoard:
	var b := JobBoard.new()
	b.rebuild(world)
	return b


func _ticket(lacks: Array, extra := {}) -> Dictionary:
	var t := {"id": 1, "cell": Vector2i(3, 0), "lacks": lacks}
	t.merge(extra, true)
	return t


func _types(b: JobBoard) -> Array:
	var out := []
	for t: Dictionary in b.tasks.values():
		out.append(t.type)
	return out


func test_no_plate_is_set_out_first():
	var b := _board({"storage": [{"cell": Vector2i(0, 0), "kinds": ["bun"]}], "free_tops": 3, "tickets": [_ticket(["bun", "patty"])]})
	assert_false(_types(b).has("plates"))
	assert_false(_types(b).has("plate_up"), "the food is not made yet")
	assert_false(_types(b).has("assemble"))


func test_a_plate_up_task_appears_once_nothing_is_lacking():
	var b := _board({"tickets": [_ticket([])]})
	assert_true(b.tasks.has("plate_up:1"))
	assert_eq(b.tasks["plate_up:1"].duties, ["assemble"])


func test_a_ticket_already_plated_makes_no_plate_up_task():
	var b := _board({"tickets": [_ticket([], {"assembled": true})]})
	assert_false(_types(b).has("plate_up"))


func test_the_worktop_bound_holds_and_the_oldest_ticket_goes_ahead():
	var w := {"storage": [{"cell": Vector2i(0, 0), "kinds": ["bun"]}], "free_tops": 1,
		"tickets": [_ticket(["bun"], {"loose": 1}), _ticket(["bun"], {"id": 2, "loose": 1})]}
	var b := _board(w)
	assert_true(b.tasks.has("fetch:1:0"))
	assert_false(b.tasks.has("fetch:2:0"), "no worktop left for its loose food")
	w.free_tops = 0
	assert_true(_board(w).tasks.has("fetch:1:0"), "a busy rail never stalls the oldest")


func test_a_drinks_only_ticket_gets_no_plate_up_task():
	var b := _board({"stations": [{"id": "f", "cell": Vector2i(1, 0), "tool": "fountain", "drinks": ["soda"]}],
		"tickets": [_ticket(["soda"], {"food_lines": 0})]})
	assert_true(b.tasks.has("pour:1:0"), "the cup is poured into at the dispenser")
	assert_false(_types(b).has("plate_up"))
	var done := _board({"tickets": [_ticket([], {"assembled": true})]})
	assert_false(_types(done).has("plate_up"), "a filled cup is a finished dish")

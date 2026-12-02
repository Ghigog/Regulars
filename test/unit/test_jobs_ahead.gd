extends GutTest
## Dishes made ahead (T-181): how many the free counters allow, and a real order's task always
## outranking a task made ahead, however near the ahead one is.

const COOK := ["stove", "assemble"]


func _staff() -> Staff:
	var s := Staff.new(7)
	var pid := s.add_post("Cook", COOK, 0, 0, 99)
	s.cvs.append(s._make_cv(1, Staff.skills_from({"food": 3, "service": 3, "clean": 3}), 3, 1.0, pid))
	s.hire(s.cvs[0].id, -1, 1)
	return s


func _ticket(id: int, extra := {}) -> Dictionary:
	var t := {"id": id, "cell": Vector2i(3, 0), "lacks": ["bun"], "loose": 1}
	t.merge(extra, true)
	return t


func test_the_ahead_count_is_the_free_counters_less_two_less_those_started():
	assert_eq(JobBoard.ahead_room(5, 0), 3)
	assert_eq(JobBoard.ahead_room(5, 2), 1)
	assert_eq(JobBoard.ahead_room(5, 3), 0)


func test_nothing_is_made_ahead_with_two_or_fewer_free_counters():
	assert_eq(JobBoard.ahead_room(2, 0), 0)
	assert_eq(JobBoard.ahead_room(1, 0), 0)
	assert_eq(JobBoard.ahead_room(0, 0), 0)


func test_a_real_order_outranks_an_ahead_task_even_when_the_ahead_one_is_nearer():
	var b := JobBoard.new()
	b.rebuild({"storage": [{"cell": Vector2i(0, 0), "kinds": ["bun"]}, {"cell": Vector2i(20, 0), "kinds": ["bun"]}],
		"free_tops": 5, "tickets": [_ticket(-10, {"ahead": true}), _ticket(4, {"cell": Vector2i(20, 0)})]})
	assert_true(b.tasks["fetch:-10:0"].ahead)
	assert_lt(b.tasks["fetch:-10:0"].urgency, JobBoard.URGENCY.fetch, "below every order task")
	var task := b.best_for(COOK, Vector2i(0, 1))
	assert_eq(task.ticket, 4, "the real order's fetch, though the ahead one is at the cook's feet")


func test_an_ahead_task_is_taken_when_no_real_order_has_work():
	var b := JobBoard.new()
	b.rebuild({"storage": [{"cell": Vector2i(0, 0), "kinds": ["bun"]}], "free_tops": 5, "tickets": [_ticket(-10, {"ahead": true})]})
	assert_eq(b.best_for(COOK, Vector2i(0, 1)).ticket, -10)
	assert_true(b.best_for(["mop"], Vector2i(0, 1)).is_empty(), "duties still decide who may take it")

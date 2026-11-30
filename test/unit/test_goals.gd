extends GutTest


func test_easy_ticks_on_five_stars_and_is_won():
	var g := Goals.new("easy")
	assert_eq(g.observe(5, 0, 0), ["stars"])
	assert_true(g.all_met())


func test_medium_progress_toward_served():
	var g := Goals.new("medium")
	g.observe(5, 0, 0)
	g.observe(5, 6, 0)
	assert_false(g.all_met())
	assert_eq(g.progress("served"), Vector2i(6, 10))


func test_a_ticked_goal_never_unticks_or_returns_again():
	var g := Goals.new("medium")
	assert_true("served" in g.observe(5, 10, 0))
	assert_eq(g.observe(5, 3, 0), [])
	assert_true(g.is_ticked("served"))


func test_rep_needs_strictly_above_ninety_and_no_goals_never_wins():
	var g := Goals.new("hard")
	g.observe(5, 10, 0)
	assert_eq(g.observe(5, 10, 90), [])
	assert_eq(g.observe(5, 10, 90.5), ["rep"])
	assert_true(g.all_met())
	var none := Goals.new("infinite")
	none.difficulty = "none"
	none.observe(5, 10, 95)
	assert_false(none.all_met())


func test_save_round_trip_and_labels():
	var g := Goals.new("hard")
	g.observe(5, 8, 50)
	var h := Goals.from_dict(g.to_dict())
	assert_eq(h.difficulty, "hard")
	assert_eq(h.ticked, g.ticked)
	assert_eq(h.progress("served"), Vector2i(8, 10))
	assert_eq(h.label("rep"), "Reputation above 90%")
	assert_eq(h.label("served"), "Serve 10 guests in one day")


func test_old_save_with_seats_and_at_once_loads_with_served_at_zero():
	var g := Goals.from_dict({"difficulty": "medium", "ticked": ["stars", "seats", "at_once"],
		"best": {"stars": 5.0, "seats": 10.0, "at_once": 10.0}})
	assert_eq(g.ticked, ["stars"] as Array[String])
	assert_false(g.best.has("seats"))
	assert_eq(g.progress("served"), Vector2i(0, 10))
	assert_false(g.all_met())

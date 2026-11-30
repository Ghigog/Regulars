extends GutTest


func test_easy_ticks_on_five_stars_and_is_won():
	var g := Goals.new("easy")
	assert_eq(g.observe(5, 0, 0, 0), ["stars"])
	assert_true(g.all_met())


func test_medium_progress_toward_seats_and_at_once():
	var g := Goals.new("medium")
	g.observe(5, 0, 0, 0)
	g.observe(5, 8, 6, 0)
	assert_false(g.all_met())
	assert_eq(g.progress("seats"), Vector2i(8, 10))
	assert_eq(g.progress("at_once"), Vector2i(6, 10))


func test_a_ticked_goal_never_unticks_or_returns_again():
	var g := Goals.new("medium")
	assert_true("at_once" in g.observe(5, 10, 10, 0))
	assert_eq(g.observe(5, 3, 0, 0), [])
	assert_true(g.is_ticked("at_once"))


func test_rep_needs_strictly_above_ninety_and_no_goals_never_wins():
	var g := Goals.new("hard")
	g.observe(5, 10, 10, 0)
	assert_eq(g.observe(5, 10, 10, 90), [])
	assert_eq(g.observe(5, 10, 10, 90.5), ["rep"])
	assert_true(g.all_met())
	var none := Goals.new("infinite")
	none.difficulty = "none"
	none.observe(5, 10, 10, 95)
	assert_false(none.all_met())


func test_save_round_trip_and_labels():
	var g := Goals.new("hard")
	g.observe(5, 8, 6, 50)
	var h := Goals.from_dict(g.to_dict())
	assert_eq(h.difficulty, "hard")
	assert_eq(h.ticked, g.ticked)
	assert_eq(h.progress("seats"), Vector2i(8, 10))
	assert_eq(h.label("rep"), "Reputation above 90%")
	assert_eq(h.label("seats"), "Serve ten people")

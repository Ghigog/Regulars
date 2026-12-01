extends GutTest
## Beauty points, grades and the shop blurb (EPIC-160).

func _pts(pieces := [], floors := {"planks": 40}, finishes := {}, cells := 40) -> int:
	return Beauty.points(pieces, floors, finishes, cells)


func test_jukebox_beats_coat_stand() -> void:
	var base := _pts()
	var coat := _pts([{"id": "coat_stand", "tier": 1}]) - base
	var juke := _pts([{"id": "jukebox", "tier": 1}]) - base
	assert_gt(coat, 0)
	assert_gt(juke, coat)


func test_higher_tier_is_worth_more() -> void:
	assert_gt(Catalog.beauty_of("jukebox", 2), Catalog.beauty_of("jukebox", 1))
	assert_gt(Catalog.beauty_of("plant", 3), Catalog.beauty_of("plant", 2))


func test_marble_and_rose_beat_planks_and_bare() -> void:
	var fine := _pts([], {"marble": 40}, {"paper_rose": 20})
	assert_gt(fine, _pts([], {"planks": 40}, {}))
	assert_gt(Catalog.beauty_of("floor_marble"), Catalog.beauty_of("floor_parquet"))
	assert_gt(Catalog.beauty_of("floor_parquet"), Catalog.beauty_of("floor_planks"))
	assert_gt(Catalog.beauty_of("paper_rose"), Catalog.beauty_of("paper_stripe"))
	assert_gt(Catalog.beauty_of("paper_stripe"), Catalog.beauty_of("paint"))


func test_size_has_diminishing_returns() -> void:
	var none := Beauty.points([], {}, {}, 0)
	var one := Beauty.points([], {}, {}, 50) - none
	var two := Beauty.points([], {}, {}, 100) - none
	assert_gt(one, 0)
	assert_lt(two, 2 * one)


func test_size_alone_cannot_reach_grand() -> void:
	assert_lt(Beauty.grade_for(Beauty.points([], {}, {}, 400)).index, 3)


func test_grades_and_multipliers_step_up() -> void:
	var last := 0.0
	for i in Beauty.GRADES.size():
		var at: int = Beauty.GRADES[i].at
		assert_eq(Beauty.grade_for(at).index, i)
		assert_gte(Beauty.mult_for(at), last)
		last = Beauty.mult_for(at)
	assert_eq(Beauty.grade_for(0).name, "Plain")
	assert_eq(Beauty.grade_for(0).next, Beauty.GRADES[1].at)
	assert_eq(Beauty.grade_for(99999).next, -1)
	assert_eq(Beauty.mult_for(0), 1.0)
	assert_eq(Beauty.mult_for(int(Beauty.GRADES[1].at)), 1.0)


func test_blurb_ends_joy_wording_with_beauty() -> void:
	var b := Catalog.blurb_of("jukebox")
	assert_true(b.begins_with("The diner's showpiece. Cheers guests across the room"))
	assert_true(b.ends_with("+%d beauty" % Catalog.beauty_of("jukebox")))
	assert_string_contains(Catalog.blurb_of("floor_marble"), "+8 beauty  $20 a tile")
	assert_eq(Catalog.blurb_of("table"), Catalog.ITEMS.table.blurb)

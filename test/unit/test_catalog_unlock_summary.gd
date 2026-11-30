extends GutTest
## Catalog.unlock_summary: a level-up names each ingredient tier once, not every box.


func _names(lvl: int, theme: String) -> Array[String]:
	return Catalog.unlock_summary(Catalog.unlocked_at(lvl, theme))


func test_diner_level_two_folds_boxes_into_tiers() -> void:
	var names := _names(2, "diner")
	assert_true(names.has("Chopped ingredients"))
	assert_true(names.has("Sliced ingredients"))
	assert_true(names.has("Marinated ingredients"))
	for n in names:
		assert_false(n.begins_with("Sliced ") and n != "Sliced ingredients", n)
		assert_false(n.begins_with("Marinated ") and n != "Marinated ingredients", n)


func test_seaside_sliced_once() -> void:
	assert_eq(_names(2, "seaside").count("Sliced ingredients"), 1)


func test_ordinary_pieces_keep_their_names_in_order() -> void:
	var bps := Catalog.unlocked_at(2, "diner")
	var expected: Array[String] = []
	for bp in bps:
		if not Catalog.is_box_node(str(bp.id)):
			expected.append(Catalog.label(bp))
	var names := Catalog.unlock_summary(bps)
	var plain := names.filter(func(n: String) -> bool: return not n.ends_with(" ingredients"))
	assert_eq(plain, expected)
	assert_gt(expected.size(), 0)


func test_several_levels_have_no_duplicates() -> void:
	for theme in ["diner", "seaside"]:
		var bps: Array[Dictionary] = []
		for l in range(2, 8):
			bps.append_array(Catalog.unlocked_at(l, theme))
		var names := Catalog.unlock_summary(bps)
		var seen := {}
		for n in names:
			assert_false(seen.has(n), "duplicate " + n)
			seen[n] = true

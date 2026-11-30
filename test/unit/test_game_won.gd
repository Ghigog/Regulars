extends "res://test/helpers/game_case.gd"
## The won sheet names the difficulty; the best win is kept per difficulty.


func before_each():
	super.before_each()
	DirAccess.remove_absolute(game.best_path)


func after_each():
	DirAccess.remove_absolute(game.best_path)


func _labels(node: Node, out: Array = []) -> Array:
	if node is Label:
		out.append(node.text)
	for c in node.get_children():
		_labels(c, out)
	return out


func _write(text: String) -> void:
	var f := FileAccess.open(game.best_path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func test_hard_win_sheet_names_difficulty_and_goals() -> void:
	game.goals_state = Goals.new("hard")
	game.day.win()
	var all := "\n".join(_labels(game.hud.center))
	assert_string_contains(all, "HARD")
	assert_string_contains(all, "DAYS TO WIN")
	for id in Goals.goals_for("hard"):
		assert_string_contains(all, Goals.new().label(id))


func test_first_hard_win_is_a_record_and_easy_record_stays() -> void:
	_write('{"days": 3, "earned": 40, "won": {"points": 50, "tier": "C", "days": 3}}')
	game.goals_state = Goals.new("hard")
	game.day.win()
	assert_string_contains("\n".join(_labels(game.hud.center)), "NEW BEST RUN!")
	var by: Dictionary = game.day.load_best().won_by
	assert_true(by.has("hard"))
	assert_eq(int(by.get("easy", game.day.load_best().won).days), 3)


func test_old_won_counts_as_easy() -> void:
	var rec := {"points": 50, "tier": "C", "days": 3}
	assert_eq(GameDay.won_records({"won": rec}).easy, rec)

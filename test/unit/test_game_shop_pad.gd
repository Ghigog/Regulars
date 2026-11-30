extends "res://test/helpers/game_case.gd"
## The shop on a pad: LB and RB change category, the d-pad only browses the row.


func _open_shop() -> void:
	_to_build()
	game.controls.set_mode("pad")
	game.session.open_shop()
	game.hud._set_category("Furniture")


func test_bumpers_switch_category() -> void:
	_open_shop()
	game.coop.act(0, "next")
	assert_eq(game.hud._category, "Tools")
	game.coop.act(0, "prev")
	assert_eq(game.hud._category, "Furniture")


func test_prev_wraps_from_first_tab() -> void:
	_open_shop()
	var tabs: Array = game.hud.shop_tabs()
	game.hud._set_category(tabs[0])
	game.coop.act(0, "prev")
	assert_eq(game.hud._category, tabs[tabs.size() - 1])


func test_up_down_keep_category_and_sides_browse() -> void:
	_open_shop()
	game.coop.act(0, "up")
	game.coop.act(0, "down")
	assert_eq(game.hud._category, "Furniture")
	var i: int = game.hud._shop_index
	game.coop.act(0, "right")
	assert_ne(game.hud._shop_index, i)

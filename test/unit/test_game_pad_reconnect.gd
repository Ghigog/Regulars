extends GutTest
## The last chef's controller unplugged and plugged back in resumes as Chef 1.

var game


func before_each():
	game = load("res://game/main.tscn").instantiate()
	game.first_night = false
	add_child_autofree(game)
	game.set_process(false)
	game.best_path = "user://regulars_best_test.json"
	game.theme_path = "user://regulars_theme_test.cfg"
	game.arrivals.assign([{"time": 99999.0, "idx": 13}])
	game.menu_stock.test_kitchen()
	game.floor_dirt.drops = false


func _pad(button: int, pressed: bool, device := 0) -> void:
	var e := InputEventJoypadButton.new()
	e.device = device
	e.button_index = button
	e.pressed = pressed
	game.controls._input(e)


func _tap_pad(button: int, device := 0) -> void:
	_pad(button, true, device)
	_pad(button, false, device)


func _stick_pad(x: float, device := 0) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = device
	e.axis = JOY_AXIS_LEFT_X
	e.axis_value = x
	game.controls._input(e)


func _unplug_replug(new_id: int) -> void:
	_tap_pad(JOY_BUTTON_A, 0)
	game.controls._on_joy_connection(0, false)
	game.controls._on_joy_connection(new_id, true)


func _resumed(device: int) -> void:
	assert_eq(game.chefs.size(), 1, "still one chef")
	assert_eq(game.controls.join_offer, "", "no join offer")
	assert_eq(game.controls.players[0].source, "pad:%d" % device)
	assert_eq(game.controls.players[0].mode, "pad")
	_stick_pad(1.0, device)
	assert_gt(game.controls.players[0]._sticks.get("pad:%d" % device, Vector2.ZERO).length(), 0.5, "Chef 1 walks")
	_stick_pad(0.0, device)
	_tap_pad(JOY_BUTTON_A, device)
	assert_eq(game.chefs.size(), 1)


func test_same_id_comes_back():
	_unplug_replug(0)
	_resumed(0)


func test_new_id_comes_back():
	_unplug_replug(1)
	_resumed(1)


func test_keyboard_used_in_between():
	_tap_pad(JOY_BUTTON_A, 0)
	game.controls._on_joy_connection(0, false)
	game.controls.set_mode("keys")
	game.controls._on_joy_connection(1, true)
	_tap_pad(JOY_BUTTON_START, 1)
	assert_eq(game.chefs.size(), 1, "Start did not add Chef 2")
	assert_eq(game.controls.players[0].mode, "pad")
	assert_eq(game.controls.players[0].source, "pad:1")
	assert_eq(game.controls.join_offer, "")


func test_a_new_pad_still_gets_the_offer():
	_tap_pad(JOY_BUTTON_A, 0)
	game.controls._on_joy_connection(1, true)
	assert_eq(game.controls.join_offer, "pad:1")
	_tap_pad(JOY_BUTTON_START, 1)
	assert_eq(game.chefs.size(), 2)


func test_chef_two_unplugged_leaves_and_replug_offers():
	_tap_pad(JOY_BUTTON_A, 0)
	_tap_pad(JOY_BUTTON_START, 1)
	assert_eq(game.chefs.size(), 2)
	game.controls._on_joy_connection(1, false)
	assert_eq(game.chefs.size(), 1, "Chef 2 left")
	game.controls._on_joy_connection(1, true)
	assert_eq(game.controls.join_offer, "pad:1")
	assert_false(game.controls.seats.has("pad:1"))

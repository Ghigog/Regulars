extends "res://test/helpers/game_case.gd"
## Writing a job post: the typed name is kept when clicking away or putting the post up.

var desk: DeskScreen


func _open_new_post() -> void:
	game.arrivals.clear()
	for i in 20:
		game.step(0.1)
	game.session.open_build()
	game.world.add_station("desk", Vector2i(8, 6))
	game.player.position = Grid.center(Vector2i(7, 6))
	game.player.look(Vector2i(1, 0))
	assert_true(game.desk.open_desk())
	desk = game.hud.desk
	desk.posting._write()
	desk.posting._start_name()
	desk._naming = "type"   # type mode whatever the input mode
	desk.pages.render()


func _type(text: String) -> void:
	desk._line.text = text
	desk._line.text_changed.emit(text)


func test_duty_press_keeps_name_and_toggles():
	_open_new_post()
	_type("Grill Cook")
	desk.posting._toggle_duty("grill")
	assert_eq(desk._naming, "")
	assert_eq(desk._draft.name, "Grill Cook")
	assert_true((desk._draft.duties as Array).has("grill"))


func test_put_up_uses_typed_name():
	_open_new_post()
	_type("Grill Cook")
	desk.posting._toggle_duty("grill")
	_open_again_and_type_put_up()


func _open_again_and_type_put_up() -> void:
	desk.posting._put_up()
	var names := []
	for id in game.staff.posts:
		names.append(game.staff.posts[id].name)
	assert_has(names, "Grill Cook")


func test_put_up_while_field_open_keeps_name():
	_open_new_post()
	desk._draft.duties.append("grill")
	_type("Line Cook")
	desk.posting._put_up()
	var names := []
	for id in game.staff.posts:
		names.append(game.staff.posts[id].name)
	assert_has(names, "Line Cook")


func test_focus_loss_commits_and_reopens_with_text():
	_open_new_post()
	_type("Grill Cook")
	desk._line.focus_exited.emit()
	await get_tree().process_frame
	assert_eq(desk._naming, "")
	assert_eq(desk._draft.name, "Grill Cook")
	desk.posting._start_name()
	desk._naming = "type"
	desk.pages.render()
	assert_eq(desk._line.text, "Grill Cook")


func test_empty_name_posts_as_helper():
	_open_new_post()
	desk._draft.duties.append("grill")
	desk.posting._put_up()
	var names := []
	for id in game.staff.posts:
		names.append(game.staff.posts[id].name)
	assert_has(names, DeskScreen.DEFAULT_NAME)

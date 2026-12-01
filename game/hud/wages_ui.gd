class_name HudWages
extends RefCounted
## The wages card: when the door is used on a night the money cannot pay every wage, a paper
## card over the dimmed room asks who goes without. One row per hire (face, name, post, wage
## and a tick meaning "not paid tonight"), pre-ticked by the hiring-order rule. Open up works
## only while the unticked wages fit the money left after stock. Keys and the controller move
## a framed pointer (as in the pause menu); mouse and touch tap. Back leaves the door shut.

var hud: Hud
var layer: Control          # null while shut
var unpaid: Array[int] = []   # the hires ticked as not paid tonight
var sel := 0                # the pointer: rows first, then Open up and Back
var _people: Array[int] = []
var _rows: Array[Button] = []
var _ticks: Array[DeskScreen.Tick] = []
var _tags: Array[Label] = []
var _buttons: Array[Button] = []
var _need: Label
var _keys: Label
var _frame: Control


func _init(hud_: Hud) -> void:
	hud = hud_


func is_open() -> bool:
	return layer != null


## Money left once tomorrow's stock is bought.
func left() -> int:
	return hud.game.ledger.money - hud.game.menu_stock.night_cost()


## Wages of the hires not ticked.
func due() -> int:
	var sum := 0
	for p in _people:
		if not unpaid.has(p):
			sum += int(hud.game.staff.employee(p).wage)
	return sum


func open() -> void:
	if layer != null:
		return
	var game: Game = hud.game
	_people.assign(game.staff.employees.keys())
	unpaid = game.staff.default_unpaid(left())
	hud.get_tree().paused = true
	layer = Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.root.add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(Hud.SHADOW, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(mid)
	var card := HudWidgets.Sheet.new("paper", 30, 24)
	card.custom_minimum_size = Vector2(minf(460.0, hud.root.size.x - 24.0), 0)
	mid.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	var title := hud._label(box, 26, "Not every wage can be paid.")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var sub := hud._label(box, 18, "$%d left after stock, wages due $%d. Who goes without?" % [left(), game.staff.wages_due()])
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.modulate.a = 0.8
	for i in _people.size():
		_add_row(box, i)
	_need = hud._label(box, 18)
	_need.add_theme_color_override("font_color", Hud.CORAL.darkened(0.25))
	_need.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_button(box, "Open up", "open")
	_add_button(box, "Back", "back")
	_keys = hud._label(box, 15)
	_keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_keys.modulate.a = 0.7
	_frame = Control.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.draw.connect(_draw_frame)
	layer.add_child(_frame)
	sel = _rows.size()   # on Open up
	refresh()
	hud.receipt_ui._pop_in(card)


func _add_row(box: VBoxContainer, i: int) -> void:
	var person := _people[i]
	var e: Dictionary = hud.game.staff.employee(person)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for state in ["normal", "hover", "pressed", "focus"]:   # a cream paper strip, so coral reads on it
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#fff0dc") if state != "pressed" else Color("#f3dfc0")
		st.border_color = Hud.INK
		st.set_border_width_all(2)
		st.set_corner_radius_all(10)
		b.add_theme_stylebox_override(state, st)
	b.pressed.connect(toggle.bind(person))
	b.mouse_entered.connect(pick.bind(i))
	box.add_child(b)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10
	row.offset_right = -10
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var face := HudWidgets.ModelView.new(48, false)
	face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(face)
	face.show_peg(hud.game.town.people[person].name)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", -2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(info)
	var name_l := hud._label(info, 20, hud.game.town.people[person].name)
	name_l.add_theme_color_override("font_color", Hud.INK)
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var post := hud._label(info, 15, "%s,  $%d" % [e.post_name, int(e.wage)])
	post.add_theme_color_override("font_color", Hud.INK)
	post.modulate.a = 0.8
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := hud._label(row, 15, "Not paid")
	tag.add_theme_color_override("font_color", Hud.CORAL.darkened(0.25))
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tick := DeskScreen.Tick.new(false)
	row.add_child(tick)
	_rows.append(b)
	_tags.append(tag)
	_ticks.append(tick)
	_buttons.append(b)


func _add_button(box: VBoxContainer, text: String, id: String) -> void:
	var b := hud.receipt_ui._button(box, text, press_id.bind(id))
	b.add_theme_font_size_override("font_size", 24)
	var i := _buttons.size()
	b.mouse_entered.connect(pick.bind(i))
	_buttons.append(b)


func _draw_frame() -> void:
	if hud._mode() != "touch" and sel < _buttons.size():
		var r := _buttons[sel].get_global_rect().grow_individual(14, 6, 10, 6)
		r.position -= _frame.get_global_rect().position
		HudOptions.pick_frame(_frame, r)


func fits() -> bool:
	return due() <= left()


## Refreshes the ticks, the tags, the coral line, the dimmed Open up and the sizes.
func refresh() -> void:
	if layer == null:
		return
	var touch := hud._mode() == "touch"
	for b in _buttons:
		b.custom_minimum_size.y = 72.0 if touch else (60.0 if _rows.has(b) else 52.0)
	for i in _people.size():
		var on := unpaid.has(_people[i])
		_ticks[i].on = on
		_ticks[i].queue_redraw()
		_tags[i].visible = on
	var short := due() - left()
	_need.visible = short > 0
	_need.text = "Leave $%d more unpaid." % short
	_buttons[_rows.size()].modulate.a = 1.0 if short <= 0 else 0.5
	_keys.visible = not touch
	_keys.text = "%s choose     %s tick     %s back" % [hud._g("browse"), hud._g("use"), hud._g("back")]
	_frame.queue_redraw()


func toggle(person: int) -> void:
	if unpaid.has(person):
		unpaid.erase(person)
	else:
		unpaid.append(person)
	hud.game.audio.sfx("tick")
	refresh()


func pick(i: int) -> void:
	i = clampi(i, 0, _buttons.size() - 1)
	if i != sel:
		hud.game.audio.sfx("tick")
	sel = i
	_frame.queue_redraw()


## Closes the card and lets the room run again.
func close() -> void:
	if layer == null:
		return
	layer.queue_free()
	layer = null
	_rows.clear()
	_ticks.clear()
	_tags.clear()
	_buttons.clear()
	hud.get_tree().paused = false


func press_id(id: String) -> void:
	if id == "open":
		if not fits():
			hud.game.audio.sfx("fail")
			return
		var chosen := unpaid.duplicate()
		close()
		hud.game.day.start_day(chosen)
	else:
		hud.game.audio.sfx("page")
		close()


## One action from any device: up and down pick, use or confirm presses, back closes.
func action(a: String, echo := false) -> bool:
	match a:
		"up":
			pick(posmod(sel - 1, _buttons.size()))
		"down":
			pick(posmod(sel + 1, _buttons.size()))
		"use", "confirm":
			if echo:
				return false
			_buttons[sel].pressed.emit()
		"back", "options":
			if echo:
				return false
			press_id("back")
		_:
			return false
	return true

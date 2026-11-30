class_name Title
extends Control
## The placeholder title screen: the peg-doll logo over the room, and Play,
## Settings and Quit on a paper card. Keys and the controller move a framed
## pointer between the buttons (shape as well as colour); touch taps them.
## Quit is left off where quitting is not a thing (phones and the web).
## Play turns the card over to the theme picker (PRD 7): one row a theme, with a
## little swatch of its room, and Back to return.

var hud: Hud
var buttons: Array[Button] = []
var sel := 0
var themes_open := false
var theme_ids: Array[String] = []   # on the theme card: the theme of each row, in order
var difficulty_open := false
var difficulty_ids: Array[String] = []   # on the difficulty card: the difficulty of each row
var kept_theme := ""                     # the theme picked, held while the difficulty card is up
var _rows: Array[Control] = []      # what the pointer frame goes round, one per button
var _box: VBoxContainer
var _keys: Label
var _frame: Control
var saved := {}      # the saved game, when there is one: Continue loads it
var _note: Label
var _card: Control
var _difficulty_row: HBoxContainer


static func can_quit() -> bool:
	return not (OS.has_feature("mobile") or OS.has_feature("web"))


func setup(hud_: Hud) -> void:
	hud = hud_
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()   # the room shows through, softened
	dim.color = Color(Hud.SHADOW, 0.35)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mid)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	mid.add_child(col)
	var logo := Logo.new()
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(logo)
	var card := HudWidgets.Sheet.new("paper", 30, 22)
	card.custom_minimum_size = Vector2(360, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(card)
	_card = card
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 14)
	card.add_child(_box)
	_frame = Control.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.draw.connect(func() -> void:
		if hud._mode() != "touch" and sel < _rows.size():
			var r := _rows[sel].get_global_rect().grow_individual(14, 6, 10, 6)
			r.position -= _frame.get_global_rect().position
			HudOptions.pick_frame(_frame, r))
	add_child(_frame)
	resized.connect(func() -> void:
		if _keys != null and is_instance_valid(_keys):
			refresh())
	show_main()


func _clear() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	buttons.clear()
	_rows.clear()
	_difficulty_row = null
	theme_ids.clear()
	difficulty_ids.clear()


func _add_button(parent: Container, text: String, id: String, row: Control = null) -> Button:
	var b := hud.receipt_ui._button(parent, text, press_id.bind(id))
	b.add_theme_font_size_override("font_size", 24)
	var i := buttons.size()
	b.mouse_entered.connect(func() -> void: pick(i))
	buttons.append(b)
	_rows.append(row if row != null else b)
	return b


## The first card: Play, Settings and (where it makes sense) Quit.
func show_main() -> void:
	_clear()
	themes_open = false
	difficulty_open = false
	saved = SaveGame.read(hud.game.save_path)
	if not saved.is_empty():
		_add_button(_box, "Continue", "continue")
		_note = hud._label(_box, 16, SaveGame.blurb(saved))
		_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_note.modulate.a = 0.75
	_add_button(_box, "New Game" if not saved.is_empty() else "Play", "play")
	_add_button(_box, "Settings", "settings")
	if can_quit():
		_add_button(_box, "Quit", "quit")
	_add_keys()
	sel = 0
	refresh()


## The theme card: a row a theme (swatch, name, what it serves), then Back. The
## theme picked last time is chosen to start with.
func show_themes(last := "") -> void:
	_clear()
	themes_open = true
	difficulty_open = false
	var head := hud._label(_box, 26, "Which restaurant?")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if last == "":
		last = hud.game.session.remembered_theme()
	sel = 0
	for id: String in Scenery.THEMES:
		var t: Dictionary = Scenery.THEMES[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		_box.add_child(row)
		var sw := Swatch.new(id)
		row.add_child(sw)
		var b := _add_button(row, "%s\n%s" % [t.name, t.line], "theme:" + id, row)
		b.add_theme_font_size_override("font_size", 20)
		b.custom_minimum_size.x = 250
		sw.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				b.pressed.emit())
		if id == last:
			sel = buttons.size() - 1
		theme_ids.append(id)
	_add_button(_box, "Back", "back")
	_add_keys()
	refresh()


## The difficulty card: a row a difficulty (name, then its goals in plain words), then Back.
## The difficulty picked last time is chosen to start with. The theme waits in kept_theme.
func show_difficulty() -> void:
	_clear()
	themes_open = false
	difficulty_open = true
	var head := hud._label(_box, 26, "How hard?")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var last: String = hud.game.goals.remembered_difficulty()
	sel = 0
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_box.add_child(row)
	for id: String in Goals.DIFFICULTIES:
		var g := Goals.new(id)
		var lines: Array[String] = [id.capitalize()]
		for goal in g.goals():
			lines.append(g.label(goal))
		var b := _add_button(row, "\n".join(lines), "difficulty:" + id)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 0
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if id == last:
			sel = buttons.size() - 1
		difficulty_ids.append(id)
	_difficulty_row = row
	_add_button(_box, "Back", "back")
	_add_keys()
	refresh()


## Back from a card: the difficulty card returns to the themes (that theme chosen), the theme card to the title.
func back() -> void:
	if difficulty_open:
		show_themes(kept_theme)
	else:
		show_main()


func _add_keys() -> void:
	_keys = hud._label(_box, 15)
	_keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_keys.modulate.a = 0.7


## Sizes the buttons and rewords the key line for the device in use.
func refresh() -> void:
	var touch := hud._mode() == "touch"
	var vw := size.x if size.x > 0.0 or not is_inside_tree() else get_viewport_rect().size.x
	var narrow := vw < 600.0
	var font := 20 if not narrow else 15
	if _difficulty_row != null:
		# One shared height for the columns: the tallest text, so nothing overflows.
		var most := 0
		for i in difficulty_ids.size():
			most = maxi(most, buttons[i].text.count("\n") + 1)
		for i in difficulty_ids.size():
			buttons[i].add_theme_font_size_override("font_size", font)
			buttons[i].custom_minimum_size.y = (font + 6.0) * most + 28.0
		# Widen the card for three columns, but never past the viewport less a margin.
		_card.custom_minimum_size.x = clampf(780.0, 360.0, maxf(300.0, vw - 24.0))
	else:
		_card.custom_minimum_size.x = 360.0
	for b in buttons:
		if b.get_parent() == _difficulty_row and _difficulty_row != null:
			continue
		var lines := b.text.count("\n") + 1
		b.custom_minimum_size.y = (72.0 if touch else 52.0) * (1.4 if lines == 2 else 1.0) if lines < 3 else (24.0 * lines + 28.0)
	_keys.visible = not touch
	if themes_open or difficulty_open:
		_keys.text = "%s choose     %s pick     %s back" % [hud._g("browse"), hud._g("use"), hud._g("back")]
	else:
		_keys.text = "%s choose     %s press     %s settings" % [hud._g("browse"), hud._g("use"), hud._g("options")]
	_frame.queue_redraw()


func _process(_delta: float) -> void:
	_frame.queue_redraw()   # follows the buttons as the layout settles


func pick(i: int) -> void:
	i = clampi(i, 0, buttons.size() - 1)
	if i != sel:
		hud.game.audio.sfx("tick")
	sel = i
	_frame.queue_redraw()


## Left or right on the difficulty card: the next column, wrapping. Back is not a column.
func _step_column(d: int) -> void:
	if sel < difficulty_ids.size():
		pick(posmod(sel + d, difficulty_ids.size()))


## One key press: up and down choose, E, Space or Enter press. The controller
## sends these too (d-pad, A). Returns whether the key was used.
func key(k: int, echo := false) -> bool:
	if k in [KEY_UP, KEY_W]:
		pick(posmod(sel - 1, buttons.size()))
	elif k in [KEY_DOWN, KEY_S]:
		pick(posmod(sel + 1, buttons.size()))
	elif k in [KEY_LEFT, KEY_A] and difficulty_open:
		_step_column(-1)
	elif k in [KEY_RIGHT, KEY_D] and difficulty_open:
		_step_column(1)
	elif echo:
		return false
	elif k in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		buttons[sel].pressed.emit()
	elif k == KEY_ESCAPE and (themes_open or difficulty_open):
		back()
	else:
		return false
	return true


## One action from any player's device (see Controls and game.coop.act): up and down
## pick a button, use or confirm presses it.
func action(a: String, echo := false) -> bool:
	match a:
		"up":
			pick(posmod(sel - 1, buttons.size()))
		"down":
			pick(posmod(sel + 1, buttons.size()))
		"left", "right":
			if not difficulty_open:
				return false
			_step_column(-1 if a == "left" else 1)
		"use", "confirm":
			if echo:
				return false
			buttons[sel].pressed.emit()
		"back":
			if echo or not (themes_open or difficulty_open):
				return false
			back()
		_:
			return false
	return true


func press_id(id: String) -> void:
	match id:
		"continue":
			hud.game.session.continue_game()
		"play":
			hud.game.session.play()
		"settings":
			hud.options_ui.toggle_options()
		"quit":
			hud.game.session.quit_game()
		"back":
			back()
		_:
			if id.begins_with("theme:"):
				kept_theme = id.trim_prefix("theme:")
				show_difficulty()
			elif id.begins_with("difficulty:"):
				hud.game.goals.choose_difficulty(id.trim_prefix("difficulty:"))
				hud.game.session.choose_theme(kept_theme)


## A little picture of a theme's room: the back wall with its cutaway stripe over
## the kitchen's chequered tiles and the dining room's planks, ink-edged.
class Swatch extends Control:
	var theme_id := ""

	func _init(id: String) -> void:
		theme_id = id
		custom_minimum_size = Vector2(92, 70)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		var t: Dictionary = Scenery.THEMES[theme_id]
		var r := Rect2(Vector2.ZERO, size)
		HudWidgets.box(self, Rect2(r.position + Vector2(0, 4), r.size), Hud.SHADOW, 10)
		HudWidgets.box(self, r, Color(t.backdrop), 10, 3, Hud.INK)
		var inner := r.grow(-6)
		var wall_h := inner.size.y * 0.42
		draw_rect(Rect2(inner.position, Vector2(inner.size.x, wall_h)), Color(t.wall))
		draw_rect(Rect2(inner.position + Vector2(0, wall_h - 6), Vector2(inner.size.x, 6)), Color(t.wall_low))
		draw_rect(Rect2(inner.position + Vector2(0, wall_h * 0.45), Vector2(inner.size.x, 4)), Color(t.cut))
		var floor_y := inner.position.y + wall_h
		var floor_h := inner.size.y - wall_h
		var split := inner.size.x * 0.45
		var sq := floor_h / 3.0
		for gy in 3:
			for gx in int(ceil(split / sq)):
				var w := minf(sq, split - gx * sq)
				draw_rect(Rect2(inner.position.x + gx * sq, floor_y + gy * sq, w, sq), Color(t.tile_a if (gx + gy) % 2 == 0 else t.tile_b))
		var planks: Array = t.planks
		var ph := floor_h / 4.0
		for i in 4:
			draw_rect(Rect2(inner.position.x + split, floor_y + i * ph, inner.size.x - split, ph), Color(planks[i % planks.size()]))
		# A window on the back wall, so the swatch reads as a room.
		var win := Rect2(inner.position + Vector2(inner.size.x * 0.6, 5), Vector2(inner.size.x * 0.28, wall_h * 0.5))
		HudWidgets.box(self, win, Color("#bfe3ef"), 3, 2, Hud.INK)
		draw_rect(r.grow(-6), Hud.INK, false, 2.0)


## The peg-doll logo (sheet 15, bottom left): chunky gold and orange letters
## with an ink outline, peg heads perched on them, on a teal shield with a
## chequered dome and a wooden rim, and a burger at the foot. The "Town Diner"
## banner is left off: the subtitle is not decided.
class Logo extends Control:
	const TEAL := Color("#3f7f86")
	const TEAL_LIGHT := Color("#6aa7a8")
	const GOLD := Color("#f6c445")
	const ORANGE := Color("#f08b3c")
	const SKIN := Color("#f1c8a0")
	const W := 640.0
	const H := 350.0

	func _init() -> void:
		custom_minimum_size = Vector2(W, H)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var burger := HudWidgets.Icon.new("burger", 76, false)
		burger.position = Vector2(W / 2 - 38, H - 92)
		add_child(burger)

	func _draw() -> void:
		var ink := Hud.INK
		# The dome: a chequered teal half-circle behind the slab.
		var c := Vector2(W / 2, 170)
		var r := 150.0
		draw_circle(c + Vector2(0, 8), r + 6, Hud.SHADOW)
		draw_circle(c, r + 4, ink)
		draw_circle(c, r, TEAL)
		var sq := 22.0
		for gy in range(-7, 1):
			for gx in range(-7, 7):
				if (gx + gy) % 2 == 0:
					continue
				var p := c + Vector2(gx * sq, gy * sq)
				var inside := true
				for corner in [Vector2.ZERO, Vector2(sq, 0), Vector2(0, sq), Vector2(sq, sq)]:
					inside = inside and (p + corner).distance_to(c) < r - 16
				if inside:
					draw_rect(Rect2(p, Vector2(sq, sq)), TEAL_LIGHT)
		draw_arc(c, r - 12, 0, TAU, 64, Color(Hud.CREAM, 0.55), 3.0, true)
		# The slab: wood rim under a teal face, both ink-edged.
		var slab := Rect2(18, 136, W - 36, 150)
		HudWidgets.box(self, Rect2(slab.position + Vector2(0, 16), slab.size), Hud.SHADOW, 34)
		HudWidgets.box(self, Rect2(slab.position + Vector2(0, 10), slab.size), Hud.WOOD, 34, 4, ink)
		HudWidgets.box(self, slab, TEAL, 34, 4, ink)
		# The letters, each bobbing a little, gold and orange in turn.
		var font: Font = Hud.lettering()
		var word := "REGULARS"
		var fs := 150
		var widths: Array[float] = []
		var total := 0.0
		for ch in word:
			var w := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			widths.append(w)
			total += w - 4.0
		var k := minf(1.0, (W - 90.0) / total)
		var x := (W - total * k) / 2.0
		var tops: Array[Vector2] = []
		for i in word.length():
			var bob := sin(i * 1.9) * 7.0
			var tilt := sin(i * 2.3) * 0.07
			var at := Vector2(x + widths[i] * k / 2.0, 262 + bob)
			tops.append(at + Vector2(0, -fs * 0.72 * k))
			draw_set_transform(at, tilt, Vector2(k, k))
			var o := Vector2(-widths[i] / 2.0, 0)
			draw_string_outline(font, o + Vector2(0, 9), word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 22, Hud.SHADOW)
			draw_string_outline(font, o, word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 20, ink)
			draw_string(font, o + Vector2(0, 4), word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, (GOLD if i % 2 == 0 else ORANGE).darkened(0.18))
			draw_string(font, o, word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, GOLD if i % 2 == 0 else ORANGE)
			draw_set_transform(Vector2.ZERO)
			x += (widths[i] - 4.0) * k
		# The regulars on top: the chef, two guests with buns, one in a red cap.
		_head(tops[0] + Vector2(-6, -4), "chef")
		_head(tops[2] + Vector2(-4, -2), "bun")
		_head(tops[3] + Vector2(0, -4), "bun_dark")
		_head(tops[7] + Vector2(-2, -4), "cap")

	func _head(p: Vector2, look: String) -> void:
		var ink := Hud.INK
		var r := 21.0
		if look.begins_with("bun"):
			var hair := Color("#6b3f26") if look == "bun" else Color("#3e2a20")
			draw_circle(p + Vector2(0, -r - 6), 11, ink)
			draw_circle(p + Vector2(0, -r - 6), 8.5, hair)
			draw_circle(p, r + 3, ink)
			draw_circle(p, r, hair)
			draw_circle(p + Vector2(0, 5), r - 3, SKIN)
		else:
			draw_circle(p, r + 3, ink)
			draw_circle(p, r, SKIN)
		for s in [-1, 1]:
			draw_circle(p + Vector2(s * 7, 3), 3.0, ink)
			draw_circle(p + Vector2(s * 12, 10), 4.0, Color(Hud.CORAL, 0.45))
		draw_arc(p + Vector2(0, 8), 6, 0.3, PI - 0.3, 10, ink, 2.0, true)
		if look == "chef":
			for b in [Vector2(-12, -r - 16), Vector2(12, -r - 16), Vector2(0, -r - 24)]:
				draw_circle(p + b, 15, ink)
			for b in [Vector2(-12, -r - 16), Vector2(12, -r - 16), Vector2(0, -r - 24)]:
				draw_circle(p + b, 12, Hud.CREAM)
			HudWidgets.box(self, Rect2(p + Vector2(-18, -r - 8), Vector2(36, 15)), Hud.CREAM, 3, 3, ink)
		elif look == "cap":
			var dome := PackedVector2Array()
			for i in 17:
				dome.append(p + Vector2(0, -4) + Vector2.from_angle(PI + PI * i / 16.0) * (r + 3))
			draw_colored_polygon(dome, ink)
			dome = PackedVector2Array()
			for i in 17:
				dome.append(p + Vector2(0, -4) + Vector2.from_angle(PI + PI * i / 16.0) * r)
			draw_colored_polygon(dome, Color("#d9503f"))
			HudWidgets.box(self, Rect2(p + Vector2(-r - 4, -9), Vector2(2 * r + 20, 9)), Color("#b8402f"), 4, 3, ink)

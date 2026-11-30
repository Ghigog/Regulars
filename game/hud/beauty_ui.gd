class_name HudBeauty
extends RefCounted
## The beauty plaque of the night build view (sheet 14): a cream paper tag on wood showing the
## grade, a bar to the next grade and "Prices x1.5". It follows game.decor.beauty_points()
## (see refresh, called from Hud._process); a change pops the number, a new grade stamps it.

var hud: Hud
var plaque: HudWidgets.Sheet
var _grade: Label
var _points: Label
var _mult: Label
var _bar: Control
var _stamp: Label
var _shown := -1
var _shown_grade := -1
var _fill := 0.0   # 0..1 of the way to the next grade (1 at the top)
var _tween: Tween


func _init(hud_: Hud) -> void:
	hud = hud_


func is_open() -> bool:
	return plaque != null


func show_plaque() -> void:
	if plaque != null:
		return
	plaque = HudWidgets.Sheet.new("paper", 14, 8)
	plaque.anchor_left = 0.5
	plaque.anchor_right = 0.5
	plaque.grow_horizontal = Control.GROW_DIRECTION_BOTH
	plaque.offset_top = 14.0
	hud.root.add_child(plaque)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	plaque.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	col.add_child(head)
	_grade = hud._label(head, 22)
	_grade.add_theme_color_override("font_color", Hud.INK)
	_points = hud._label(head, 18)
	_points.add_theme_color_override("font_color", Hud.INK)
	_points.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_points.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_bar = Control.new()
	_bar.custom_minimum_size = Vector2(190, 10)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.draw.connect(_draw_bar)
	col.add_child(_bar)
	_mult = hud._label(col, 16)
	_mult.add_theme_color_override("font_color", Hud.INK)
	_stamp = hud._label(plaque, 20, "")
	_stamp.top_level = true
	_stamp.visible = false
	_stamp.add_theme_color_override("font_color", Hud.CORAL)
	plaque.pivot_offset = Vector2(100, 30)
	_shown = -1
	_shown_grade = -1
	refresh()


func hide_plaque() -> void:
	if _tween:
		_tween.kill()
	if plaque:
		plaque.queue_free()
	plaque = null


## Compares the points with the shown ones; called every frame while the build view is open.
func refresh() -> void:
	if plaque == null:
		return
	var pts: int = hud.game.decor.beauty_points()
	if pts == _shown:
		return
	var g := Beauty.grade_for(pts)
	var first := _shown < 0
	var up: bool = int(g.index) > _shown_grade and _shown_grade >= 0
	_shown = pts
	_shown_grade = int(g.index)
	_grade.text = String(g.name)
	var nxt := int(g.next)
	_points.text = "%d / %d" % [pts, nxt] if nxt >= 0 else "%d" % pts
	_fill = 1.0 if nxt < 0 else float(pts - int(g.floor)) / float(nxt - int(g.floor))
	_bar.queue_redraw()
	_mult.text = "Prices x%s" % String.num(Beauty.mult_for(pts), 2).trim_suffix("0").trim_suffix(".0").trim_suffix(".")
	if first:
		return
	_pop()
	if up:
		_stamp_grade(String(g.name))


## Soft scale pop, as receipt_ui._pop_in.
func _pop() -> void:
	plaque.pivot_offset = plaque.size / 2.0
	plaque.scale = Vector2(1.08, 1.08)
	if _tween:
		_tween.kill()
	_tween = plaque.create_tween()
	_tween.tween_property(plaque, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The coral grade stamp: tilted, pressing in from 1.3x, with a chime (the "ding", pitched up).
func _stamp_grade(grade: String) -> void:
	hud.game.audio.sfx("ding", 0.02, 1.5)
	var s := _stamp
	s.text = grade.to_upper() + "!"
	s.visible = true
	s.reset_size()
	s.position = plaque.global_position + plaque.size - s.size * 0.9 - Vector2(8, 0)
	s.pivot_offset = s.size / 2.0
	s.rotation = deg_to_rad(-10.0)
	s.scale = Vector2(1.3, 1.3)
	s.modulate.a = 0.0
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(s, "modulate:a", 1.0, 0.1)
	tw.tween_interval(1.2)
	tw.tween_property(s, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): s.visible = false)


func _draw_bar() -> void:
	var r := Rect2(Vector2.ZERO, _bar.size)
	_bar.draw_rect(r, Hud.WOOD.darkened(0.2))
	_bar.draw_rect(Rect2(r.position, Vector2(r.size.x * _fill, r.size.y)), Hud.CORAL)
	_bar.draw_rect(r, Hud.INK, false, 1.5)

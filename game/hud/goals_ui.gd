class_name HudGoals
extends RefCounted
## The goals card of the build night: one row per goal of the run's difficulty, its progress
## ("Seats 7/10") or a tick once met. Hung under the reputation board, clear of the calendar,
## money tag and toast. Rebuilt only when a number changes.

const NAMES := {Goals.STARS: "Stars", Goals.SEATS: "Seats", Goals.AT_ONCE: "Most at once", Goals.REP: "Reputation"}
const TEXT := 20
const TOP := 160.0   # where the guest card hangs, under the board

var hud: Hud
var card: HudWidgets.Sheet   # null while shut
var _shown := ""             # what the rows say now


func _init(hud_: Hud) -> void:
	hud = hud_


## The rows' words, one per goal: {id, text, done}.
func rows() -> Array[Dictionary]:
	var g: Goals = hud.game.goals_state
	var out: Array[Dictionary] = []
	for id in g.goals():
		var p := g.progress(id)
		out.append({"id": id, "done": g.is_ticked(id), "text": "%s %d/%d" % [NAMES[id], p.x, p.y]})
	return out


## Every status update: shown in BUILD, shut otherwise, redrawn only when it reads differently.
func refresh() -> void:
	if hud.game.phase != Game.Phase.BUILD or hud.build_bar == null:
		close()
		return
	var list := rows()
	var key := str(list)
	if card != null and is_instance_valid(card) and key == _shown:
		return
	close()
	_shown = key
	card = HudWidgets.Sheet.new("paper", 14, 10)
	card.anchor_left = 1.0
	card.anchor_right = 1.0
	card.offset_left = -246
	card.offset_right = -22
	card.offset_top = TOP
	hud.root.add_child(card)
	hud.root.move_child(card, hud.build_bar.get_index())   # under the shop tray and the screens
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	for r in list:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		box.add_child(row)
		row.add_child(HudWidgets.Icon.new("star", TEXT + 6, false))
		var l := hud._label(row, TEXT, r.text)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if r.done:
			l.text = NAMES[r.id]
			row.add_child(Tick.new(TEXT + 4))


func close() -> void:
	if card != null and is_instance_valid(card):
		card.queue_free()
	card = null
	_shown = ""


## A hand-drawn ink tick in a mint ring, for a goal that is met.
class Tick extends Control:
	func _init(px: float) -> void:
		custom_minimum_size = Vector2(px, px)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size / 2.0
		var r := minf(size.x, size.y) / 2.0
		draw_circle(c, r, Color("#7fbf8a"))
		draw_arc(c, r - 1.0, 0.0, TAU, 24, Hud.INK, 2.0, true)
		draw_polyline(PackedVector2Array([c + Vector2(-0.42, 0.0) * r, c + Vector2(-0.1, 0.34) * r, c + Vector2(0.46, -0.32) * r]), Hud.INK, 3.0, true)

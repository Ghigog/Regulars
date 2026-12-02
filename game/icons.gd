class_name Icons
extends RefCounted
## Flat cut-out artwork shared by the world effects (Fx) and the interface (Hud).
## An icon is a list of [outline, colour] layers in a unit square (y up, about
## -1..1). Effects are four such frames (style guide, sheets 13 and 14).

const INK := "#3a2c22"
const CREAM := "#fff6e6"
const GOLD := "#f2b632"
const GOLD_DARK := "#c98a1b"
const GREEN := "#7fbf6a"
const RED := "#e83d36"
const CORAL := "#ee7560"
const TEAL := "#6fc0c4"

static var _cache := {}


static func ell(x: float, y: float, rx: float, ry := -1.0, a0 := 0.0, a1 := 360.0, n := 20) -> PackedVector2Array:
	if ry < 0.0:
		ry = rx
	var pts := PackedVector2Array()
	var full := is_equal_approx(a1 - a0, 360.0)
	for i in (n if full else n + 1):
		var a := deg_to_rad(lerpf(a0, a1, float(i) / n))
		pts.append(Vector2(x + cos(a) * rx, y + sin(a) * ry))
	return pts


static func rect(x: float, y: float, w: float, h: float, turn := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for c: Vector2 in [Vector2(-w, -h), Vector2(w, -h), Vector2(w, h), Vector2(-w, h)]:
		pts.append(Vector2(x, y) + (c / 2.0).rotated(turn))
	return pts


static func star(x: float, y: float, r: float, points := 4, inner := 0.4, turn := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in points * 2:
		var a := PI * i / points + turn
		pts.append(Vector2(x, y) + Vector2(sin(a), cos(a)) * (r if i % 2 == 0 else r * inner))
	return pts


static func _blob(out: Array, circles: Array, col: String, rim := 0.0, rim_col := INK) -> void:
	if rim > 0.0:
		for c: Array in circles:
			out.append([ell(c[0], c[1], c[2] + rim), rim_col])
	for c: Array in circles:
		out.append([ell(c[0], c[1], c[2]), col])


static func _moved(layers: Array, by: Vector2, scale := 1.0) -> Array:
	var out: Array = []
	for l: Array in layers:
		var pts := PackedVector2Array()
		for p: Vector2 in l[0]:
			pts.append(p * scale + by)
		out.append([pts, l[1]])
	return out


## A convex outline pushed out from its centre, for an ink rim.
static func _grown(pts: PackedVector2Array, by: float) -> PackedVector2Array:
	var c := Vector2.ZERO
	for p: Vector2 in pts:
		c += p
	c /= pts.size()
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(p + (p - c).normalized() * by)
	return out


## The drawing for a desk duty (a tool on a job post): the tool line's job icon, or its own.
static func duty_icon(duty: String) -> String:
	match duty:
		"stove", "char_grill":
			return "job_grill"
		"fryer":
			return "job_fry"
		"pot":
			return "job_boil"
		"board":
			return "job_chop"
		"slicer":
			return "job_slice"
		"grater":
			return "job_grate"
		"bread_knife":
			return "job_saw"
		"juicer":
			return "job_juice"
		"blender":
			return "job_blend"
		"steamer":
			return "job_steam"
		"fountain", "coffee_machine", "wine_barrel", "beer_tap":
			return "job_pour"
		"assemble":
			return "food"
		"take_orders":
			return "order"
		"serve_tables":
			return "tray"
		"clear_tables":
			return "duty_clear"
		"till":
			return "duty_till"
		"bin":
			return "duty_bin"
		"sink":
			return "duty_sink"
		"mop":
			return "duty_mop"
		"sponge":
			return "duty_sponge"
		"scraper":
			return "duty_scraper"
		"spill_kit":
			return "duty_spill"
	return ""


## The icon id for a menu item: its ingredients, drawn as a little stack.
static func dish_id(item: Dictionary) -> String:
	return "dish:" + ",".join(PackedStringArray(item.ingredients))


## A menu item as a flat icon, readable at 20 px: a drink is a cup in its colour;
## anything else is its ingredients as bands, bread as a dome on top and a heel
## below, everything else as a layer in its prepped colour.
static func _dish(ings: Array) -> Array:
	var o: Array = []
	if ings.is_empty():
		return o
	if Pantry.is_drink(ings[0]) and Pantry.ITEMS[ings[0]].shape == "glass":
		# A stemmed wine glass: an ink bowl with the wine in it, a stem and a foot.
		var wine: String = Pantry.ITEMS[ings[0]].prepped
		o.append([ell(0, 0.3, 0.68, 0.7, 180, 360), INK])
		o.append([rect(0, 0.56, 1.36, 0.56), INK])
		o.append([ell(0, 0.3, 0.54, 0.56, 180, 360), "#eef6f4"])
		o.append([rect(0, 0.54, 1.08, 0.48), "#eef6f4"])
		o.append([ell(0, 0.34, 0.54, 0.56, 180, 360), wine])
		o.append([rect(0, -0.55, 0.26, 0.5), INK])
		o.append([rect(0, -0.84, 1.04, 0.24), INK])
		o.append([rect(0, -0.55, 0.1, 0.46), "#eef6f4"])
		o.append([rect(0, -0.84, 0.88, 0.1), "#eef6f4"])
		o.append([rect(-0.32, 0.5, 0.1, 0.34, 0.15), CREAM])
		return o
	if Pantry.is_drink(ings[0]):
		var col: String = Pantry.ITEMS[ings[0]].prepped
		o.append([PackedVector2Array([Vector2(-0.62, 0.7), Vector2(0.62, 0.7), Vector2(0.46, -0.9), Vector2(-0.46, -0.9)]), INK])
		o.append([PackedVector2Array([Vector2(-0.5, 0.6), Vector2(0.5, 0.6), Vector2(0.37, -0.8), Vector2(-0.37, -0.8)]), CORAL])
		o.append([PackedVector2Array([Vector2(-0.47, 0.4), Vector2(0.47, 0.4), Vector2(0.4, -0.25), Vector2(-0.4, -0.25)]), col])
		o.append([rect(0.18, 0.86, 0.12, 0.6, -0.3), CREAM])
		return o
	if Pantry.is_bread(ings[0]) and Pantry.ITEMS[ings[0]].shape == "roll" and ings.size() > 1:
		return _long_roll(ings)
	ings = ings.duplicate()
	if ings.size() > 1 and Pantry.is_bread(ings[0]) and ings.count(ings[0]) == 1:
		ings.append(ings[0])   # one bread wraps the stack: a heel below and a dome on top
	var n := ings.size()
	var h := 1.5 / maxf(n, 2.0)
	var y := -0.75
	for k in n:
		var info: Dictionary = Pantry.ITEMS[ings[k]]
		var col: String = info.prepped
		var w := 1.7 - 0.12 * absf(k - (n - 1) / 2.0)
		if Pantry.is_bread(ings[k]) and k == n - 1 and n > 1:
			o.append([ell(0, y, w / 2.0, h * 1.6, 0, 180), INK])
			o.append([ell(0, y + 0.04, w / 2.0 - 0.08, h * 1.6 - 0.08, 0, 180), col])
		else:
			o.append([rect(0, y + h / 2.0, w + 0.12, h + 0.08), INK])
			o.append([rect(0, y + h / 2.0, w, h - 0.04), col])
		y += h
	return o


## A dish in a bread roll, seen side on so it never reads as a burger: the back crust
## with scored lines, the fillings lying across it and poking out at both ends (a fish
## as a fish, tail and all), then the front of the roll over their lower half.
static func _long_roll(ings: Array) -> Array:
	var o: Array = []
	var crust: String = Pantry.ITEMS[ings[0]].prepped
	var fill: Array = []
	for id: String in ings:
		if not Pantry.is_bread(id):
			fill.append(id)
	o.append([ell(0, -0.22, 0.82, 0.76, 0, 180), INK])
	o.append([ell(0, -0.18, 0.74, 0.68, 0, 180), crust])
	for k in 3:
		o.append([rect(-0.34 + 0.34 * k, 0.36, 0.07, 0.26, 0.5), "#a8692f"])
	var n := fill.size()
	for k in n:
		var id: String = fill[n - 1 - k]
		var col: String = Pantry.ITEMS[id].prepped
		var y := 0.02 + 0.16 * (n - 1 - k) - 0.08 * (n - 1)
		if Pantry.ITEMS[id].tags.has("fish"):
			o.append([ell(0.1, y, 0.92, 0.36), INK])
			o.append([PackedVector2Array([Vector2(-0.7, y), Vector2(-1.1, y + 0.38), Vector2(-1.1, y - 0.38)]), INK])
			o.append([ell(0.1, y, 0.84, 0.28), col])
			o.append([PackedVector2Array([Vector2(-0.68, y), Vector2(-1.02, y + 0.28), Vector2(-1.02, y - 0.28)]), col])
			o.append([ell(0.72, y + 0.08, 0.07), INK])
		else:
			o.append([rect(0, y, 1.94, 0.24), INK])
			o.append([rect(0, y, 1.84, 0.16), col])
	o.append([ell(0, -0.2, 0.84, 0.5, 180, 360), INK])
	o.append([ell(0, -0.2, 0.76, 0.42, 180, 360), crust])
	o.append([rect(-0.3, -0.42, 0.5, 0.08), "#e8b878"])
	return o


static func icon(id: String) -> Array:
	if _cache.has(id):
		return _cache[id]
	var o: Array = []
	if id.begins_with("dish:"):
		o = _dish(Array(id.trim_prefix("dish:").split(",", false)))
		_cache[id] = o
		return o
	match id:
		"burger":
			o.append([ell(0, -0.42, 0.78, 0.36, 180, 360), "#e6a542"])
			o.append([rect(0, -0.3, 1.56, 0.26), "#e6a542"])
			o.append([rect(0, -0.1, 1.74, 0.3), "#7a3b22"])
			o.append([PackedVector2Array([Vector2(-0.84, 0.05), Vector2(-0.5, -0.22), Vector2(-0.1, 0.05), Vector2(0.3, -0.22), Vector2(0.84, 0.05), Vector2(0.84, 0.16), Vector2(-0.84, 0.16)]), "#ffd452"])
			o.append([rect(0, 0.2, 1.86, 0.17), "#6fbf5f"])
			o.append([ell(0, 0.26, 0.8, 0.62, 0, 180), "#e6a542"])
		"food":
			o = _moved(icon("burger"), Vector2.ZERO, 1.0)
		"tray":  # a wooden tray seen from the front: a rimmed board
			o.append([rect(0, -0.25, 2.0, 0.62), INK])
			o.append([rect(0, -0.25, 1.82, 0.46), "#c98f58"])
			o.append([rect(0, -0.05, 1.82, 0.1), "#7a5235"])
			o.append([ell(-0.35, 0.25, 0.42, 0.3, 0, 180), "#f6efe0"])
		"order":  # waiting to order: an order pad with a coral binding and a pencil
			o.append([rect(-0.12, -0.04, 1.36, 1.72, -0.1), INK])
			o.append([rect(-0.12, -0.08, 1.12, 1.48, -0.1), CREAM])
			o.append([rect(-0.06, 0.62, 1.24, 0.32, -0.1), CORAL])
			for i in 3:
				o.append([rect(-0.2 + i * 0.03, 0.2 - i * 0.34, 0.74 - i * 0.18, 0.13, -0.1), INK])
			var pen := PackedVector2Array([Vector2(0.98, 0.62), Vector2(1.12, 0.5), Vector2(0.4, -0.5), Vector2(0.26, -0.38)])
			o.append([_grown(pen, 0.07), INK])
			o.append([pen, GOLD])
			o.append([PackedVector2Array([Vector2(0.26, -0.38), Vector2(0.4, -0.5), Vector2(0.2, -0.7)]), INK])
		"bill":  # ready to pay (PRD 11): a torn-edged paper slip, lines on it, a gold coin
			var slip := PackedVector2Array([Vector2(-0.62, 0.92), Vector2(0.5, 0.92), Vector2(0.5, -0.62)])
			for k in 7:   # the torn bottom edge, right to left
				slip.append(Vector2(0.5 - (k + 1) * 0.16, -0.62 - (0.16 if k % 2 == 0 else 0.0)))
			slip.append(Vector2(-0.62, -0.62))
			o.append([_grown(slip, 0.11), INK])
			o.append([slip, CREAM])
			for i in 3:
				o.append([rect(-0.18 + i * 0.04, 0.6 - i * 0.34, 0.66 - i * 0.12, 0.12), INK])
			o.append([ell(0.52, -0.5, 0.42), INK])
			o.append([ell(0.52, -0.5, 0.31), GOLD])
			o.append([rect(0.52, -0.5, 0.08, 0.3), INK])
		"purse":  # left without paying (PRD 11): an open coin purse, empty, clasp apart
			o.append([ell(0, -0.2, 0.92, 0.72, 180, 360), INK])
			o.append([rect(0, -0.12, 1.84, 0.2), INK])
			o.append([ell(0, -0.2, 0.78, 0.58, 180, 360), CORAL])
			o.append([rect(0, -0.12, 1.6, 0.08), CORAL])
			for side in [-1.0, 1.0]:   # the clasp's two halves, swung open
				var arm := PackedVector2Array([Vector2(side * 0.72, -0.02), Vector2(side * 0.84, 0.06), Vector2(side * 0.44, 0.7), Vector2(side * 0.32, 0.62)])
				o.append([_grown(arm, 0.05), INK])
				o.append([arm, GOLD])
				o.append([ell(side * 0.4, 0.72, 0.13), GOLD])
		"warning":  # a gold road-sign triangle with an ink rim and a bold "!"
			o.append([PackedVector2Array([Vector2(0, 1.0), Vector2(-1.05, -0.82), Vector2(1.05, -0.82)]), INK])
			o.append([PackedVector2Array([Vector2(0, 0.74), Vector2(-0.8, -0.66), Vector2(0.8, -0.66)]), GOLD])
			o.append([rect(0, 0.06, 0.2, 0.62), INK])
			o.append([ell(0, -0.44, 0.12), INK])
		"move":  # four ink arrows from a gold middle: pick it up and carry it (review, item 4)
			for k in 4:
				var a := k * PI / 2.0
				var d := Vector2.from_angle(a)
				var s := d.orthogonal()
				o.append([PackedVector2Array([d * 1.0, d * 0.5 + s * 0.38, d * 0.5 - s * 0.38]), INK])
				o.append([rect(d.x * 0.3, d.y * 0.3, 0.6 if k % 2 == 0 else 0.22, 0.22 if k % 2 == 0 else 0.6), INK])
			o.append([ell(0, 0, 0.3), GOLD])
		"zzz":
			for i in 3:
				o.append([ell(-0.62 + i * 0.36, -0.55, 0.14), INK])
			for z: Array in [[-0.3, 0.05, 0.3], [0.38, 0.5, 0.42]]:
				var s: float = z[2]
				var c := Vector2(z[0], z[1])
				o.append([rect(c.x, c.y + s * 0.8, s * 2, s * 0.42), INK])
				o.append([rect(c.x, c.y - s * 0.8, s * 2, s * 0.42), INK])
				o.append([PackedVector2Array([c + Vector2(s * 0.4, s), c + Vector2(s, s), c + Vector2(-s * 0.4, -s), c + Vector2(-s, -s)]), INK])
		"ick", "gross":
			# Sheet 13: wavy stink lines; the stronger stage adds a third and a puff.
			var lines := [-0.42, 0.18] if id == "ick" else [-0.6, -0.12, 0.36]
			for x0: float in lines:
				for k in 9:
					o.append([ell(x0 + 0.13 * sin(k * 0.95), -0.7 + k * 0.17, 0.105), "#6f9f3f"])
			if id == "gross":
				_blob(o, [[0.52, 0.55, 0.2], [0.72, 0.42, 0.16], [0.6, 0.72, 0.14]], GREEN)
		"stink":  # sheet 14: a green cloud on a darker base, fumes inside
			_blob(o, [[-0.35, -0.3, 0.42], [0.2, -0.4, 0.5], [0.5, -0.05, 0.36]], "#6f8f3a")
			_blob(o, [[-0.35, -0.1, 0.42], [0.2, -0.2, 0.5], [0.5, 0.15, 0.36], [-0.05, 0.3, 0.46]], GREEN)
			for x0: float in [-0.3, 0.02, 0.34]:
				for k in 5:
					o.append([ell(x0 + 0.06 * sin(k * 1.4), -0.22 + k * 0.11, 0.05), "#4c8f3f"])
		# The jobs a tool does (PRD 8.3), each its own silhouette for the upgrade tree.
		"job_grill":  # a frying pan, handle to the right
			o.append([rect(0.62, 0.0, 0.8, 0.18), "#7a4a2a"])
			o.append([ell(-0.22, 0.0, 0.66), "#2b2f31"])
			o.append([ell(-0.22, 0.03, 0.5), "#5a5f63"])
		"job_fry":  # a wire basket in golden oil, its handle up
			o.append([rect(0.0, -0.5, 1.6, 0.42), "#e8b04e"])
			o.append([rect(0.0, -0.12, 1.2, 0.86), "#c9d0d1"])
			for x: float in [-0.3, 0.0, 0.3]:
				o.append([rect(x, -0.12, 0.08, 0.7), "#5a5f63"])
			o.append([rect(0.0, 0.48, 0.14, 0.5), "#2b2f31"])
		"job_boil":  # a stock pot with two handles, bubbles rising
			o.append([rect(0.0, -0.25, 1.3, 1.0), "#c9d0d1"])
			o.append([rect(0.0, 0.28, 1.5, 0.14), "#7d8a8f"])
			for x: float in [-0.82, 0.82]:
				o.append([rect(x, 0.05, 0.22, 0.14), "#5a5f63"])
			for b_: Array in [[-0.25, 0.6, 0.14], [0.15, 0.75, 0.1], [0.35, 0.55, 0.12]]:
				o.append([ell(b_[0], b_[1], b_[2]), "#8fc3cf"])
		"job_chop":  # a big kitchen knife on the slant
			o.append([PackedVector2Array([Vector2(-0.85, -0.55), Vector2(0.25, 0.25), Vector2(0.4, 0.05), Vector2(-0.6, -0.75)]), "#dfe6e7"])
			o.append([rect(0.6, 0.38, 0.6, 0.24, 0.65), "#7a4a2a"])
		"job_slice":  # a slicer's round blade on its coral foot
			o.append([rect(0.0, -0.65, 1.6, 0.36), "#ee7560"])
			o.append([ell(0.0, 0.15, 0.72), "#dfe6e7"])
			o.append([ell(0.0, 0.15, 0.2), "#5a5f63"])
		"job_grate":  # a box grater with its handle, rows of holes (PRD 8.6)
			o.append([rect(0.0, 0.82, 0.8, 0.16), "#5a5f63"])
			o.append([PackedVector2Array([Vector2(-0.62, -0.85), Vector2(0.62, -0.85), Vector2(0.42, 0.7), Vector2(-0.42, 0.7)]), "#c9d0d1"])
			for r in 4:
				for c in 3:
					o.append([ell(-0.3 + c * 0.3, -0.55 + r * 0.36, 0.08), "#5a5f63"])
		"job_saw":  # a long bread knife, its teeth down
			o.append([rect(-0.15, 0.0, 1.5, 0.36), "#dfe6e7"])
			for k in 6:
				var x := -0.85 + k * 0.25
				o.append([PackedVector2Array([Vector2(x, -0.17), Vector2(x + 0.25, -0.17), Vector2(x + 0.125, -0.36)]), "#dfe6e7"])
			o.append([rect(0.82, 0.02, 0.42, 0.3), "#7a4a2a"])
		"job_juice":  # half an orange on a reamer's cone
			o.append([rect(0.0, -0.72, 1.6, 0.26), "#c9d0d1"])
			o.append([PackedVector2Array([Vector2(-0.45, -0.58), Vector2(0.45, -0.58), Vector2(0.0, 0.0)]), "#eef3f4"])
			o.append([ell(0.0, 0.05, 0.78, 0.78, 0, 180, 16), "#f28a1e"])
			o.append([ell(0.0, 0.05, 0.6, 0.6, 0, 180, 16), "#f9c46b"])
		"job_blend":  # a blender's jug on its base, pink to the top
			o.append([rect(0.0, -0.72, 1.1, 0.4), "#3d4a4f"])
			o.append([PackedVector2Array([Vector2(-0.38, -0.5), Vector2(0.38, -0.5), Vector2(0.6, 0.72), Vector2(-0.6, 0.72)]), "#dff0f2"])
			o.append([PackedVector2Array([Vector2(-0.32, -0.42), Vector2(0.32, -0.42), Vector2(0.5, 0.45), Vector2(-0.5, 0.45)]), "#f4b3c4"])
			o.append([rect(0.0, 0.8, 1.3, 0.18), "#2b2f31"])
		"job_steam":  # a bamboo basket with puffs of steam over it
			o.append([rect(0.0, -0.45, 1.6, 0.8), "#d8cb9a"])
			for y: float in [-0.75, -0.15]:
				o.append([rect(0.0, y, 1.64, 0.14), "#7a6a3a"])
			for p_: Vector3 in [Vector3(-0.42, 0.25, 0.22), Vector3(0.05, 0.5, 0.28), Vector3(0.48, 0.3, 0.2)]:
				o.append([ell(p_.x, p_.y, p_.z), "#ffffff"])
		"job_pour":  # a glass with a drink in it
			o.append([PackedVector2Array([Vector2(-0.6, 0.8), Vector2(0.6, 0.8), Vector2(0.42, -0.8), Vector2(-0.42, -0.8)]), "#dff0f2"])
			o.append([PackedVector2Array([Vector2(-0.53, 0.25), Vector2(0.53, 0.25), Vector2(0.42, -0.8), Vector2(-0.42, -0.8)]), "#c0533a"])
		"job_store":  # a slatted crate
			o.append([rect(0.0, 0.0, 1.6, 1.2), "#a8713f"])
			for y: float in [-0.35, 0.05, 0.42]:
				o.append([rect(0.0, y, 1.44, 0.24), "#d9a46a"])
		"job_chill":  # a snowflake: three crossed bars
			for k in 3:
				o.append([rect(0.0, 0.0, 1.7, 0.22, PI * k / 3.0), "#5aa4c4"])
			o.append([ell(0.0, 0.0, 0.24), "#ffffff"])
		# The desk's tools without a job drawing of their own (EPIC-185 T3).
		"duty_till":  # a cash register: a steel body, a cream display, a coral drawer
			o.append([rect(0.0, -0.5, 1.7, 0.66), "#5a5f63"])
			o.append([rect(0.0, -0.58, 1.5, 0.3), "#ee7560"])
			o.append([PackedVector2Array([Vector2(-0.7, -0.2), Vector2(0.7, -0.2), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]), "#c9d0d1"])
			o.append([rect(0.0, 0.7, 0.9, 0.38), "#fff6e6"])
			for x: float in [-0.3, 0.0, 0.3]:
				o.append([rect(x, 0.12, 0.16, 0.14), "#5a5f63"])
		"duty_bin":  # a dull green bin: a lid with a knob, three ribs
			o.append([PackedVector2Array([Vector2(-0.6, 0.55), Vector2(0.6, 0.55), Vector2(0.46, -0.9), Vector2(-0.46, -0.9)]), "#5f7f58"])
			o.append([rect(0.0, 0.62, 1.4, 0.2), "#3f5a3b"])
			o.append([rect(0.0, 0.84, 0.36, 0.14), "#3f5a3b"])
			for x: float in [-0.22, 0.0, 0.22]:
				o.append([rect(x, -0.18, 0.07, 0.88), "#46623f"])
		"duty_sink":  # a steel basin with a tap and foam on the water
			o.append([PackedVector2Array([Vector2(-0.22, 0.2), Vector2(-0.22, 0.85), Vector2(0.15, 0.85), Vector2(0.15, 0.7), Vector2(-0.08, 0.7), Vector2(-0.08, 0.2)]), "#8d979b"])
			o.append([rect(-0.0, -0.45, 1.7, 0.8), "#c9d0d1"])
			o.append([rect(0.0, -0.3, 1.4, 0.48), "#8fc3cf"])
			for b_: Array in [[-0.35, -0.12, 0.2], [0.0, -0.06, 0.24], [0.4, -0.12, 0.17]]:
				o.append([ell(b_[0], b_[1], b_[2]), "#ffffff"])
		"duty_clear":  # a plate with crumbs on a table top, a cream cloth over the edge
			o.append([rect(0.0, -0.45, 1.8, 0.24), "#c98f58"])
			o.append([rect(0.0, -0.7, 1.8, 0.1), "#7a5235"])
			o.append([ell(-0.1, -0.1, 0.78, 0.3), "#f6efe0"])
			o.append([ell(-0.1, -0.06, 0.5, 0.18), "#dcd2bd"])
			for c_: Array in [[-0.3, -0.04], [0.0, 0.0], [0.15, -0.1]]:
				o.append([ell(c_[0], c_[1], 0.06), "#a8703f"])
			o.append([PackedVector2Array([Vector2(0.5, 0.8), Vector2(0.9, 0.5), Vector2(0.9, -0.3), Vector2(0.5, 0.0)]), "#6fc0c4"])
		"duty_mop":  # a bucket on wheels with a mop head standing in it
			o.append([rect(0.0, 0.2, 0.12, 1.5, 0.25), "#7a4a2a"])
			o.append([PackedVector2Array([Vector2(-0.65, 0.1), Vector2(0.65, 0.1), Vector2(0.5, -0.7), Vector2(-0.5, -0.7)]), "#ee7560"])
			o.append([rect(0.0, 0.1, 1.4, 0.16), "#c24f3c"])
			o.append([rect(0.0, -0.35, 0.9, 0.12), "#fff6e6"])
			o.append([ell(-0.4, -0.8, 0.1), "#3a2c22"])
			o.append([ell(0.4, -0.8, 0.1), "#3a2c22"])
		"duty_sponge":  # a yellow sponge with a green scouring side and pores
			o.append([rect(0.0, -0.1, 1.5, 0.9, 0.12), "#f2d24c"])
			o.append([rect(0.0, -0.42, 1.5, 0.3, 0.12), "#6fbf5f"])
			for p_: Array in [[-0.4, 0.12], [0.1, 0.25], [0.45, 0.02], [-0.05, -0.02]]:
				o.append([ell(p_[0], p_[1], 0.08), "#c9a52e"])
		"duty_scraper":  # a steel blade on a wooden handle
			o.append([rect(0.0, 0.5, 0.26, 0.9), "#7a4a2a"])
			o.append([rect(0.0, -0.1, 0.5, 0.2), "#5a5f63"])
			o.append([PackedVector2Array([Vector2(-0.78, -0.2), Vector2(0.78, -0.2), Vector2(0.78, -0.75), Vector2(-0.78, -0.75)]), "#dfe6e7"])
			o.append([rect(0.0, -0.7, 1.56, 0.1), "#8d979b"])
		"duty_spill":  # a red first-aid style kit with a cream cross
			o.append([rect(0.0, -0.1, 1.7, 1.2), "#c24f3c"])
			o.append([rect(0.0, 0.65, 0.6, 0.2), "#7a2f22"])
			o.append([rect(0.0, -0.1, 0.8, 0.26), "#fff6e6"])
			o.append([rect(0.0, -0.1, 0.26, 0.8), "#fff6e6"])
		"chat":  # PRD 10.6: two helpers talking, a cream speech balloon with three ink dots
			o.append([ell(0.0, 0.12, 0.98, 0.7), INK])
			o.append([PackedVector2Array([Vector2(-0.5, -0.38), Vector2(-0.12, -0.42), Vector2(-0.78, -0.92)]), INK])
			o.append([ell(0.0, 0.12, 0.84, 0.56), CREAM])
			o.append([PackedVector2Array([Vector2(-0.44, -0.3), Vector2(-0.2, -0.34), Vector2(-0.62, -0.7)]), CREAM])
			for k in 3:
				o.append([ell(-0.4 + k * 0.4, 0.12, 0.12), INK])
		"mug":  # PRD 10.6: a helper on a break, a coral mug with steam over it
			o.append([rect(0.62, -0.18, 0.5, 0.62), INK])
			o.append([rect(0.62, -0.18, 0.26, 0.36), CREAM])
			o.append([rect(-0.1, -0.3, 1.2, 1.12), INK])
			o.append([rect(-0.1, -0.26, 1.0, 0.96), CORAL])
			o.append([rect(-0.1, 0.12, 1.0, 0.14), CREAM])
			for x0: float in [-0.36, 0.12]:
				for k in 5:
					o.append([ell(x0 + 0.08 * sin(k * 1.3), 0.5 + k * 0.12, 0.07), INK])
		"heart":  # a coral heart with a cream rim
			for pass_: Array in [[1.2, CREAM], [1.0, CORAL]]:
				var k: float = pass_[0]
				o.append([ell(-0.36 * k, 0.25 * k - (k - 1.0) * 0.1, 0.44 * k), pass_[1]])
				o.append([ell(0.36 * k, 0.25 * k - (k - 1.0) * 0.1, 0.44 * k), pass_[1]])
				o.append([PackedVector2Array([Vector2(-0.77 * k, 0.1 * k - (k - 1.0) * 0.1), Vector2(0.77 * k, 0.1 * k - (k - 1.0) * 0.1), Vector2(0, -0.82 * k - (k - 1.0) * 0.1)]), pass_[1]])
			o.append([ell(-0.42, 0.38, 0.13), "#ffc2b4"])
		"coin":  # sheet 14: a thick rim round an embossed crest
			o.append([ell(0, -0.06, 0.94), GOLD_DARK])
			o.append([ell(0, 0.04, 0.9), GOLD])
			o.append([ell(0, 0.04, 0.68), GOLD_DARK])
			o.append([ell(0, 0.0, 0.62), "#f7c948"])
			o.append([PackedVector2Array([Vector2(-0.3, 0.34), Vector2(-0.1, 0.22), Vector2(0, 0.36), Vector2(0.1, 0.22), Vector2(0.3, 0.34), Vector2(0.3, -0.08), Vector2(0, -0.4), Vector2(-0.3, -0.08)]), "#ffe08a"])
		"coins":  # a short stack, for totals
			for i in 3:
				o.append([ell(0.05 * (i % 2), -0.55 + i * 0.36, 0.8, 0.3), GOLD_DARK])
				o.append([ell(0.05 * (i % 2), -0.45 + i * 0.36, 0.8, 0.3), GOLD if i < 2 else "#f7c948"])
		"tip":  # two mint notes and a coin
			for n: Array in [[-0.12, 0.28, 0.2], [-0.02, 0.08, 0.08]]:
				o.append([rect(n[0], n[1], 1.5, 0.84, n[2]), "#f4f1e4"])
				o.append([rect(n[0], n[1], 1.32, 0.66, n[2]), "#bfe3d0"])
				o.append([ell(n[0], n[1], 0.26), "#6fb6a8"])
			o.append_array(_moved(icon("coin"), Vector2(0.48, -0.48), 0.5))
		"no_table":  # a little square table with a red cross over it
			o.append([rect(0, 0.2, 1.7, 0.2), INK])
			o.append([rect(0, 0.2, 1.54, 0.08), "#c98f58"])
			for sx: float in [-0.62, 0.62]:
				o.append([rect(sx, -0.22, 0.2, 0.7), INK])
				o.append([rect(sx, -0.2, 0.1, 0.62), "#7a5235"])
			for turn: float in [PI / 4.0, -PI / 4.0]:
				o.append([rect(0, 0, 2.0, 0.34, turn), INK])
			for turn: float in [PI / 4.0, -PI / 4.0]:
				o.append([rect(0, 0, 1.9, 0.2, turn), RED])
		"walkout":  # a red token with an angry face pressed into it
			o.append([ell(0, -0.06, 0.94), "#b83228"])
			o.append([ell(0, 0.04, 0.9), "#e8564a"])
			o.append([ell(0, 0.04, 0.72), "#d9463b"])
			o.append([ell(0, 0.02, 0.66), "#e8564a"])
			for sx: float in [-1.0, 1.0]:
				o.append([PackedVector2Array([Vector2(sx * 0.48, 0.42), Vector2(sx * 0.1, 0.2), Vector2(sx * 0.13, 0.08), Vector2(sx * 0.5, 0.26)]), "#a82a22"])
				o.append([ell(sx * 0.26, 0.04, 0.085), "#a82a22"])
			o.append([ell(0, -0.44, 0.28, 0.2, 0, 180, 10), "#a82a22"])
			o.append([ell(0, -0.48, 0.2, 0.12, 0, 180, 10), "#e8564a"])
		"hourglass":  # teal caps, cream posts, sand running through
			for y: float in [0.82, -0.82]:
				o.append([rect(0, y, 1.36, 0.3), "#1f6470"])
				o.append([rect(0, y + 0.05, 1.2, 0.12), "#3f8a94"])
			for x: float in [-0.56, 0.56]:
				o.append([rect(x, 0, 0.1, 1.36), "#efe4cc"])
			o.append([PackedVector2Array([Vector2(-0.42, 0.66), Vector2(0.42, 0.66), Vector2(0.07, 0), Vector2(0.42, -0.66), Vector2(-0.42, -0.66), Vector2(-0.07, 0)]), "#dff0f0"])
			o.append([PackedVector2Array([Vector2(-0.28, 0.42), Vector2(0.28, 0.42), Vector2(0, 0.04)]), "#e3b77e"])
			o.append([PackedVector2Array([Vector2(-0.38, -0.62), Vector2(0.38, -0.62), Vector2(0, -0.26)]), "#e3b77e"])
		"star":  # a chunky gold star with a raised centre
			o.append([star(0, -0.05, 1.0, 5, 0.55), GOLD_DARK])
			o.append([star(0, 0.03, 0.9, 5, 0.55), GOLD])
			o.append([star(0, 0.03, 0.56, 5, 0.55), "#ffd76a"])
		"day":  # a cream card in a wooden frame: the sun coming up
			o.append([rect(0, 0, 1.6, 1.9), "#a8703f"])
			o.append([rect(0, 0.03, 1.36, 1.64), CREAM])
			o.append([star(0, -0.1, 0.62, 8, 0.66), GOLD])
			o.append([ell(0, -0.1, 0.36), "#ffd76a"])
			o.append([rect(0, -0.52, 1.36, 0.82), CREAM])
			o.append([rect(0, -0.14, 1.0, 0.07), GOLD_DARK])
		"quill":  # the critic's mark: a cream feather with an ink nib
			var vane := PackedVector2Array()
			for k in 11:   # up the left edge of the feather, then down the right
				var t := k / 10.0
				vane.append(Vector2(lerpf(-0.42, 0.62, t) - 0.3 * sin(t * PI), lerpf(-0.5, 0.92, t) + 0.12 * sin(t * PI)))
			for k in range(10, -1, -1):
				var t := k / 10.0
				vane.append(Vector2(lerpf(-0.42, 0.62, t) + 0.24 * sin(t * PI), lerpf(-0.5, 0.92, t) - 0.26 * sin(t * PI)))
			o.append([_grown(vane, 0.09), INK])
			o.append([vane, CREAM])
			o.append([PackedVector2Array([Vector2(-0.4, -0.48), Vector2(0.62, 0.9), Vector2(0.58, 0.93), Vector2(-0.44, -0.45)]), "#b9a88a"])
			o.append([PackedVector2Array([Vector2(-0.36, -0.42), Vector2(-0.5, -0.56), Vector2(-0.82, -0.98), Vector2(-0.56, -0.5)]), INK])
		"sparkle":  # cleanliness: a big four-point glint and two small ones
			for g: Array in [[-0.15, -0.05, 0.86], [0.6, 0.58, 0.34], [0.58, -0.6, 0.26]]:
				o.append([star(g[0], g[1] - 0.05, g[2] + 0.12, 4, 0.34), INK])
				o.append([star(g[0], g[1], g[2], 4, 0.3), TEAL])
				o.append([ell(g[0], g[1], g[2] * 0.18), CREAM])
		"cloche":  # food: a silver serving dome on its plate, with a knob
			o.append([rect(0, -0.62, 2.0, 0.3), INK])
			o.append([rect(0, -0.6, 1.84, 0.16), CREAM])
			o.append([ell(0, -0.44, 0.92, 0.94, 0, 180), INK])
			o.append([ell(0, -0.44, 0.8, 0.82, 0, 180), "#c9c2b6"])
			o.append([ell(-0.3, -0.12, 0.16, 0.34, 90, 180), "#f1ece3"])
			o.append([ell(0, 0.56, 0.2), INK])
			o.append([ell(0, 0.57, 0.11), "#c9c2b6"])
		"menu_card":  # variety: a menu card, coral band, three lines of dishes
			o.append([rect(0, 0, 1.5, 1.96, 0.06), INK])
			o.append([rect(0, 0, 1.3, 1.76, 0.06), CREAM])
			o.append([rect(0.02, 0.6, 1.3, 0.34, 0.06), CORAL])
			for i in 3:
				o.append([ell(-0.4 - i * 0.02, 0.12 - i * 0.38, 0.09), INK])
				o.append([rect(0.12 - i * 0.02, 0.12 - i * 0.38, 0.7, 0.1, 0.06), INK])
		"sun":
			o.append([star(0, 0, 0.98, 8, 0.62), GOLD])
			o.append([ell(0, 0, 0.56), "#ffd76a"])
		"shop":  # a market awning: wide scalloped stripes over a light counter
			o.append([rect(0, -0.5, 2.0, 0.9), INK])
			for i in 3:
				var sx := -0.62 + i * 0.62
				var stripe := CORAL if i % 2 == 0 else CREAM
				o.append([rect(sx, -0.55, 0.6, 0.7), stripe])
				o.append([ell(sx, -0.05, 0.31, 0.27, 0, 180, 8), INK])
				o.append([ell(sx, -0.05, 0.25, 0.2, 0, 180, 8), stripe])
			o.append([rect(0, 0.65, 1.7, 0.7), INK])
			o.append([rect(0, 0.7, 1.46, 0.5), CREAM])
		"flyer":  # menu: an opened bi-fold flyer, two panels tilted apart at a fold, coral bands, dish lines
			for side in [-1, 1]:
				var t: float = side * 0.1
				var c := Vector2(side * 0.5, 0.0)
				var at := func(x: float, y: float, w: float, h: float) -> PackedVector2Array:
					var p := c + Vector2(x, y).rotated(t)
					return rect(p.x, p.y, w, h, t)
				o.append([at.call(0, 0, 1.0, 1.9), INK])
				o.append([at.call(0, 0, 0.82, 1.72), CREAM])
				o.append([at.call(0, -0.58, 0.82, 0.36), CORAL])
				for i in 3:
					o.append([at.call(0, -0.08 + i * 0.3, 0.5, 0.1), INK])
			o.append([rect(0, 0, 0.1, 1.9), INK])
		"cog":  # options: a toothed wheel with a hub hole
			o.append([star(0, 0, 0.98, 8, 0.78, PI / 8), INK])
			o.append([ell(0, 0, 0.7), INK])
			o.append([ell(0, 0, 0.3), CREAM])
		"back":  # a return arrow: a U-turn band with the head pointing left
			var u := ell(0.3, 0, 0.7, 0.7, -90, 90, 10)
			u.append_array(PackedVector2Array([Vector2(-0.25, 0.7), Vector2(-0.25, 0.3)]))
			u.append_array(ell(0.3, 0, 0.3, 0.3, 90, -90, 10))
			u.append(Vector2(-0.3, -0.3))
			u.append(Vector2(-0.3, -0.7))
			o.append([u, INK])
			o.append([PackedVector2Array([Vector2(-0.95, 0.5), Vector2(-0.25, -0.05), Vector2(-0.25, 1.05)]), INK])
		"undo":  # a counter-clockwise curved arrow: an open arc with its head at the upper left
			var arc := ell(0, 0, 0.62, 0.62, 150, -80, 16)
			var swoop := PackedVector2Array()
			for p: Vector2 in arc:
				swoop.append(p * (1.0 + 0.26 / 0.62))
			for k in range(arc.size() - 1, -1, -1):
				swoop.append(arc[k] * (1.0 - 0.26 / 0.62))
			o.append([swoop, INK])
			var nock := Vector2(cos(deg_to_rad(150)), sin(deg_to_rad(150))) * 0.62
			var way := Vector2(-sin(deg_to_rad(150)), cos(deg_to_rad(150)))   # the way round, counter-clockwise
			var side := Vector2(-way.y, way.x)
			o.append([PackedVector2Array([nock + way * 0.62, nock - way * 0.3 + side * 0.55, nock - way * 0.3 - side * 0.55]), INK])
		"redo":  # undo's arrow mirrored: a clockwise open arc with its head at the upper right
			var arc := ell(0, 0, 0.62, 0.62, 30, 260, 16)
			var swoop := PackedVector2Array()
			for p: Vector2 in arc:
				swoop.append(p * (1.0 + 0.26 / 0.62))
			for k in range(arc.size() - 1, -1, -1):
				swoop.append(arc[k] * (1.0 - 0.26 / 0.62))
			o.append([swoop, INK])
			var nock := Vector2(cos(deg_to_rad(30)), sin(deg_to_rad(30))) * 0.62
			var way := Vector2(sin(deg_to_rad(150)), cos(deg_to_rad(150)))   # the way round, clockwise
			var side := Vector2(-way.y, way.x)
			o.append([PackedVector2Array([nock + way * 0.62, nock - way * 0.3 + side * 0.55, nock - way * 0.3 - side * 0.55]), INK])
		"sell":  # a coin with a minus
			o.append([ell(0, 0, 0.95), INK])
			o.append([ell(0, 0, 0.74), GOLD])
			o.append([rect(0, 0, 1.0, 0.24), INK])
		"erase":  # an eraser block, a coral end and a cream body, one slant
			var sk := func(u0: float, u1: float, v: float) -> PackedVector2Array:
				return PackedVector2Array([Vector2(u0 - v * 0.4, v), Vector2(u1 - v * 0.4, v), Vector2(u1 + v * 0.4, -v), Vector2(u0 + v * 0.4, -v)])
			o.append([sk.call(-0.75, 0.75, 0.55), INK])
			o.append([sk.call(-0.6, 0.05, 0.4), CREAM])
			o.append([sk.call(0.15, 0.6, 0.4), CORAL])
		"turn":  # a curved arrow: three-quarter ring with a head
			var ring := ell(0, 0, 0.7, 0.7, 40, 330, 18)
			var band := PackedVector2Array()
			for p: Vector2 in ring:
				band.append(p * (1.0 + 0.22 / 0.7))
			for k in range(ring.size() - 1, -1, -1):
				band.append(ring[k] * (1.0 - 0.22 / 0.7))
			o.append([band, INK])
			var tip := Vector2(cos(deg_to_rad(40)), sin(deg_to_rad(40))) * 0.7
			o.append([PackedVector2Array([tip + Vector2(-0.5, 0.18), tip + Vector2(0.5, 0.18), tip + Vector2(0.0, -0.45)]), INK])
		"aim":  # a crosshair: ring, four ticks, centre dot
			o.append([ell(0, 0, 0.66), INK])
			o.append([ell(0, 0, 0.46), CREAM])
			o.append([ell(0, 0, 0.12), INK])
			o.append([rect(0, 0.78, 0.16, 0.4), INK])
			o.append([rect(0, -0.78, 0.16, 0.4), INK])
			o.append([rect(0.78, 0, 0.4, 0.16), INK])
			o.append([rect(-0.78, 0, 0.4, 0.16), INK])
		"reach":  # an upward arrow over a shelf plank
			o.append([rect(0, -0.62, 1.5, 0.26), INK])
			o.append([rect(0, 0.0, 0.26, 0.7), INK])
			o.append([PackedVector2Array([Vector2(-0.5, 0.25), Vector2(0.5, 0.25), Vector2(0.0, 0.85)]), INK])
		"use":  # a hand: palm, four fingers, a thumb
			o.append([rect(0, -0.35, 1.2, 1.0), INK])
			for i in 4:
				o.append([rect(-0.45 + i * 0.3, 0.3 + (0.12 if i % 3 == 0 else 0.3) * 0.5, 0.24, 0.9 - (0.2 if i % 3 == 0 else 0.0)), INK])
			o.append([rect(0.75, -0.15, 0.5, 0.26, 0.6), INK])
			o.append([rect(0, -0.7, 1.0, 0.1), CREAM])
		"basket":  # a wicker basket with produce poking out
			o.append([ell(-0.35, 0.3, 0.36), INK])
			o.append([ell(-0.35, 0.3, 0.26), RED])
			o.append([ell(0.3, 0.38, 0.34), INK])
			o.append([ell(0.3, 0.38, 0.24), GREEN])
			o.append([PackedVector2Array([Vector2(-0.12, 0.2), Vector2(0.18, 0.8), Vector2(0.02, 0.9), Vector2(-0.3, 0.3)]), INK])
			o.append([PackedVector2Array([Vector2(-1.0, 0.0), Vector2(1.0, 0.0), Vector2(0.72, -0.9), Vector2(-0.72, -0.9)]), INK])
			o.append([PackedVector2Array([Vector2(-0.88, -0.08), Vector2(0.88, -0.08), Vector2(0.64, -0.8), Vector2(-0.64, -0.8)]), "#e6c07a"])
			for y in [-0.3, -0.55]:
				o.append([rect(0, y, 1.6, 0.07), INK])
			o.append([rect(0, -0.45, 0.07, 0.7), INK])
		"anger":
			pass
	if id == "anger":  # four curved arms: keep only the red crescents
		var arms: Array = []
		for i in 4:
			var a := PI / 2 * i + PI / 4
			var pts := PackedVector2Array()
			for k in 9:
				var t := deg_to_rad(lerpf(-58, 58, k / 8.0))
				pts.append(Vector2(cos(a), sin(a)) * 0.95 - Vector2(cos(a + t), sin(a + t)) * 0.66)
			for k in range(8, -1, -1):
				var t := deg_to_rad(lerpf(-58, 58, k / 8.0))
				pts.append(Vector2(cos(a), sin(a)) * 0.95 - Vector2(cos(a + t), sin(a + t)) * 0.42)
			arms.append([pts, RED])
		o = arms
	_cache[id] = o
	return o


## The thought-bubble cloud: thick dark rim, cream fill, two lead-in dots.
static func bubble() -> Array:
	var o: Array = []
	var lobes := [[0, 0, 0.74], [-0.62, -0.05, 0.5], [0.62, -0.05, 0.5], [-0.34, 0.46, 0.5], [0.34, 0.46, 0.52], [-0.3, -0.48, 0.46], [0.34, -0.46, 0.46]]
	_blob(o, [[-0.82, -1.02, 0.17], [-1.08, -1.34, 0.1]], CREAM, 0.07)
	_blob(o, lobes, CREAM, 0.09)
	return o


## Four-frame effect sequences.
static func fx(id: String) -> Array:
	var key := "fx_" + id
	if _cache.has(key):
		return _cache[key]
	var frames: Array = []
	for f in 4:
		var o: Array = []
		var t := f / 3.0
		match id:
			"steam":  # off-white curls
				for w in 2:
					for k in 5:
						var y := k * 0.36 + f * 0.09
						var x := (w - 0.5) * 0.7 + sin(y * 4.0 + f * 1.57 + w * 2.0) * 0.16
						o.append([ell(x, y, 0.17 - k * 0.022), "#f7f3ea"])
			"smoke", "burn":  # a puff that grows as it rises
				var col := "#cbbfae" if id == "smoke" else "#3b3533"
				var g := 0.55 + 0.2 * t
				_blob(o, [[0, 0.3 + t * 0.5, 0.4 * g], [-0.36 * g, 0.5 + t * 0.5, 0.32 * g], [0.36 * g, 0.55 + t * 0.5, 0.34 * g], [0.02, 0.84 + t * 0.55, 0.36 * g]], col)
				_blob(o, [[-0.3 + 0.2 * (f % 2), 0.0, 0.2], [0.26, 0.12, 0.16]], col)
				if id == "burn":
					for k in 3:
						var a := 0.5 + k * 1.0 + f * 0.3
						o.append([star(cos(a) * (0.5 + t * 0.4), 0.5 + sin(a) * 0.3 + t * 0.6, 0.12, 4, 0.4), RED if (k + f) % 2 else "#ff9a3c"])
			"flame":  # toy flames
				for k in 3:
					var x := (k - 1) * 0.42
					var h := 0.75 + 0.25 * ((k + f) % 2) + (0.3 if k == 1 else 0.0)
					var lean := 0.12 * (1 if (k + f) % 2 else -1)
					o.append([PackedVector2Array([Vector2(x - 0.24, 0), Vector2(x + 0.24, 0), Vector2(x + 0.2, h * 0.45), Vector2(x + lean, h), Vector2(x - 0.2, h * 0.45)]), "#f5762c"])
					o.append([PackedVector2Array([Vector2(x - 0.12, 0), Vector2(x + 0.12, 0), Vector2(x + lean * 0.5, h * 0.55)]), "#ffd452"])
			"spatter":  # yellow droplets flicking up
				for k in 4:
					var a := 0.5 + k * 0.7
					var d := 0.3 + 0.6 * fmod(t + k * 0.25, 1.0)
					o.append([ell(cos(a) * d, sin(a) * d * 0.9, 0.09), "#ffd452"])
			"stars":  # gold and white four-point stars bursting, then dissolving
				for k in 5:
					var a := TAU * k / 5.0 + 0.3
					var d := 0.25 + 0.75 * t
					var r := 0.34 * (1.0 if f < 2 else (0.7 if f == 2 else 0.35))
					o.append([star(cos(a) * d, sin(a) * d, r, 4, 0.38), "#ffffff" if k % 2 else GOLD])
			"bubbles":  # teal and white, growing, then a ripple
				if f < 3:
					for k in 4:
						var x := -0.5 + k * 0.33
						var y := 0.15 * (k % 2) + t * 0.6
						var r := 0.12 + 0.07 * f + 0.03 * (k % 2)
						o.append([ell(x, y, r + 0.035), "#ffffff"])
						o.append([ell(x, y, r), TEAL])
						o.append([ell(x - r * 0.35, y + r * 0.35, r * 0.28), "#ffffff"])
				else:
					o.append([Build.arc_pts(0.62, 0.74, 0, 360), TEAL])
					o.append([Build.arc_pts(0.3, 0.38, 0, 360), "#ffffff"])
			"wisps":  # green wisps rising into a puff
				if f < 2:
					for w in 3:
						for k in 3:
							o.append([ell((w - 1) * 0.4 + sin(k * 2.0 + f) * 0.1, k * 0.26 + f * 0.2, 0.12 - k * 0.02), GREEN])
				else:
					var g := 0.7 if f == 2 else 1.0
					_blob(o, [[-0.3 * g, 0.5, 0.36 * g], [0.3 * g, 0.5, 0.36 * g], [0, 0.78, 0.4 * g], [0, 0.4, 0.34 * g]], GREEN)
			"dizzy":  # after a slip: three gold stars on a tilted ring, going round
				for k in 3:
					var a := TAU * k / 3.0 + f * TAU / 12.0
					var x := cos(a) * 0.85
					var y := sin(a) * 0.3
					var r := 0.3 + 0.1 * sin(a)   # nearer the front, bigger
					o.append([star(x, y, r + 0.08, 5, 0.45), Build.TRIM])
					o.append([star(x, y, r, 5, 0.45), GOLD])
			"anger":  # the vein-pop mark, pulsing, with small puffs
				var s := 0.85 if f % 2 else 1.0
				o.append_array(_moved(icon("anger"), Vector2.ZERO, s))
				_blob(o, [[-1.05 - 0.1 * f, -0.5, 0.16 + 0.03 * f], [1.05 + 0.1 * f, -0.45, 0.14 + 0.03 * f]], "#f1e6da")
		frames.append(o)
	_cache[key] = frames
	return frames

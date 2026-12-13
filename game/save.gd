class_name SaveGame
## The saved game: one file, written at the start of each night, when the restaurant opens and when saving and quitting in the build phase,
## read back by Continue on the title screen. A save is plain data (Variants stored as
## text), taken from the world by `capture` and put back by `restore_world` (the room,
## before the interface exists) and `restore_after` (what needs the helpers up).
## What is not kept is whatever only matters inside a day: guests, trays, cooking.

const PATH := "user://regulars_save.dat"
const VERSION := 3

const LEDGER := ["money", "xp", "day", "reputation", "today", "history"]
const MENU := ["items", "retired", "_next"]
const STAFF := ["posts", "cvs", "employees", "extra_duties", "_next_post", "_next_cv"]
const CRITIC := ["critic_idx", "next_visit", "known", "last_review", "_boost", "_boost_from", "_boost_to", "reviews"]
const TOWN := ["people", "taste_seed"]
## What a station keeps from night to night, beside its place and look.
const PIECE := ["tier", "facing", "base_facing", "base", "pass_look", "node", "count", "dirty", "dirty_cups", "dirty_age", "tap", "kit_tool", "kit_used"]


static func exists(path := PATH) -> bool:
	return not read(path).is_empty()


static func delete(path := PATH) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


static func write(data: Dictionary, path := PATH) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(var_to_str(data))
	return true


## The saved game, or {} when there is none or it cannot be read.
static func read(path := PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var data = str_to_var(FileAccess.get_file_as_string(path))
	if data is Dictionary and data.has("ledger") and data.has("plan"):
		var version := int(data.get("version", 0))
		if version == 1:
			data = _from_v1(data)
			version = 2
		if version == 2:
			return _from_v2(data)
		if version == VERSION:
			return data
	return {}


## Old duty ids and what they became on the tool list; "" means dropped. `tap` depends on the theme.
const _V2_DUTIES := {"take_payment": "till", "carry_trays": "serve_tables", "wash_up": "sink", "empty_bin": "bin",
	"grill": "stove", "fetch": "", "assemble": "", "help_up": ""}


## A version 2 save turned into version 3: posts, hires and a pending duty move onto the tool list.
## Only duty lists change: wage, satisfaction and the rest of an employee stay as saved.
static func _from_v2(data: Dictionary) -> Dictionary:
	var out := data.duplicate()
	out["version"] = VERSION
	if not data.get("staff") is Dictionary:
		return out
	var staff: Dictionary = data.staff.duplicate()
	var pour := "wine_barrel" if str(data.get("theme", "")) == "seaside" else "fountain"
	for key in ["posts", "employees"]:
		var group: Dictionary = staff.get(key, {}).duplicate()
		for id in group:
			var rec: Dictionary = group[id].duplicate()
			rec["duties"] = _v2_duties(rec.get("duties", []), pour)
			var pend = rec.get("pending", {})
			if pend is Dictionary and pend.has("duty"):
				var d := _v2_duty(str(pend.duty), pour)
				if d == "":
					rec["pending"] = {}
				else:
					var np: Dictionary = pend.duplicate()
					np["duty"] = d
					rec["pending"] = np
			group[id] = rec
		staff[key] = group
	out["staff"] = staff
	return out


static func _v2_duty(id: String, pour: String) -> String:
	if id == "tap":
		return pour
	return _V2_DUTIES.get(id, id)


static func _v2_duties(duties: Array, pour: String) -> Array:
	var out: Array = []
	for id in duties:
		var d := _v2_duty(str(id), pour)
		if d != "" and not out.has(d):
			out.append(d)
	return out


## What a piece keeps when it is new: a seat made from an old set starts from this.
const _BLANK := {"tier": 1, "facing": 0, "base_facing": -1, "base": "", "pass_look": false, "node": "", "count": 0,
	"dirty": 0, "dirty_cups": 0, "dirty_age": 0.0, "tap": 0, "kit_tool": "", "kit_used": 0, "counter_tool": "", "counter_used": 0, "counter_dish": "", "high": false, "till": false}


## A version 1 save turned into version 2: each seating set (table, booth, table4, stool) becomes
## a Table tile on its cell, keeping its dirty plates, and its seats as pieces of their own at its tier.
static func _from_v1(data: Dictionary) -> Dictionary:
	var out := data.duplicate()
	var pieces: Array = []
	for p: Dictionary in data.pieces:
		if p.type in ["table", "booth", "table4", "stool"]:
			pieces.append_array(_set_to_pieces(p))
		else:
			pieces.append(p)
	out["pieces"] = pieces
	out["version"] = VERSION
	return out


## Where a set's seats were (Station.seats_for in version 1): either side of a table or booth, all
## four sides of a table for four, the one cell at a counter stool's +x side turning with it.
static func _v1_seat_cells(type_: String, cell: Vector2i, facing: int) -> Array[Vector2i]:
	if type_ == "table4":
		return [cell + Vector2i(-1, 0), cell + Vector2i(1, 0), cell + Vector2i(0, -1), cell + Vector2i(0, 1)]
	if type_ == "stool":
		return [cell + [Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1)][posmod(facing, 4)]]
	var side := Vector2i(1, 0) if facing % 2 == 0 else Vector2i(0, 1)
	return [cell - side, cell + side]


static func _set_to_pieces(p: Dictionary) -> Array[Dictionary]:
	var cell: Vector2i = p.cell
	var tile := _BLANK.duplicate()
	tile.merge({"type": "table", "cell": cell, "dirty": int(p.get("dirty", 0)),
		"dirty_cups": int(p.get("dirty_cups", 0)), "dirty_age": float(p.get("dirty_age", 0.0))}, true)
	var out: Array[Dictionary] = [tile]
	for seat_cell in _v1_seat_cells(p.type, cell, int(p.get("facing", 0))):
		var seat := _BLANK.duplicate()
		seat.merge({"type": "booth_seat" if p.type == "booth" else "chair", "cell": seat_cell,
			"tier": int(p.get("tier", 1)), "facing": TableJoins.face_toward(seat_cell, [cell])}, true)
		out.append(seat)
	return out


## What the title screen says about a save: "Day 4, theme name, $120".
static func blurb(data: Dictionary) -> String:
	var t: Dictionary = Scenery.THEMES.get(str(data.get("theme", "")), {})
	return "Day %d  ·  $%d  ·  %s" % [int(data.ledger.day), int(data.ledger.money), str(t.get("name", ""))]


static func _take(obj: Object, fields: Array) -> Dictionary:
	var out := {}
	for f: String in fields:
		out[f] = _copy(obj.get(f))
	return out


static func _put(obj: Object, fields: Array, data: Dictionary) -> void:
	for f: String in fields:
		if not data.has(f):
			continue
		var cur = obj.get(f)
		var v = _copy(data[f])
		if cur is Array:
			(cur as Array).assign(v)   # typed arrays keep their type
		else:
			obj.set(f, v)


static func _copy(v: Variant) -> Variant:
	if v is Dictionary or v is Array:
		return v.duplicate(true)
	return v


## Everything that carries over to the night, as data. `g` is the game (main.gd).
static func capture(g: Node3D) -> Dictionary:
	var pieces: Array[Dictionary] = []
	for layer: Dictionary in [g.stations, g.highs]:
		for c: Vector2i in layer:
			var st: Station = layer[c]
			var p := _take(st, PIECE)
			p["type"] = st.type
			p["cell"] = c
			p["high"] = st.high
			_take_counter_item(st, p)
			p["till"] = st.has_node("till")
			if st.has_node("till"):
				p["till_facing"] = int(st.get_node("till").get_meta("facing", 0))
			pieces.append(p)
	var screens := {}
	for e: Vector3i in g.wall_nodes:
		screens[e] = int(g.wall_nodes[e].get_meta("tier", 1))
	var rugs := {}
	for a: Vector2i in g.rugs:
		rugs[a] = int(g.rugs[a].get_meta("facing", 0))
	var stock := {}
	for c: Vector2i in g.kitchen.cells:
		stock[c] = g.kitchen.take_stock(c)
	return {
		"version": VERSION,
		"seat_pieces": true,
		"endless": g.endless,
		"goals": g.goals_state.to_dict(),
		"theme": Scenery.theme_id,
		"price_mult": g.price_mult,
		"price_grade": g.price_grade,
		"ledger": _take(g.ledger, LEDGER),
		"menu": _take(g.menu, MENU),
		"staff": _take(g.staff, STAFF).merged({"rng": g.staff.rng.state}),
		"critic": _take(g.critic, CRITIC),
		"town": _take(g.town, TOWN).merged({"rng": g.town.rng.state}),
		"lot": g.lot.to_dict(),
		"plan": _take(g.plan, ["floors", "built", "openings", "finishes", "windows"]),
		"pieces": pieces,
		"stock": stock,
		"screens": screens,
		"rugs": rugs,
		"treat_laid": g.treat_laid.duplicate(true),
		"treat_off": g.treat_off.duplicate(true),
		"flyers_out": g.flyers_out,
		"held_tools": _take_held(g),
		"lying_tools": _take_lying(g),
		"dirt": g.floor_dirt.mess.dirt.duplicate(true),
		"grease": g.floor_dirt.mess.grease.duplicate(true),
	}


## A sponge put down on a counter, or a dirty dish left out, goes in the piece's data. Food is dropped overnight.
static func _take_counter_item(st: Station, p: Dictionary) -> void:
	if st.item.begins_with(CleanKit.PREFIX):
		var tool := st.item.trim_prefix(CleanKit.PREFIX)
		if CleanTools.counter_only(tool):
			p["counter_tool"] = tool
			p["counter_used"] = CleanTools.used_from(tool, st.quality)
	elif st.item == "dish" and st.dish != null and st.dish.dirty:
		p["counter_dish"] = st.dish.vessel


static func _take_held(g: Node3D) -> Array:
	var out: Array = []
	for ch: Player in g.chefs:
		out.append({"tool": CleanKit.held_tool(ch), "used": CleanKit.held_used(ch)})
	return out


static func _take_lying(g: Node3D) -> Array:
	var out: Array = []
	for c: Vector2i in g.clean_kit.lying:
		var l: Dictionary = g.clean_kit.lying[c]
		out.append({"cell": c, "tool": l.tool, "used": int(l.used)})
	return out


## The saved theme, to set before the scene (and so the room) is built.
static func theme_of(data: Dictionary) -> String:
	return str(data.get("theme", ""))


## The people, books and room as saved, put in place of the starting ones. Runs in the
## game's _ready where the starting layout would be built; the interface is not up yet.
## The saved lot; a save from before lots has the default one.
static func lot_of(d: Dictionary) -> Lot:
	return Lot.from_dict(d.get("lot", {}))


## Before potatoes were chopped, "potato" meant the fried side: it is "fries" now (idempotent).
## Menu ingredients and the town's likes, dislikes and orders are renamed; box ids stay as they are.
static func _potato_to_fries(d: Dictionary) -> void:
	for it: Dictionary in d.menu.get("items", []):
		it["ingredients"] = _renamed(it.get("ingredients", []))
	for p: Dictionary in d.town.get("people", []):
		for k: String in ["likes", "dislikes", "orders"]:
			if p.has(k):
				p[k] = _renamed(p[k])


static func _renamed(v: Variant) -> Variant:
	if v is String:
		return "fries" if v == "potato" else v
	if v is Array:
		var out: Array = []
		for e: Variant in v:
			var r: Variant = _renamed(e)
			if not out.has(r) or not e is String:
				out.append(r)
		return out
	if v is Dictionary:
		var out := {}
		for k: Variant in v:
			out[_renamed(k)] = _renamed(v[k])
		return out
	return v


static func restore_world(g: Node3D, d: Dictionary) -> void:
	_potato_to_fries(d)
	g.endless = bool(d.get("endless", false))
	if d.get("goals") is Dictionary:
		g.goals_state = Goals.from_dict(d.goals)
	else:   # an old save: Easy, stars ticked only if already earned
		g.goals_state = Goals.new("easy")
		g.goals_state.observe(float(d.get("critic", {}).get("last_review", {}).get("stars", 0)), 0, 0)
	Game._difficulty = g.goals_state.difficulty
	g.price_mult = float(d.get("price_mult", 1.0))
	g.price_grade = str(d.get("price_grade", "Plain"))
	_put(g.ledger, LEDGER, d.ledger)
	_put(g.menu, MENU, d.menu)
	_put(g.staff, STAFF, d.staff)
	g.staff.rng.state = int(d.staff.rng)
	_put(g.critic, CRITIC, d.critic)
	_put(g.town, TOWN, d.town)
	g.town.fill_missing_keys()
	g.town.rng.state = int(d.town.rng)
	_put(g.plan, ["floors", "built", "openings", "finishes", "windows"], d.plan)
	for e: Vector3i in d.screens:
		var n: Node3D = g.world.add_wall(Vector2i(e.x, e.y), e.z, 0.9 + 0.1 * int(d.screens[e]))
		n.set_meta("tier", int(d.screens[e]))
		g.wall_nodes[e] = n
	g.world._sync_grid()
	g.world._rebuild_room()
	for a: Vector2i in d.rugs:
		g.placing.add_rug(a, int(d.rugs[a]))
	# Floor pieces first, then what hangs above them.
	var floor_pieces: Array = (d.pieces as Array).filter(func(p: Dictionary) -> bool: return not p.high)
	if not d.get("seat_pieces", false):
		floor_pieces = _split_sets(floor_pieces)   # saved before tables and chairs were single pieces
	var ordered: Array = floor_pieces
	ordered.append_array((d.pieces as Array).filter(func(p: Dictionary) -> bool: return p.high))
	var strays: Array[Dictionary] = []   # cups an old rack held: {cell, n}
	for p: Dictionary in ordered:
		var cups := _place(g, p)
		if cups > 0:
			strays.append({"cell": p.cell, "n": cups})
	for s: Dictionary in strays:
		_to_cup_stack(g, s.cell, s.n)
	for p: Dictionary in ordered:
		if p.till:
			var host: Station = g.paying._till_host(p.cell)
			if host != null:
				BuildStations.register(host, int(p.get("till_facing", 0)))
	var out_boxes: Array[Array] = []   # [cell, box or rack, clean count]: what an old save kept in a counter or fridge
	for c: Vector2i in d.stock:
		var held: Dictionary = (d.stock[c] as Dictionary).duplicate(true)
		var counts: Dictionary = held.get("dishes", {})
		held.erase("dishes")   # the clean counts of racks and cup stacks an old save kept in a slot
		# Before there was one cheese box, grated cheese had its own: it is the cheese box now,
		# or dropped when the cell already has one (a cell holds one box of a kind).
		for layer: String in held:
			if not held[layer] is Array:
				continue
			var boxes: Array = (held[layer] as Array).duplicate()
			var at := boxes.find("box_shredded_cheese")
			if at >= 0:
				if boxes.has("box_cheese"):
					boxes.remove_at(at)
				else:
					boxes[at] = "box_cheese"
			if not g.kitchen.has_crate(c):   # food and dishes have blocks of their own now
				for b: String in boxes.duplicate():
					if Kitchen.is_food(b) or Kitchen.DISH_CAPACITY.has(b):
						boxes.erase(b)
						out_boxes.append([c, b, int(counts.get("%s/%s" % [layer, b], Kitchen.DISH_CAPACITY.get(b, 0)))])
			held[layer] = boxes
		g.kitchen.give_stock(c, held)
		g.world._show_boxes(c)
	for c: Vector2i in d.get("floor_boxes", {}):   # an old save's box set down on the floor
		out_boxes.append([c, str(d.floor_boxes[c]), 0])
	for o: Array in out_boxes:
		_set_out(g, o[0], o[1], o[2])
	g.treat_laid = d.treat_laid.duplicate(true)
	g.treat_off = d.treat_off.duplicate(true)
	g.flyers_out = bool(d.flyers_out)


## An old save's sets become their pieces, in the same place: a table for two or a booth is a
## Table tile with a chair (or booth seat) either side, a table for four a tile with four chairs,
## a counter stool a one-tile table with a chair on its old seat cell. The tile keeps the
## piece's mess; the seats keep its tier. Other pieces pass through.
static func _split_sets(pieces: Array) -> Array:
	var out: Array = []
	for p: Dictionary in pieces:
		var type := str(p.type)
		if type not in ["table", "booth", "table4", "stool"]:
			out.append(p)
			continue
		var cell: Vector2i = p.cell
		var f := posmod(int(p.facing), 4)
		var seats: Array = []   # [cell, facing] of each seat; a seat turned f faces cell + TableJoins.FACE[f]
		if type == "table4":
			seats = [[cell + Vector2i(-1, 0), 2], [cell + Vector2i(1, 0), 0], [cell + Vector2i(0, -1), 1], [cell + Vector2i(0, 1), 3]]
		elif type == "stool":
			seats = [[cell + [Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1)][f], f]]
		elif f % 2 == 0:
			seats = [[cell + Vector2i(-1, 0), 2], [cell + Vector2i(1, 0), 0]]
		else:
			seats = [[cell + Vector2i(0, -1), 1], [cell + Vector2i(0, 1), 3]]
		var tile := p.duplicate(true)
		tile.type = "table"
		tile.node = ""
		tile.tier = 1
		tile.facing = 0
		out.append(tile)
		for s: Array in seats:
			var seat := p.duplicate(true)
			seat.type = "booth_seat" if type == "booth" else "chair"
			seat.node = ""
			seat.cell = s[0]
			seat.facing = s[1]
			seat.dirty = 0
			seat.dirty_cups = 0
			seat.dirty_age = 0.0
			out.append(seat)
	return out


## Counter upgrades and fridges an old save may hold: each comes back a plain counter.
const RETIRED_BASES := ["double_counter", "long_counter", "fridge", "tall_fridge", "glass_fridge", "freezer"]


## A box of food or a dish rack an old save kept in a counter or fridge (or a box set down
## on the floor) stands on its own: on the free floor cell nearest where it was, a box as a
## supply block, a rack or cup stack with its clean count. With no room, it is left out.
static func _set_out(g: Node3D, from: Vector2i, id: String, clean: int) -> void:
	var cell := _free_cell_near(g, from)
	if cell == Game.NO_CELL:
		return
	if Kitchen.is_food(id):
		g.world.set_down_box(cell, id)
	elif Kitchen.DISH_CAPACITY.has(id):
		var st: Station = g.world.add_station(id, cell)
		st.count = clean
		st.refresh()


## The free floor cell nearest `c` (itself first) where a piece may stand, or Game.NO_CELL.
static func _free_cell_near(g: Node3D, c: Vector2i) -> Vector2i:
	for r in range(0, 8):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var n := c + Vector2i(dx, dy)
				if g.plan.has_floor(n) and g.lot.has_point(n) and not g.stations.has(n) and not g.highs.has(n) \
						and not g.grid.blocked.has(n) and not g.grid.reserved.has(n) and n != Game.DOOR and n != Game.BOARD_CELL \
						and g.grid.block_refusal(n, GamePlacing.NO_SEATS, g.lot, Game.DOOR, g.placing._reach(), g.placing._touch()) == "":
					return n
	return Game.NO_CELL


## Puts one saved piece back and returns how many cups it held that have no place there now.
static func _place(g: Node3D, p: Dictionary) -> int:
	var st: Station
	if str(p.base) in RETIRED_BASES:
		p.base = "counter"   # counter upgrades and fridges are gone: each is a plain counter now
		if p.type == "counter":
			p.node = ""
	if p.type == "hook" or str(p.node) == "hook":
		p.type = "shelf"   # the wall hook is gone: its tool and wear stay, on a wall shelf at the same cell
		p.node = "shelf"
	if p.type in ["trays", "plates"]:
		p.type = "dish_rack"   # a plate stack (once the tray stack) is the dish rack now
	if p.high:
		st = g.world.add_high(p.node if p.node != "" else p.type, p.cell)
	else:
		st = g.world.add_station(p.type, p.cell, int(p.tier), int(p.facing), str(p.base), bool(p.pass_look), str(p.node))
	if int(p.get("base_facing", -1)) >= 0:   # an old save: the counter turned as its tool did
		st.base_facing = int(p.base_facing)
		st.set_base(st.base, st.pass_look)
	st.count = int(p.count)
	st.dirty = int(p.dirty)
	st.dirty_cups = int(p.get("dirty_cups", 0))
	var cups := int(p.get("rack_cups", 0))   # an old rack held cups among its dishes
	if st.type == "dish_rack":
		st.count = clampi(st.count - cups, 0, Station.RACK_CAPACITY)
	st.dirty_age = float(p.dirty_age)
	st.tap = int(p.tap)
	st.kit_tool = str(p.kit_tool)
	st.kit_used = int(p.kit_used)
	var tool := str(p.get("counter_tool", ""))
	var vessel := str(p.get("counter_dish", ""))
	if tool != "":
		st.set_item(CleanKit.PREFIX + tool, CleanTools.cleanness(tool, int(p.get("counter_used", 0))))
	elif vessel != "":
		st.set_dish(Dish.make(vessel, true))
	st.refresh()
	return cups if st.type == "dish_rack" else 0


## Cups from an old rack go to the cup stack nearest `cell`.
static func _to_cup_stack(g: Node3D, cell: Vector2i, n: int) -> void:
	var best: Station = null
	for st: Station in g.stations.values():
		if st.type == "cups" and (best == null or Decor.dist(st.cell, cell) < Decor.dist(best.cell, cell)):
			best = st
	if best != null:
		best.count += n
		best.refresh()


## What needs the helpers: the cleaning tools back in their homes, the floor's dirt.
static func restore_after(g: Node3D, d: Dictionary) -> void:
	g.kitchen.tools.clear()
	for st: Station in g.stations.values() + g.highs.values():
		if st.kit_tool != "":
			g.clean_kit.keep(st, st.kit_tool, st.kit_used)   # drawn, and the kitchen knows it keeps a tool
	g.floor_dirt.sync_room()
	g.floor_dirt.mess.dirt = d.dirt.duplicate(true)
	g.floor_dirt.mess.grease = d.grease.duplicate(true)
	g.floor_dirt.sync_room()
	g.floor_dirt.redraw()
	for l: Dictionary in d.get("lying_tools", []):
		g.clean_kit.put_down(str(l.tool), int(l.used), l.cell)
	var held: Array = d.get("held_tools", [])
	for i in held.size():
		var tool := str(held[i].tool)
		if tool == "":
			continue
		if i < g.chefs.size():
			CleanKit.hold(g.chefs[i], tool, int(held[i].used))
		else:
			_set_down_somewhere(g, tool, int(held[i].used))


## A tool whose chef is not seated: a sponge on the nearest empty sink, counter or pass,
## any other tool on the nearest free floor cell. Searches outward from chef 1.
static func _set_down_somewhere(g: Node3D, tool: String, used: int) -> void:
	var from: Vector2i = g.player.cell()
	if CleanTools.counter_only(tool):
		var best: Station = null
		for st: Station in g.stations.values():
			if st.type in CleanKit.COUNTER_TYPES and st.item == "" and not GamePaying.holds_till(st) \
					and (best == null or Decor.dist(st.cell, from) < Decor.dist(best.cell, from)):
				best = st
		if best != null:
			best.set_item(CleanKit.PREFIX + tool, CleanTools.cleanness(tool, used))
			best.refresh()
		return
	for r in 40:
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var c := from + Vector2i(dx, dy)
				if g.plan.has_floor(c) and not g.grid.is_blocked(c) and not g.clean_kit.lying.has(c):
					g.clean_kit.put_down(tool, used, c)
					return

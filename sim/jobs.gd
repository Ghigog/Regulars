class_name JobBoard
extends RefCounted
## The task board (PRD 10, section 9; milestone 10.5): every open task in service with its
## place and the duties that may do it. Helpers take the nearest, most urgent task their
## duties allow and reserve it; a chef doing a task takes it off the board; a chef can take
## anything a helper holds or is cooking, and the helper moves on. Results for helpers roll
## from skill, the tool's quality and satisfaction. A helper works one order through: the board
## remembers the order they are on and the step they last did, and favours that order, then the
## same step for another order (see `FOLLOW_THROUGH`). Pure logic: the game fills `rebuild`
## with plain data each frame (or when anything changes) and calls `assign`.
##
## The world `rebuild` reads (every key optional, every list may be empty):
##   stations: [{id, cell: Vector2i, tool: kitchen node id, busy: bool, drinks: [kinds]}]
##       a tool on a counter. `busy`: someone is using it. `drinks`: a dispenser's own drinks
##       (absent: it pours anything).
##   storage:  [{cell, kinds: [ingredient kinds], ready: [kinds]}]   boxes of stock to fetch
##       from (PRD 8.4). `ready`: kinds boxed ready-made, which need no prep (PRD 10.7).
##   items:    [{id, kind, cell, state: "raw" | "cooking" | "held", station: id, form}]
##       ingredients out of storage and not yet made: "raw" waiting at a station, "cooking"
##       on a tool, "held" in someone's hands. Each covers one of a ticket's lacks. `kind`
##       is what it is being made into (a lemon on a juicer is lemonade); `form`, what it
##       is now ("raw:lemon"), where that differs from `HelperWork.hold_for(kind)`.
##   tickets:  [{id, cell, lacks: [kinds], wait: seconds, assembled: bool, loose: int, ahead: bool}]
##       an order on the rail. `ahead`: a dish made ahead for no guest; its tasks take the
##       `ahead` urgency, add no wait, and are taken only when no real order's task is open. `lacks`: ingredients it still needs made (a kind twice for
##       two), cooked and left loose on the worktops. With nothing lacking and food still
##       loose (`assembled` false) it is plated up at `cell`, at the end (PRD 10.7), by a hire
##       with the plate-up duty. `loose`: worktops its loose food will take (absent: one per
##       lack that is not a drink, a drink being poured straight into its cup).
##   dishes:   [{id, cell, cells, table, wait}]   one or two finished plates or cups on
##       worktops (`cells`) for the same table, to carry together.
##   leftovers: [{cell}]  a plate or cup set out for an order that no longer needs it:
##       scraped into the bin and put back on its stack.
##   tables:   [{id, cell, state: "order" | "clear", wait}]
##   bills:    [{id, cell, wait}]   a table ready to pay with no slip printed yet (PRD 11.4):
##       `id` is the table's number, `cell` where the bill is handed over.
##   dirt:     {Vector2i: level}           as `FloorMess.dirt`; every level from 1 up is a task.
##   grease:   {Vector2i: true}            dirt that is kitchen grease (the scraper's, PRD 9.5).
##   fallen:   [{id, cell, wait}]          someone down on the floor (PRD 9.3).
##   sinks:    [{cell, dishes: int}]       dirty dishes waiting.
##   bins:     [{cell, full: bool}]
##   burnt:    [{cell, duty}]              burnt food on a tool, blocking it: scraped into the
##       bin by whoever works that tool (`duty`, PRD 10.7).
##       all_made (default true): false while some of it is still in a hand or at a tool, so
##       nobody plates up a ticket still being made.
##       food_lines (default 1): the dishes it has to plate; 0 for a drinks-only order, which
##       is never plated up (its cups are filled at the dispenser).
##   free_tops: int                        free worktops loose food could be put on.

## How urgent each kind of task is before it waits, in points. (tunable)
const URGENCY := {
	"help_up": 6.0, "carry": 5.0, "plate_up": 4.0, "scrap": 3.8, "prep": 3.5, "bill": 3.5, "fetch": 3.0, "order": 3.0,
	"clear": 2.0, "tidy": 2.0, "dirt": 1.0, "wash": 1.5, "bin": 1.5,
	"ahead": 2.8,   # tunable: a dish made ahead of any order; below every order task (fetch 3.0)
}
const AHEAD_KEEP := 2          # counters always left bare for real orders (the owner's rule)
const DIRT_FROM := 2           # dirt at this level or more adds urgency per level
const DIRT_PER_LEVEL := 0.5    # tunable: urgency a level of dirt adds over `DIRT_FROM`
const TRAIL_URGENCY := 0.5     # tunable: level 1 dirt (a tracked trail) ranks below every other task
const WAIT_PULL := 0.05        # tunable: urgency a second of waiting adds
const URGENCY_CELLS := 4.0     # tunable: cells of walking an urgency point is worth
const FAILED_COOLDOWN := 5.0   # tunable: seconds a task a helper failed is kept from that helper
## Working one dish through (a helper's own pick only; a chef takes what they like). Points of
## urgency, 1 point being `URGENCY_CELLS` of walking. (tunable)
## FOLLOW_THROUGH stays under help_up (6.0) minus a prep (3.5), so a fallen guest at a similar
## distance still wins, and it beats other orders' fetch and prep at equal distance.
## BATCH is below FOLLOW_THROUGH, yet above FOLLOW_THROUGH minus the prep-over-fetch gap (0.5):
## the same prep for another order (a second patty on the grill) beats the current order's next
## fetch (a bun), so they are grilled together; once none is left, FOLLOW_THROUGH wins again.
## A fetch is batched only while a worktop is free: a cook holding a fetched item with no room
## to put it down stalled plating up, which needed that room (seed 2026 all-staff day).
## TOOL_FIRST is a tie-break: a tool job goes before a placed-only ingredient (a bun).
const FOLLOW_THROUGH := 1.8
const BATCH := 1.7
const TOOL_FIRST := 0.3
const REACT_BASE := 0.5        # tunable: seconds a content helper takes to pick a new task

## A helper's prep roll. (tunable)
const GOOD_BASE := 0.5         # good chance for a five-star cook at a base tool
const GOOD_MAX := 0.9
const BAD_BASE := 0.4          # bad chance for a one-star cook at a base tool

## The duties for each task type. Prep is the tool's (`Staff.duty_of_tool`), per station.
const DUTIES := {
	"carry": ["serve_tables"], "order": ["take_orders"], "bill": ["till"], "clear": ["clear_tables"],
	"wash": ["sink"], "bin": ["bin"], "plate_up": ["assemble"],
}
## Tasks any cooking hire may take (a fetch with no tool to go to, tidying, a scrap with no
## tool of its own), and the one anyone may (a hand up for a fallen guest).
const COOKING_TASKS: Array[String] = ["fetch", "tidy", "scrap"]
const OPEN_TASKS: Array[String] = ["help_up"]

var tasks: Dictionary = {}         # key -> task
var reserved: Dictionary = {}      # key -> helper (person id)
var held_by: Dictionary = {}       # helper -> key
var station_of: Dictionary = {}    # helper -> the station their prep task uses
var chef_keys: Dictionary = {}     # key -> true: a chef is doing it
var failed: Dictionary = {}        # helper -> {key: seconds left}: tasks they could not do
var order_of: Dictionary = {}      # helper -> the ticket they are working on
var last_step: Dictionary = {}     # helper -> {type, kind} of the task they last finished
var free_tops := 99                # worktops free for loose food, as of the last rebuild
var _stations: Dictionary = {}     # station id -> station
var _ahead_ids: Dictionary = {}    # ticket id -> true: the tickets this rebuild that are made ahead


# ---------- Building the board ----------

## Rebuilds every open task from the world (see the top of the file). Reservations and
## chef claims carry over by key.
func rebuild(world: Dictionary) -> void:
	tasks.clear()
	_stations.clear()
	for st: Dictionary in world.get("stations", []):
		_stations[st.id] = st
	free_tops = int(world.get("free_tops", 99))
	_ingredient_tasks(world)
	for t: Dictionary in world.get("dishes", []):
		_add("carry:%s" % str(t.id), "carry", t.cell, float(t.get("wait", 0.0)),
			{"cells": t.get("cells", [t.cell]), "table": t.get("table")})
	for t: Dictionary in world.get("leftovers", []):
		_add("tidy:%d,%d" % [t.cell.x, t.cell.y], "tidy", t.cell, 0.0)
	for t: Dictionary in world.get("tables", []):
		var type := "order" if t.state == "order" else "clear"
		_add("%s:%s" % [type, str(t.id)], type, t.cell, float(t.get("wait", 0.0)), {"table": t.id})
	for b: Dictionary in world.get("bills", []):
		_add("bill:%s" % str(b.id), "bill", b.cell, float(b.get("wait", 0.0)), {"table": b.id})
	var dirt: Dictionary = world.get("dirt", {})
	for cell: Vector2i in dirt:
		var level := int(dirt[cell])
		if level >= 1:
			var greasy: bool = (world.get("grease", {}) as Dictionary).has(cell)
			var task := _add("dirt:%d,%d" % [cell.x, cell.y], "dirt", cell, 0.0, {"level": level, "grease": greasy})
			if level < DIRT_FROM:
				task.urgency = TRAIL_URGENCY
			else:
				task.urgency += DIRT_PER_LEVEL * (level - DIRT_FROM)
			task.duties = dirt_duties(level, greasy)
	for f: Dictionary in world.get("fallen", []):
		_add("help_up:%s" % str(f.id), "help_up", f.cell, float(f.get("wait", 0.0)), {"person": f.id})
	for s: Dictionary in world.get("sinks", []):
		if int(s.get("dishes", 0)) > 0:
			_add("wash:%d,%d" % [s.cell.x, s.cell.y], "wash", s.cell, 0.0, {"dishes": int(s.dishes)})
	for b: Dictionary in world.get("bins", []):
		if b.get("full", false):
			_add("bin:%d,%d" % [b.cell.x, b.cell.y], "bin", b.cell, 0.0)
	for b: Dictionary in world.get("burnt", []):
		var task := _add("scrap:%d,%d" % [b.cell.x, b.cell.y], "scrap", b.cell, 0.0, {"kind": b.get("kind", "")})
		if str(b.get("duty", "")) != "":
			task.duties = [b.duty]
	# A helper's order is remembered while some task on the board still carries its ticket.
	var live := {}
	for task: Dictionary in tasks.values():
		if task.has("ticket"):
			live[task.ticket] = true
	for person: int in order_of.keys():
		if not live.has(order_of[person]):
			order_of.erase(person)
	# A chef's claim lasts while its task does.
	for key: String in chef_keys.keys():
		if not tasks.has(key):
			chef_keys.erase(key)


## The cleaning duties that can clear dirt (PRD 10.7): a mop or a sponge anything; the
## grease scraper kitchen grease only; the spill kit a cell at `CleanTools.SPILL_LEVEL`.
static func dirt_duties(level: int, grease: bool) -> Array:
	var out := ["mop", "sponge"]
	if grease:
		out.append("scraper")
	if level >= CleanTools.SPILL_LEVEL:
		out.append("spill_kit")
	return out


func _add(key: String, type: String, cell: Vector2i, wait: float, extra := {}) -> Dictionary:
	var task := {"key": key, "type": type, "cell": cell, "wait": wait,
		"urgency": float(URGENCY[type]) + wait * WAIT_PULL, "duties": (DUTIES.get(type, []) as Array).duplicate()}
	task.merge(extra, true)
	if extra.has("ticket") and _ahead_ids.has(extra.ticket):
		task.urgency = float(URGENCY.ahead)
		task.ahead = true
	tasks[key] = task
	return task


## Each ticket's lacks, matched to the items already out (one item covers one lack, the
## oldest ticket first): a raw item at a station is a prep; cooking or held is in hand;
## a drink is poured straight from a dispenser; anything else is fetched from storage,
## to a station that can do its job (or to the ticket, if it needs none). A kind made
## from another's stock (lemonade from lemons, PRD 8.6) is fetched as its source; a kind
## boxed ready-made needs no tool and goes straight to the ticket (PRD 10.7).
func _ingredient_tasks(world: Dictionary) -> void:
	var items: Array = (world.get("items", []) as Array).duplicate()
	var storage: Array = world.get("storage", [])
	var room := int(world.get("free_tops", 99))
	var waiting := false
	_ahead_ids.clear()
	for t: Dictionary in world.get("tickets", []):
		if t.get("ahead", false):
			_ahead_ids[t.id] = true
	for t: Dictionary in world.get("tickets", []):
		var lacks: Array = t.get("lacks", [])
		var wait := float(t.get("wait", 0.0))
		# (A ticket whose loose food fills the room is plated up early too, to free worktops.)
		var made_all := lacks.all(func(k: Variant) -> bool: return _is_drink(str(k)))
		if made_all or t.get("stalled", false):
			# All its food is made (a drink in its cup is a finished dish of its own): plate it up.
			if int(t.get("food_lines", 1)) > 0 and not t.get("assembled", false) and (t.get("all_made", true) or t.get("stalled", false)):
				_add("plate_up:%s" % str(t.id), "plate_up", t.cell, wait, {"ticket": t.id, "stalled": t.get("stalled", false)})
			if lacks.is_empty():
				continue
		# No more tickets start fetching than there are free worktops for their loose food
		# (a drink's cup takes one too); the oldest waiting ticket always goes ahead, so a
		# busy rail never stalls.
		# What is out already is worked on regardless; only new fetches wait.
		var need := int(t.get("loose", lacks.size()))
		var go := true
		if need > 0:
			go = need <= room or not waiting
			if go:
				room -= mini(need, room)
				waiting = true
		for i in lacks.size():
			var kind := String(lacks[i])
			var job := Pantry.tool_of(kind) if Pantry.ITEMS.has(kind) else ""
			var item := _take_item(items, kind)
			if not item.is_empty():
				if item.state == "raw":
					_prep_item_task(kind, job, t, wait, item)
				continue
			if job == "pour":
				_prep_task("pour:%s:%d" % [str(t.id), i], kind, job, t, wait, {})
				continue
			if not go:
				continue   # no worktop to spare for it yet
			var src := Pantry.source_of(kind)
			var from := _storage_with(storage, src, src == kind)
			if from.is_empty():
				continue   # nothing to fetch: stuck until restocked
			var make := ""   # a source that needs prep of its own is made at its tool first
			if from.ready:
				job = "none"
			elif _two_step(kind):
				make = src
				job = Pantry.tool_of(src)
				if _options(Pantry.tool_of(kind), kind).is_empty():
					continue   # nothing to fry it on
			var dest: Variant = t.cell
			var line := ""   # a fetch goes to the line of the tool it delivers to; none: any cook
			if job != "" and job != "none":
				var st := _best_station(job, kind)
				if st.is_empty():
					continue   # no tool in the room can do it
				dest = st.cell
				line = st.duty
			var fetch := {"ticket": t.id, "kind": kind, "source": src, "ready": from.ready, "job": job, "dest": dest}
			if line != "":
				fetch.duties = [line]
			if make != "":
				fetch.make = make
			_add("fetch:%s:%d" % [str(t.id), i], "fetch", from.cell, wait, fetch)


static func _is_drink(kind: String) -> bool:
	return Pantry.ITEMS.has(kind) and Pantry.is_drink(kind)


## The item that covers a lack of `kind`: one being made into it, else (for a kind made
## from another's stock) its source lying loose, away from any tool.
func _take_item(items: Array, kind: String) -> Dictionary:
	for on_tool: bool in [true, false]:   # one already on its tool first, or it blocks the tool for the loose one
		for i in items.size():
			if items[i].kind == kind and items[i].has("station") == on_tool:
				var it: Dictionary = items[i]
				items.remove_at(i)
				return it
	if Pantry.is_derived(kind):
		var src := Pantry.source_of(kind)
		var two := _two_step(kind)
		for i in items.size():
			if items[i].kind == src and items[i].state == "raw" and (two or not items[i].has("station")):
				var it: Dictionary = items[i].duplicate()
				items.remove_at(i)
				it.form = str(it.get("form", HelperWork.hold_for(src)))
				return it
	return {}


## Whether `kind` is made from a source that needs prep of its own (fries: chop the potato,
## then fry it), so it takes two tools, not one (see `HelperWork.two_step`).
static func _two_step(kind: String) -> bool:
	return HelperWork.two_step(kind)


## The task for a raw item covering a lack of `kind`. For a two-step kind the raw source is
## chopped at its own tool and left there; the chopped source is then fried for the ticket.
func _prep_item_task(kind: String, job: String, t: Dictionary, wait: float, item: Dictionary) -> void:
	var key := "prep:%s" % str(item.id)
	if not _two_step(kind):
		_prep_task(key, kind, job, t, wait, item)
		return
	var src := Pantry.source_of(kind)
	if str(item.get("form", "")) == Tray.kind("prep", src):
		_prep_task(key, kind, job, t, wait, item)
		return
	if _options(job, kind).is_empty():
		return   # nothing to fry it on
	_prep_task(key, kind, Pantry.tool_of(src), t, wait, item)
	if tasks.has(key):
		tasks[key].make = src


## The storage holding `kind`: {cell, ready}, a ready-made box first where `ready_ok`;
## {} when nothing holds it.
func _storage_with(storage: Array, kind: String, ready_ok := true) -> Dictionary:
	if ready_ok:
		for s: Dictionary in storage:
			if (s.get("ready", []) as Array).has(kind):
				return {"cell": s.cell, "ready": true}
	for s: Dictionary in storage:
		if (s.get("kinds", []) as Array).has(kind):
			return {"cell": s.cell, "ready": false}
	return {}


## A prep task: every station that can do the job (stand-ins too), each with its duty and
## quality. A raw item waiting at a station that can do it is prepped there.
func _prep_task(key: String, kind: String, job: String, t: Dictionary, wait: float, item: Dictionary) -> void:
	var options := _options(job, kind)
	if item.has("station") and _stations.has(item.station):
		options = options.filter(func(o: Dictionary) -> bool: return o.station == item.station)
	if options.is_empty():
		return
	var duties: Array = []
	for o: Dictionary in options:
		if not duties.has(o.duty):
			duties.append(o.duty)
	var cell: Vector2i = item.cell if item.has("cell") else options[0].cell
	var task := _add(key, "prep", cell, wait, {"ticket": t.id, "kind": kind, "job": job, "options": options,
		"item": item.get("id"), "duties": duties})
	if item.has("form"):
		task.hold = item.form


## The stations that can do `job` (for `kind`, a drink from its own dispenser), best first.
func _options(job: String, kind: String) -> Array:
	var out := []
	for st: Dictionary in _stations.values():
		var q := Kitchen.quality(str(st.tool), job) if Kitchen.has_node(str(st.tool)) else 0.0
		if q <= 0.0:
			continue
		if job == "pour" and st.has("drinks") and not (st.drinks as Array).has(kind):
			continue
		out.append({"station": st.id, "cell": st.cell, "duty": Staff.duty_of_tool(str(st.tool)), "quality": q})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.quality > b.quality)
	return out


func _best_station(job: String, kind: String) -> Dictionary:
	var opts := _options(job, kind)
	for o: Dictionary in opts:
		if not _stations[o.station].get("busy", false):
			return o
	return opts[0] if not opts.is_empty() else {}


# ---------- Taking tasks ----------

## Seconds a helper waits before taking a new task: slower when unhappy (`Staff.slowness`).
static func reaction(satisfaction: float) -> float:
	return REACT_BASE * Staff.slowness(satisfaction)


## Whether a helper is on the board at all: hired, at work today, not on a break.
static func at_work(staff: Staff, person: int, day: int, t: float, day_length: float) -> bool:
	if staff.employee(person).is_empty():
		return false
	return not staff.is_day_off(person, day) and not staff.on_break(person, t, day_length)


## Gives each free helper the task that suits them best and reserves it. `helpers`:
## [{id: person, cell, idle: seconds since their last task, down: bool}]. A helper on a
## break, a day off or down on the floor is taken off the board (their task goes back).
## Returns {person: task} for the tasks handed out this call.
func assign(staff: Staff, helpers: Array, day: int, t: float, day_length: float) -> Dictionary:
	var out := {}
	for h: Dictionary in helpers:
		var person := int(h.id)
		if h.get("down", false) or not at_work(staff, person, day, t, day_length):
			release(person)
			continue
		if held_by.has(person):
			continue
		var e := staff.employee(person)
		if float(h.get("idle", 0.0)) < reaction(float(e.satisfaction)):
			continue
		var task := best_for(e.duties, h.cell, person)
		if task.is_empty():
			continue
		reserve(person, task)
		out[person] = task
	return out


## The open task these duties allow with the best score from `cell`: urgency (in cells)
## minus the walk. Prep tasks narrow to the stations the duties cover, and the chosen
## station goes on the task as "station" (the free one with the best quality, then nearest).
func best_for(duties: Array, cell: Vector2i, person := -1) -> Dictionary:
	var skip: Dictionary = failed.get(person, {})
	var best := {}
	var best_ahead := {}
	var best_score := -INF
	var best_ahead_score := -INF
	for key: String in tasks:
		if reserved.has(key) or chef_keys.has(key) or skip.has(key):
			continue
		var task: Dictionary = tasks[key]
		if not _allowed(task, duties):
			continue
		var ahead: bool = task.get("ahead", false)
		var place: Vector2i = task.cell
		var picked := {}
		if task.type == "prep":
			picked = _station_for(task, duties, cell)
			if picked.is_empty():
				continue
			if task.get("item") == null:
				place = picked.cell
		var score: float = (task.urgency + _bonus(task, person)) * URGENCY_CELLS - _walk(cell, place)
		var rival: Dictionary = best_ahead if ahead else best
		if score > (best_ahead_score if ahead else best_score) or (score == (best_ahead_score if ahead else best_score) and key < str(rival.get("key", ""))):
			var pick: Dictionary = task.duplicate()
			if not picked.is_empty():
				pick.station = picked.station
				pick.quality = picked.quality
				pick.duty = picked.duty
			if ahead:
				best_ahead_score = score
				best_ahead = pick
			else:
				best_score = score
				best = pick
	# A dish made ahead is only for a helper with no task for a real order to take, however near it is.
	if best.is_empty() and not best_ahead.is_empty() and not _real_open(duties, person):
		return best_ahead
	return best


## The points a helper's memory adds to a task: follow-through to their order, batching the
## step they just finished onto another order, and tools before placed-only ingredients.
func _bonus(task: Dictionary, person: int) -> float:
	var out := 0.0
	var is_food: bool = task.type == "fetch" or task.type == "prep"
	if person >= 0 and task.get("stalled", false):
		out += FOLLOW_THROUGH   # plating up to free worktops is never put behind another order
	elif person >= 0 and task.has("ticket"):
		if order_of.get(person) == task.ticket:
			out += FOLLOW_THROUGH
		else:
			var last: Dictionary = last_step.get(person, {})
			if is_food and not last.is_empty() and last.kind == task.get("kind") and last.type == task.type and (task.type == "prep" or free_tops > 0):
				out += BATCH
	if is_food:
		var job := str(task.get("job", ""))
		if job != "" and job != "none":
			out += TOOL_FIRST
	return out


## Whether a task for a real order's food, plates or carrying is open to these duties.
func _real_open(duties: Array, person: int) -> bool:
	var skip: Dictionary = failed.get(person, {})
	for key: String in tasks:
		var task: Dictionary = tasks[key]
		if task.get("ahead", false) or reserved.has(key) or chef_keys.has(key) or skip.has(key):
			continue
		if task.type in ["fetch", "prep", "plate_up", "carry", "order"] and _allowed(task, duties):
			return true
	return false


func _allowed(task: Dictionary, duties: Array) -> bool:
	if OPEN_TASKS.has(task.type):
		return true
	if COOKING_TASKS.has(task.type) and task.duties.is_empty():
		return duties.any(Staff.is_cooking)
	for d in task.duties:
		if duties.has(d):
			return true
	return false


func _station_for(task: Dictionary, duties: Array, from: Vector2i) -> Dictionary:
	var best := {}
	for o: Dictionary in task.options:
		if not duties.has(o.duty):
			continue
		if _stations[o.station].get("busy", false) and task.get("item") == null:
			continue
		if _station_reserved(o.station):
			continue
		if best.is_empty() or o.quality > best.quality or (o.quality == best.quality
				and _walk(from, o.cell) < _walk(from, best.cell)):
			best = o
	return best


func _station_reserved(station: Variant) -> bool:
	return station_of.values().has(station)


## How many more dishes may be started ahead: the free counters less `AHEAD_KEEP` kept bare
## for real orders, less those `started` ahead and not yet set down on a worktop.
static func ahead_room(free: int, started: int) -> int:
	return maxi(0, free - AHEAD_KEEP - started)


static func _walk(a: Vector2i, b: Vector2i) -> float:
	return float(absi(a.x - b.x) + absi(a.y - b.y))


## A helper could not do this task: it is kept from them for `FAILED_COOLDOWN` seconds, so the
## board does not hand it straight back. Others may still take it.
func fail(person: int, key: String) -> void:
	if not failed.has(person):
		failed[person] = {}
	failed[person][key] = FAILED_COOLDOWN


## Counts the cool-downs down, and forgets tasks that have left the board.
func cool(delta: float) -> void:
	for person: int in failed.keys():
		var mine: Dictionary = failed[person]
		for key: String in mine.keys():
			mine[key] -= delta
			if mine[key] <= 0.0 or not tasks.has(key):
				mine.erase(key)
		if mine.is_empty():
			failed.erase(person)


func reserve(person: int, task: Dictionary) -> void:
	release(person)
	reserved[task.key] = person
	if task.has("ticket"):
		order_of[person] = task.ticket
	held_by[person] = task.key
	if task.has("station"):
		station_of[person] = task.station


## The helper finished (or dropped) their task.
func release(person: int) -> void:
	if held_by.has(person):
		reserved.erase(held_by[person])
		held_by.erase(person)
	station_of.erase(person)


func done(person: int) -> void:
	var task := task_of(person)
	if task.get("type") == "fetch" or task.get("type") == "prep":
		last_step[person] = {"type": task.type, "kind": task.kind}
	release(person)


## A chef starts on a task: it leaves the board. If a helper held it (carrying it or
## cooking it), they let it go and move on; returns that helper, or -1.
func chef_takes(key: String) -> int:
	var helper := int(reserved.get(key, -1))
	if helper >= 0:
		release(helper)
	chef_keys[key] = true
	return helper


## The open tasks at a cell (for a chef's E: what they are about to do).
func tasks_at(cell: Vector2i) -> Array:
	var out := []
	for task: Dictionary in tasks.values():
		if task.cell == cell:
			out.append(task)
	return out


func task_of(person: int) -> Dictionary:
	return tasks.get(held_by.get(person, ""), {})


# ---------- Results ----------

## The chance a helper's prep comes out good, and bad, from their cooking skill (1 to 5)
## and the tool's quality at the job (`Kitchen.quality`). Satisfaction acts through
## `Staff.mistake_chance` in `roll_prep`. {good, bad}
static func prep_odds(skill: float, quality: float) -> Dictionary:
	var s := clampf((skill - 1.0) / 4.0, 0.0, 1.0)
	var q := maxf(quality, 0.1)
	var good := clampf(GOOD_BASE * s * q, 0.0, GOOD_MAX)
	var bad := clampf(BAD_BASE * (1.0 - s) / q, 0.0, 1.0 - good)
	return {"good": good, "bad": bad}


## Rolls a helper's prep: "good", "plain" or "bad" (a mistake from low satisfaction is
## bad). {result, quality: the ingredient's}.
## A bad result drops grease as a chef's does: pass it to `FloorMess.drop_grease`.
static func roll_prep(staff: Staff, person: int, quality: float) -> Dictionary:
	var e := staff.employee(person)
	if e.is_empty():
		return {}
	var mistake := staff.roll_mistake(person)
	var result := "bad"
	if mistake == "":
		var odds := prep_odds(float(e.skills.food), quality)
		var r := staff.rng.randf()
		result = "good" if r < odds.good else ("bad" if r < odds.good + odds.bad else "plain")
	return {"result": result, "quality": Prep.quality_of(result)}


## Rolls any other task: {ok: bool}. Not ok is the task's slip: a dropped plate, dirt
## left behind, an order misheard.
static func roll_task(staff: Staff, person: int) -> Dictionary:
	var mistake := staff.roll_mistake(person)
	return {"ok": mistake == ""}


## A helper's prep drops grease through the floor's own rules (PRD 9).
static func drop_grease(mess: FloorMess, job: String, result: String, cells: Array, mess_factor := 1.0,
		has_hood := false) -> Variant:
	return mess.drop_grease(job, result, cells, mess_factor, has_hood)

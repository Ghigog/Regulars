class_name CrewRoomView
extends RefCounted
## The room as the task board sees it (world()): leftovers, what is carried, the bill
## place, assembly cells, boxes, free tools and surfaces, plates, and the nearest of a kind.

var crew: Crew


func _init(crew_: Crew) -> void:
	crew = crew_


# ---------------------------------------------------------------- the room, for the board

## The room as the task board reads it (see the top of sim/jobs.gd).
func world() -> Dictionary:
	var tools := []
	var storage := []
	var items := []
	var made: Array = []
	var owned := {}      # ticket id -> kinds lying loose, combined for it
	var tables := []
	var sinks := []
	var bins := []
	var ready := []
	var has_sink := false
	var stack: Station = crew.game.world.find_station("plates")
	for st: Station in crew.game.paying.station_list():
		var c: Vector2i = st.cell
		var jobs := Kitchen.jobs_of(st.node) if Kitchen.has_node(st.node) else {}
		var is_tool := false
		for j: String in jobs:
			is_tool = is_tool or (float(jobs[j]) > 0.0 and Staff.duty_of_tool(st.node) != "")
		if is_tool:
			var row := {"id": c, "cell": c, "tool": st.node, "busy": st.item != "" or st.prep_by >= 0}
			if jobs.has("pour"):
				var drinks: Array[String] = crew.game.menu_stock.dispenser_drinks(st)
				if not drinks.is_empty():
					row.drinks = drinks
			tools.append(row)
		var kinds := []
		var boxed := []
		for b: String in crew.game.kitchen.stock(c):
			if Kitchen.is_cleaning(b) or Kitchen.is_dish(b):
				continue   # chemicals: nothing to cook (PRD 9.5); racks and cup stacks, no food
			var si := Pantry.station_ingredient(b)
			(boxed if si.ready else kinds).append(si.id)
		if not kinds.is_empty() or not boxed.is_empty():
			storage.append({"cell": c, "kinds": kinds, "ready": boxed})
		var p := Tray.parse(st.item)
		if not p.is_empty():
			# On a tool, what it is being made into: a lemon on a juicer is lemonade, a scoop
			# of ice cream in a blender a milkshake (PRD 8.6).
			var into: String = p.id
			if is_tool and p.state in ["raw", "prep"]:
				var pj: Array = crew.game.cooking.press_job(st, p)
				if str(pj[1]) != "":
					into = str(pj[1])
			if p.state == "raw" or into != p.id:
				var cooking: bool = st.is_heat_tool() or st.prep_by >= 0
				var it := {"id": "c:%d,%d" % [c.x, c.y], "kind": into, "cell": c, "state": "cooking" if cooking else "raw"}
				if into != p.id or p.state != "raw":
					it.form = st.item
				if is_tool:
					it.station = c
				items.append(it)
			elif p.state == "prep":
				if is_tool and Pantry.needs_prep(p.id) and not Pantry.made_from(p.id).is_empty():
					# A cut source lying on its tool, waiting to be cooked into a kind made from it.
					items.append({"id": "c:%d,%d" % [c.x, c.y], "kind": p.id, "cell": c, "state": "raw", "form": st.item})
				else:
					made.append(p.id)
		if st.item == "dish" and st.dish != null and st.dish.vessel == "" and not st.dish.dirty:
			if CrewAhead.is_order(st.dish.ticket):   # food combined loose on a worktop is its ticket's own
				owned[st.dish.ticket] = owned.get(st.dish.ticket, []) + st.dish.ings
			else:
				made.append_array(st.dish.ings)
		if Station.is_table(st.type):
			var tid := "%d,%d" % [c.x, c.y]
			var waiting: Array = crew.game.seating._guests_to_order(st)
			if not waiting.is_empty() and crew.game.tables.lead(st) == st:   # one order for the whole table
				tables.append({"id": tid, "cell": c, "state": "order", "wait": _wait_of(waiting[0])})
			if st.dirty > 0:
				tables.append({"id": tid, "cell": c, "state": "clear", "wait": st.dirty_age})
		match st.type:
			"sink":
				has_sink = true
				if rack_near(c, true) != null or crew.game.world.dish_home("cups", c) != null:   # a washed dish needs a place to go
					sinks.append({"cell": c, "dishes": st.dirty})
			"bin":
				bins.append({"cell": c, "full": st.count >= Crew.BIN_FULL})
		if st.item == "dish" and st.dish != null and st.dish.is_ready(crew.game.menu.items) and not crew._claims.has(c):
			ready.append(st)
	if not has_sink:
		tables = tables.filter(func(t: Dictionary) -> bool: return t.state != "clear")
	var on_tops := made.duplicate()   # made and lying on a worktop (not in a hand)
	for hand: Player in crew.game.serving.hands():
		for d: Dish in hand.dishes:   # a loose stack being carried to its plate
			if d.vessel == "" and not d.is_empty():
				if CrewAhead.is_order(d.ticket):
					owned[d.ticket] = owned.get(d.ticket, []) + d.ings
				else:
					made.append_array(d.ings)
		var p := Tray.parse(hand.held)
		if p.is_empty():
			continue
		# A helper fetching or working for a ticket holds what it will be made into.
		var task: Dictionary = (hand as Helper).task if hand is Helper else {}
		if str(task.get("type", "")) in ["fetch", "prep"] and task.has("kind") and str(task.get("job", "none")) != "none" \
				and hand.held in [str(task.get("hold", HelperWork.hold_for(str(task.get("make", task.kind))))),
				Tray.kind("prep", str(task.get("make", "")))]:
			items.append({"id": "h:%d" % hand.get_instance_id(), "kind": str(task.kind), "cell": hand.cell(), "state": "held"})
		elif p.state == "raw":
			items.append({"id": "h:%d" % hand.get_instance_id(), "kind": p.id, "cell": hand.cell(), "state": "held"})
		elif p.state == "prep":
			made.append(p.id)
	# Tickets: what each still needs, less what is made and lying about.
	crew.ahead.settle()
	var leftovers := _leftovers()   # first: it tags unclaimed plates to the orders they fit
	var rows := []
	var unmade := {}   # ticket -> something it needs is not lying loose or plated yet
	var all_tickets: Array = crew.game.tickets + crew.ahead.orders
	for tk: Dictionary in all_tickets:
		var needs: Array = crew.task_end._ticket_needs(tk)
		for k: Variant in owned.get(int(tk.id), []):
			if needs.has(k):
				needs.erase(k)
			else:
				made.append(k)   # more than it needs: free for another ticket
		rows.append({"id": int(tk.id), "needs": needs.duplicate()})
		var pool := on_tops.duplicate()
		for k: Variant in needs:
			if Pantry.ITEMS.has(str(k)) and Pantry.is_drink(str(k)):
				continue   # a drink is poured into its cup, not plated
			if pool.has(k):
				pool.erase(k)
			else:
				unmade[int(tk.id)] = true
		if not unmade.has(int(tk.id)):
			unmade[int(tk.id)] = false
	var lacks := HelperWork.ticket_lacks(rows, made)
	var burnt := []
	for st: Station in crew.game.paying.station_list():
		var p := Tray.parse(st.item)
		if not p.is_empty() and p.state == "burnt" and Kitchen.has_node(st.node):
			burnt.append({"cell": st.cell, "kind": p.id, "duty": Staff.duty_of_tool(st.node)})
	var tickets := []
	var no_room := _free_surfaces() == 0
	for tk: Dictionary in all_tickets:
		var cell: Vector2i = _assembly_cell()
		for e: Dictionary in crew.task_end._tagged(int(tk.id)):
			if e.st != null:
				cell = e.st.cell
				break
		# What a helper is carrying over to it is on its way: nobody else assembles it meanwhile.
		var coming := false
		for h in crew.helpers:
			coming = coming or (Tray.parse(h.held).get("state", "") == "prep" and int(h.task.get("ticket", -1)) == int(tk.id))
		var on_plates := crew.task_end._ticket_needs(tk).all(func(k: Variant) -> bool: return Pantry.ITEMS.has(str(k)) and Pantry.is_drink(str(k))) \
				and crew.task_end._unplated(tk).all(func(li: int) -> bool: return tk.order.lines[li].item.course == "drink")
		tickets.append({"id": int(tk.id), "cell": cell, "lacks": lacks[int(tk.id)], "wait": _wait_of(tk.get("guest")), "ahead": tk.get("ahead", false),
			"assembled": on_plates or coming, "all_made": not unmade[int(tk.id)],
			"food_lines": tk.order.lines.filter(func(l: Dictionary) -> bool: return not tk.order._served(l) and l.item.course != "drink").size(),
			"stalled": owned.has(int(tk.id)) and no_room, "loose": _worktops_for(tk, lacks[int(tk.id)])})
	var fallen := []
	var down: Dictionary = crew.game.floor_dirt.down
	for who in down:
		if is_instance_valid(who) and not (down[who].helper is Player):
			fallen.append({"id": who.get_instance_id(), "cell": down[who].cell, "wait": float(down[who].t)})
	var dirt := {}
	var grease := {}
	var mess: FloorMess = crew.game.floor_dirt.mess
	for c: Vector2i in mess.dirt:
		if mess.can_clean(c) and crew.game.grid.in_bounds(c):
			dirt[c] = mess.dirt[c]
			if mess.is_grease(c):
				grease[c] = true
	var bills := []   # PRD 11.4: tables ready to pay with no slip printed yet
	for st: Station in crew.game.paying.dining_tables():
		var n: int = crew.game.paying.table_number(st)
		if crew.game.paying.ready_to_pay(st) and not crew.game.paying.slip_out(n):
			var at: Station = _bill_place(st)
			bills.append({"id": n, "cell": at.cell, "wait": crew.game.clock - float(crew.game.paying.pay_since.get(st, crew.game.clock))})
	return {"stations": tools, "storage": storage, "items": items, "tickets": tickets, "dishes": _carries(ready),
		"leftovers": leftovers,
		"bills": bills, "tables": tables, "dirt": dirt, "grease": grease, "fallen": fallen, "sinks": sinks, "bins": bins,
		"burnt": burnt, "free_tops": maxi(0, _free_surfaces() - 1 - _carried_to_tops())}   # one is kept clear for what is left for a cook


## Plates and cups set out for an order that no longer needs them (its guest was served
## from elsewhere, or left): each goes to another ticket's item it can still become, else
## it is a leftover to clear away. A finished one somebody still wants is carried instead.
## An unclaimed plate or cup on a worktop (`ticket == -1`, one made early) goes to the oldest
## order's unplated line it fits; one that fits none stays where it is.
func _leftovers() -> Array:
	var wanted := {}
	for tk: Dictionary in crew.game.tickets:
		for l: Dictionary in tk.order.lines:
			if not tk.order._served(l):
				wanted[int(l.item.id)] = true
	var out := []
	for st: Station in crew.game.paying.station_list():
		if st.item != "dish" or st.dish == null or crew._claims.has(st.cell):
			continue
		var d: Dish = st.dish
		if d.ticket == -1:
			_adopt(d)
			continue
		if not crew.ahead.find(d.ticket).is_empty():
			continue   # made ahead: its own order is still building it
		var tk: Dictionary = crew.ticket_of(d.ticket)
		if not tk.is_empty() and d.line >= 0 and d.line < tk.order.lines.size() and not tk.order._served(tk.order.lines[d.line]):
			continue
		d.ticket = -2   # orphaned: nobody's
		d.line = -1
		if _adopt(d):
			continue
		var it := d.item_of(crew.game.menu.items)
		if not it.is_empty() and wanted.has(int(it.id)):
			continue
		out.append({"cell": st.cell})
	return out


## Tags a plate or cup to the oldest ticket's unplated line it fits; false when it fits none.
func _adopt(d: Dish) -> bool:
	for other: Dictionary in crew.game.tickets:
		for li: int in crew.task_end._unplated(other):
			var it: Dictionary = other.order.lines[li].item
			if Dish.fits_vessel(d.vessel, it) and Dish.sub_of(d.ings, it):
				d.ticket = int(other.id)
				d.line = li
				return true
	return false


## Finished plates and cups on worktops, matched to waiting guests who ordered them
## (a ticket's own first) and grouped two to a trip for the same table.
func _carries(ready: Array) -> Array:
	var promised := {}   # ticket id -> lines promised
	var by_table := {}   # table cell -> [{cell, wait}]
	for st: Station in ready:
		var it: Dictionary = st.dish.item_of(crew.game.menu.items)
		var best: Dictionary = {}
		for tk: Dictionary in crew.game.tickets:
			if tk.guest.state != "waiting" or tk.guest.table == null:
				continue
			var free := 0
			for l: Dictionary in tk.order.lines:
				if int(l.item.id) == int(it.id) and not tk.order._served(l):
					free += 1
			if free <= int(promised.get(int(tk.id), 0)):
				continue
			if best.is_empty() or int(tk.id) == st.dish.ticket:
				best = tk
			if int(tk.id) == st.dish.ticket:
				break
		if best.is_empty():
			continue
		promised[int(best.id)] = int(promised.get(int(best.id), 0)) + 1
		var tc: Vector2i = best.guest.table.cell
		if not by_table.has(tc):
			by_table[tc] = []
		by_table[tc].append({"cell": st.cell, "wait": _wait_of(best.guest), "dish": st.dish.get_instance_id()})
	var out := []
	for tc: Vector2i in by_table:
		var list: Array = by_table[tc]
		for i in range(0, list.size(), Player.HANDS):
			var group: Array = list.slice(i, i + Player.HANDS)
			var cells: Array = group.map(func(x: Dictionary) -> Vector2i: return x.cell)
			# The key follows the dishes, not their cells: moving a plate keeps the task (and who holds it).
			var id := "+".join(group.map(func(x: Dictionary) -> String: return str(x.dish)))
			out.append({"id": id, "cell": cells[0], "cells": cells, "table": tc, "wait": group[0].wait})
	return out


## Where a table's bill is handed over: the till if one of them went to pay there.
func _bill_place(table: Station) -> Station:
	var till: Station = crew.game.paying.till_station()
	if till != null and crew.game.paying.party_at(table).any(func(g: Guest) -> bool: return g.state == "at_till" or g.state == "to_till"):
		return till
	return table


static func _wait_of(g: Variant) -> float:
	return (1.0 - g.mood.patience) * 30.0 if g != null else 0.0


## Where plates for a ticket are built: the pass nearest the dish rack, else the rack.
func _assembly_cell() -> Vector2i:
	var stack: Variant = crew.game.world.dish_home("dish_rack")
	var from: Vector2i = stack.cell if stack != null else Vector2i.ZERO
	var best := from
	var best_d := INF
	for st: Station in crew.game.paying.station_list():
		if st.type == "pass" or st.pass_look:
			var d := float(absi(st.cell.x - from.x) + absi(st.cell.y - from.y))
			if d < best_d:
				best_d = d
				best = st.cell
	return best


## The box of `kind` stored at `cell` (a ready-made one with `ready`), or "". A treatment's
## box is chemicals, never food (PRD 9.5).
func _box_with(cell: Vector2i, kind: String, ready := false) -> String:
	for b: String in crew.game.kitchen.stock(cell):
		if Kitchen.is_cleaning(b) or Kitchen.is_dish(b):
			continue
		var si := Pantry.station_ingredient(b)
		if si.get("id", "") == kind and bool(si.get("ready", false)) == ready:
			return b
	return ""


## What a pick step expects to find: a made thing, or what is to be worked.
static func _pick_form(s: Dictionary) -> String:
	if s.has("hold") and str(s.get("state", "raw")) == "raw":
		return str(s.hold)
	return Tray.kind(str(s.get("state", "raw")), s.kind)


## Whether a press tool's own top is free for something to be worked on it (PRD 10.7):
## nothing on it, nobody working it or on their way to it.
func _free_tool_top(st: Station, h: Helper) -> bool:
	if not Kitchen.is_top(st.type) or st.is_heat_tool() or st.item != "" or st.prep_by >= 0:
		return false
	return not (crew._claims.has(st.cell) and crew._claims[st.cell] != h)


## The nearest free worktop (a counter or the pass) to `near`: nothing on it, nobody
## else heading there. With `pass_first`, the pass wins where it is free.
func _free_surface(near: Vector2i, h: Helper, pass_first := false) -> Variant:
	var best: Variant = null
	var best_d := INF
	for st: Station in crew.game.paying.station_list():
		if not st.type in ["counter", "pass"] or st.item != "" or st.prep_by >= 0:
			continue
		if GamePaying.holds_till(st):
			continue   # nothing is set down on the till's counter
		if Kitchen.has_node(st.base) and Kitchen.fit_of(st.base) == "tall":
			continue   # a tall fridge or freezer has no worktop
		if crew.game.kitchen.holds_cleaning(st.cell):
			continue   # no food set down on chemicals (PRD 9.5)
		if crew._claims.has(st.cell) and crew._claims[st.cell] != h:
			continue
		var d := float(absi(st.cell.x - near.x) + absi(st.cell.y - near.y))
		if pass_first and (st.type == "pass" or st.pass_look):
			d -= 100.0
		if d < best_d:
			best_d = d
			best = st.cell
	return best


## The worktops a ticket's food still to be made will take: one for each dish still to be
## plated (its food lies loose in one stack), one for each drink still to pour (its cup).
func _worktops_for(tk: Dictionary, lacks: Array) -> int:
	var n := 0
	for li: int in crew.task_end._unplated(tk):
		if tk.order.lines[li].item.course != "drink":
			n += 1
	for k: Variant in lacks:
		if Pantry.ITEMS.has(str(k)) and Pantry.is_drink(str(k)):
			n += 1
	return n


## How many helpers carry something that will take a worktop when put down.
func _carried_to_tops() -> int:
	var n := 0
	for h in crew.helpers:
		if h.held != "":
			n += 1
	return n


## How many worktops are free for a plate, nobody on their way to them.
func _free_surfaces() -> int:
	var n := 0
	for st: Station in crew.game.paying.station_list():
		if st.type in ["counter", "pass"] and st.item == "" and st.prep_by < 0 and not crew._claims.has(st.cell) \
				and not st.has_node("till") \
				and not (Kitchen.has_node(st.base) and Kitchen.fit_of(st.base) == "tall") \
				and not crew.game.kitchen.holds_cleaning(st.cell):
			n += 1
	return n


## The ids of the food lying loose on a worktop (a made thing, or a stack of them with no
## plate under it); empty for anything else.
func loose_ings(st: Station) -> Array:
	if st.prep_by >= 0 or st.draining():
		return []
	if st.item == "dish":
		return (st.dish.ings.duplicate() if st.dish != null and st.dish.vessel == "" and not st.dish.dirty else [])
	var p := Tray.parse(st.item)
	return [p.id] if not p.is_empty() and p.state == "prep" else []


## The nearest worktop of loose food that `held` (a made thing) joins into one of the
## ticket's dishes: everything on it and `held` go into one line's recipe, so loose food
## takes as few worktops as it can. null when there is none.
func loose_to_join(tk: Dictionary, held: String, near: Vector2i, h: Helper) -> Variant:
	var id := str(Tray.parse(held).get("id", ""))
	var order: Tray = tk.order
	var best: Variant = null
	var best_d := INF
	for st: Station in crew.game.paying.station_list():
		if crew._claims.has(st.cell) and crew._claims[st.cell] != h:
			continue
		if st.item == "dish" and st.dish != null and CrewAhead.is_order(st.dish.ticket) and st.dish.ticket != int(tk.id):
			continue   # another ticket's stack
		var have := loose_ings(st)
		if have.is_empty():
			continue
		var fits := false
		for l: Dictionary in order.lines:
			if order._served(l) or l.item.course == "drink":
				continue
			var want: Array = l.item.ingredients.duplicate()
			if not want.has(id):
				continue
			var ok := true
			for k: Variant in have + [id]:
				if want.has(k):
					want.erase(k)
				else:
					ok = false
					break
			if ok:
				fits = true
				break
		if not fits:
			continue
		var d := Dish.new()
		for k: Variant in have:
			d.add(Tray.kind("prep", str(k)), 1.0)
		if d.refusal(held, crew.game.menu.items) != "":
			continue
		var dist := float(absi(st.cell.x - near.x) + absi(st.cell.y - near.y))
		if dist < best_d:
			best_d = dist
			best = st.cell
	return best


## Whether the loose food on `st` is more than the ticket it was made for still needs: what
## that ticket needs, less its other loose food, leaves none of this unneeded.
func _surplus(st: Station) -> bool:
	var tk: Dictionary = crew.ticket_of(st.dish.ticket)
	if tk.is_empty():
		return true
	var needs: Array = crew.task_end._ticket_needs(tk)
	for other: Station in crew.game.paying.station_list():
		if other != st and other.item == "dish" and other.dish != null and other.dish.vessel == "" and other.dish.ticket == st.dish.ticket:
			for k: Variant in other.dish.ings:
				needs.erase(k)
	for k: Variant in st.dish.ings:
		if needs.has(k):
			return false
	return true


## The nearest worktop of loose food (a lone made thing or a stack) all of which is among
## `want` and not in `taken`. null when there is none.
func loose_for_line(want_in: Array, near: Vector2i, taken: Dictionary, ticket: int, h: Helper) -> Variant:
	var best: Variant = null
	var best_d := INF
	for st: Station in crew.game.paying.station_list():
		if taken.has(st.cell) or (crew._claims.has(st.cell) and crew._claims[st.cell] != h):
			continue
		var have := loose_ings(st)
		if have.is_empty() or not (st.item != "dish" or not CrewAhead.is_order(st.dish.ticket) or st.dish.ticket == ticket or _surplus(st)):
			continue
		var want: Array = want_in.duplicate()
		var ok := true
		for k: Variant in have:
			if want.has(k):
				want.erase(k)
			else:
				ok = false
				break
		if not ok:
			continue
		var d := float(absi(st.cell.x - near.x) + absi(st.cell.y - near.y))
		if st.item == "dish" and st.dish.ticket == ticket:
			d -= 1000.0   # its own food first
		if d < best_d:
			best_d = d
			best = st.cell
	return best


## The nearest piece holding the prepped `kind` loose (on no plate), not in `taken`.
func _made_at(kind: String, near: Vector2i, taken: Dictionary) -> Variant:
	var want := Tray.kind("prep", kind)
	var best: Variant = null
	var best_d := INF
	for st: Station in crew.game.paying.station_list():
		if st.item != want or st.prep_by >= 0 or taken.has(st.cell) or st.draining():
			continue
		var d := float(absi(st.cell.x - near.x) + absi(st.cell.y - near.y))
		if d < best_d:
			best_d = d
			best = st.cell
	return best


## The nearest dish rack, standing or stored (with room for a plate, when `with_room`), or null.
func rack_near(near: Vector2i, with_room := false) -> Variant:
	return crew.game.world.dish_home("dish_rack", near, with_room)


## The first dish rack with a clean plate on it, or null.
func rack_with_plates() -> Variant:
	return crew.game.world.dish_home("dish_rack", Vector2i(-1000, -1000), false, true)


## Where a vessel's home is at a cell: the standing rack or cup stack there, else the
## stored one in its storage; null when there is none.
func dish_at(cell: Vector2i, vessel: String) -> Variant:
	var type := "cups" if vessel == Dish.CUP else "dish_rack"
	var st: Station = crew.game.world.station_at(cell)
	if st != null and st.type == type:
		return st
	return DishSlot.new(crew.game, type, cell) if crew.game.kitchen.dish_layer(cell, type) != "" else null


func _nearest(type: String, near: Vector2i, with_room := false) -> Station:
	var best: Station = null
	var best_d := INF
	for st: Station in crew.game.paying.station_list():
		if st.type != type or (with_room and st.sink_room() <= 0):
			continue
		var d := float(absi(st.cell.x - near.x) + absi(st.cell.y - near.y))
		if d < best_d:
			best_d = d
			best = st
	return best

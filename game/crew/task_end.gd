class_name CrewTaskEnd
extends RefCounted
## A step finished (_finish) and what follows from it, the clean tools in the room, and the
## plating and assembly steps built for a ticket.

var crew: Crew


func _init(crew_: Crew) -> void:
	crew = crew_


## The work is done. Returns the steps to do next in its place ([] for none), or null
## when it went wrong in a way that ends the task.
func _finish(h: Helper, s: Dictionary) -> Variant:
	var st: Station = crew.game.world.station_at(s.at) if s.has("at") else null
	match str(s.do):
		"take":
			var box := crew.room_view._box_with(s.at, s.kind, s.get("ready", false))
			if box == "":
				return null
			crew.game.cooking._hold_from_box(h, box)
			crew.game.audio.sfx("pickup")
		"pick":
			h.set_held(st.item, st.current_quality())
			st.set_item("")
			crew.game.audio.sfx("pickup")
		"cook":
			var job := str(s.job)
			var q := st.q(job)
			var roll := JobBoard.roll_prep(crew.game.staff, h.person, q if q > 0.0 else 1.0)
			crew._using.erase(h)
			st.prep_by = -1
			st.set_item("")
			h.set_held(Tray.kind("prep", s.kind), float(roll.quality))
			PrepWidget.pop(st, Vector3(0, 2.0, 0), str(roll.result))
			crew.game.floor_dirt.prep_grease(job, str(roll.result), h.cell(), st)
			crew.game.audio.sfx("pickup")
		"pour":
			var roll := JobBoard.roll_prep(crew.game.staff, h.person, st.q("pour"))
			crew._using.erase(h)
			st.prep_by = -1
			var cup: Dish = crew.game.cooking._cup_in_hand(h, s.kind)
			if cup == null:
				return null
			cup.add(Tray.kind("prep", s.kind), float(roll.quality))
			h.show_held()
			PrepWidget.pop(st, Vector3(0, 2.0, 0), str(roll.result))
			crew.game.audio.sfx("pickup")
		"deliver", "add":
			crew._claims.erase(s.at)
			if st.item != "" and (st.item != "dish" or st.dish != null) \
					and crew.game.cooking._use_surface(st, true, h)[0].begins_with("Add"):
				crew.game.cooking._use_surface(st, false, h)   # "Add ..." (a bun on a patty)
				if h.held != "":
					return null
				if st.item == "dish" and st.dish != null and st.dish.vessel == "" and st.dish.ticket < 0:
					st.dish.ticket = int(s.ticket)
				crew.game.audio.sfx("putdown")
			elif st.item == "" and s.do == "deliver" and not GamePaying.holds_till(st):
				# Down loose as a stack of one, marked as the ticket's, for the rest to join.
				var loose := Dish.new()
				loose.add(h.held, h.held_quality)
				loose.ticket = int(s.ticket)
				st.set_dish(loose)
				h.set_held("")
				crew.game.audio.sfx("putdown")
			else:
				return null
		"cup_it":
			var home: Variant = crew.room_view.dish_at(s.at, Dish.CUP)
			if home == null or home.count <= 0 or Tray.parse(h.held).is_empty():
				return null
			home.count -= 1
			home.refresh()
			home.used()
			var cup := Dish.make(Dish.CUP)
			cup.ticket = int(s.ticket)
			cup.line = int(s.line)
			cup.add(h.held, h.held_quality)
			h.set_held("")
			h.take_dish(cup)
			crew.game.audio.sfx("pickup")
		"lift":
			crew._claims.erase(s.at)
			if h.held != "" or st == null or not crew.game.cooking._use_surface(st, true, h)[0].begins_with("Pick up"):
				return null
			crew.game.cooking._use_surface(st, false, h)
			crew.game.audio.sfx("pickup")
		"onto":
			crew._claims.erase(s.at)
			var act: String = crew.game.cooking._use_surface(st, true, h)[0] if h.held != "" and st != null else ""
			if act != "Plate it" and not act.begins_with("Add"):
				return null
			crew.game.cooking._use_surface(st, false, h)
			crew.game.audio.sfx("putdown")
		"under":
			crew._claims.erase(s.at)
			# The plate in hand slides under the loose food ("Plate it").
			if h.held != "dishes" or st == null or crew.game.cooking._use_surface(st, true, h)[0] != "Plate it":
				return null
			crew.game.cooking._use_surface(st, false, h)
			crew.game.audio.sfx("putdown")
		"leave", "stash", "set_out":
			crew._claims.erase(s.at)
			if st.item != "" or GamePaying.holds_till(st):
				return null
			if h.held == "dishes":
				var d: Dish = h.dishes.back()
				h.drop_dish(d)
				st.set_dish(d)
				crew.game.audio.sfx("putdown")
				if h.held == "dishes" and s.do == "stash":
					return [{"do": "stash"}]   # one at a time
			elif h.held == "tray":
				h.set_held("")
			else:
				st.set_item(h.held, h.held_quality)
				h.set_held("")
				crew.game.audio.sfx("putdown")
		"take_plate":
			var home: Variant = crew.room_view.dish_at(s.at, str(s.get("vessel", Dish.PLATE)))
			if home == null or home.count <= 0:
				return null
			home.count -= 1
			home.refresh()
			home.used()
			var d := Dish.make(str(s.get("vessel", Dish.PLATE)))
			d.ticket = int(s.get("ticket", -1))
			d.line = int(s.get("line", -1))
			h.take_dish(d)
			crew.game.audio.sfx("pickup")
		"pick_dish":
			if st.item != "dish" or st.dish == null or not h.has_room():
				return null   # someone else took it meanwhile
			var d: Dish = st.dish
			st.set_item("")
			h.take_dish(d)
			crew.game.audio.sfx("pickup")
		"serve":
			var fed: Array[Guest] = crew.game.serving._dish_guests(st, h.dishes)
			if fed.is_empty():
				return [{"do": "stash"}]
			if not JobBoard.roll_task(crew.game.staff, h.person).ok:
				# A dropped plate: the food on the floor, the plates back to be filled again.
				crew.game.floor_dirt.mess.add_dirt(h.cell())
				for d: Dish in h.dishes:
					d.scrape()
				h.show_held()
				crew.game.hud.day_ui.refresh_tickets()
				crew.game.audio.sfx("fail")
				crew.game.audio.popup("Dropped it!", h.position + Vector3(0, 2.2, 0), Color(Build.WARN))
				return [{"do": "stash"}]
			crew.game.serving.serve_dishes(h, st)
			var skill := float(crew.game.staff.employee(h.person).skills.service)
			for g: Guest in fed:
				g.mood.delight(HelperWork.serve_joy(skill))
			if h.held == "dishes":
				return [{"do": "stash"}]
		"order":
			crew.game.serving.take_orders(st)
			h.punch()
		"write":   # always right
			h.set_held("bill")
			h.bill = crew.game.paying.right_bill(crew.game.paying.table_by_number(int(s.table)))
			crew.game.audio.sfx("page")
		"give":
			h.punch()
			if not crew.game.paying.give_bill(h, st):
				return null
		"clear":
			while st.dirty > 0 and h.has_room(true):
				crew.game.cooking.clear_one(st, h)
			crew.game.audio.sfx("pickup")
		"to_sink":
			var rest := st.put_in_sink(h.dishes)
			st.refresh()
			crew.game.audio.sfx("putdown")
			if rest.is_empty():
				h.set_held("")
			else:
				h.set_held("dishes", 1.0, rest, h.on_tray)
				return [{"do": "stash"}]   # the sink filled: the rest go down on a counter
		"bin":
			st.count += 1
			st.refresh()
			if h.held == "dishes":   # food scraped off, the plates and cups kept
				var keep: Array = h.dishes.filter(func(d: Dish) -> bool: return d.vessel != "")
				for d: Dish in keep:
					d.scrape()
				h.set_held("dishes", 1.0, keep, h.on_tray)
			else:
				h.set_held("")
		"restack":
			var d: Dish = h.dishes[0]
			var home: Variant = crew.room_view.dish_at(s.at, d.vessel)
			if home == null:
				return null
			h.drop_dish(d)
			home.count += 1
			home.refresh()
			home.used()
			crew.game.audio.sfx("putdown")
			if h.held == "dishes":
				return [{"do": "restack"}]
		"wash":
			if st == null:
				return null   # the sink was sold under them: the task ends
			# A washed plate goes on the nearest rack with room, a washed cup on the cup stack.
			var cup := st.dirty_cups >= st.dirty
			var home: Variant = crew.game.world.dish_home("cups", st.cell, true) if cup else crew.room_view.rack_near(st.cell, true)
			if home == null:
				return null   # nowhere to put a clean dish: the step ends
			if JobBoard.roll_task(crew.game.staff, h.person).ok:
				crew.game.cooking.wash_one(st)
				home.count += 1
				home.refresh()
				crew.game.audio.sfx("wash")
				crew.game.audio.burst(st.position + Vector3(0, 1.15, 0), "bubbles", 0.4)
			st.used()
			if st.dirty > 0:
				return [s.duplicate()]
		"empty_bin":
			st.count = 0
			st.refresh()
			h.set_held("rubbish_bag")
			crew.game.audio.sfx("pickup")
		"to_outside_bin":
			h.set_held("")
			crew.game.audio.sfx("putdown")
			Scenery.flip_bin_lid()
		"drop":
			h.set_held("")
		"wipe":
			var mess: FloorMess = crew.game.floor_dirt.mess
			if JobBoard.roll_task(crew.game.staff, h.person).ok:
				mess.clean(s.at, HelperWork.wipe_levels(float(crew.game.staff.employee(h.person).skills.clean),
					str(s.tool), mess.one_press(s.at)))
			crew.game.audio.sfx("step", 0.2)
			if mess.level(s.at) > 0:
				return [s.duplicate()]
			if h.held.begins_with(CleanKit.PREFIX):
				h.set_held("")
		"help":
			pass
	h.punch()
	return []


## The room's cleaning tool a helper wipes `cell` with: of the tools kept in homes here
## (the mop line in a bucket, the sponge line on a shelf, PRD 9.5) one their duties cover
## that works on this dirt, the one clearing most a press; else `fallback`.
func _room_clean_tool(duties: Array, cell: Vector2i, fallback: String) -> String:
	var mess: FloorMess = crew.game.floor_dirt.mess
	var best := ""
	for st: Station in crew.game.stations.values() + crew.game.highs.values():
		var t: String = st.kit_tool
		if t == "" or not duties.has(Staff.clean_duty(t)) or CleanTools.refusal(mess, cell, t, 0) != "":
			continue
		if best == "" or int(CleanTools.TOOLS[t].levels) > int(CleanTools.TOOLS[best].levels):
			best = t
	return best if best != "" else fallback


## The plates and cups set out for a ticket: [{dish, st}], `st` the worktop it is on
## (null: in someone's hands).
func _tagged(ticket: int) -> Array:
	var out := []
	for st: Station in crew.game.stations.values():
		if st.item == "dish" and st.dish != null and st.dish.ticket == ticket and st.dish.vessel != "":
			out.append({"dish": st.dish, "st": st})
	for hand: Player in crew.game.serving.hands():
		for d: Dish in hand.dishes:
			if d.ticket == ticket and d.vessel != "":
				out.append({"dish": d, "st": null})
	return out


## A ticket's lines not yet served with no plate or cup set out for them.
func _unplated(tk: Dictionary) -> Array[int]:
	var order: Tray = tk.order
	var with := {}
	for e: Dictionary in _tagged(int(tk.id)):
		with[e.dish.line] = true
	var out: Array[int] = []
	for li in order.lines.size():
		if not order._served(order.lines[li]) and not with.has(li):
			out.append(li)
	return out


## What a ticket still needs on its plates and in its cups: ingredient ids, a kind twice
## for two. A line with nothing set out needs all of it.
func _ticket_needs(tk: Dictionary) -> Array:
	var order: Tray = tk.order
	var by_line := {}
	for e: Dictionary in _tagged(int(tk.id)):
		by_line[e.dish.line] = e.dish
	var out: Array = []
	for li in order.lines.size():
		var l: Dictionary = order.lines[li]
		if order._served(l):
			continue
		if by_line.has(li):
			out.append_array((by_line[li] as Dish).needs_for(l.item))
		else:
			out.append_array(l.item.ingredients)
	return out


## The worktop holding a ticket's plate or cup that still needs `kind`, or null.
func _dish_needing(ticket: int, kind: String) -> Station:
	var tk: Dictionary = crew.game.serving.find_ticket(ticket)
	if tk.is_empty() or kind == "":
		return null
	for e: Dictionary in _tagged(ticket):
		if e.st == null:
			continue
		var d: Dish = e.dish
		if d.line >= 0 and d.line < tk.order.lines.size() and d.needs_for(tk.order.lines[d.line].item).has(kind):
			return e.st
	return null


## Plating up a ticket at the end (PRD 10.7): for each of its food items with no plate yet,
## a plate from the dish rack put under the loose food made for it (as "Plate it" does);
## then any more loose food that plate still needs lifted and put onto it.
## Drinks are not plated up: their cup is filled at the dispenser. null for nothing to do.
func _assemble_steps(h: Helper, ticket: int) -> Variant:
	var tk: Dictionary = crew.game.serving.find_ticket(ticket)
	if tk.is_empty() or h.held != "":
		return null
	var order: Tray = tk.order
	var out := []
	var plates := {}   # line -> [where its plate stands, what it still needs]
	for e: Dictionary in _tagged(ticket):
		if e.st != null and e.dish.line >= 0 and e.dish.line < order.lines.size():
			plates[e.dish.line] = [e.st.cell, (e.dish as Dish).needs_for(order.lines[e.dish.line].item)]
	var near := crew.room_view._assembly_cell()
	var taken := {}
	var new_plates := 0
	for li in order.lines.size():
		var l: Dictionary = order.lines[li]
		if order._served(l) or l.item.course == "drink" or plates.has(li) or _tagged(ticket).any(func(e: Dictionary) -> bool: return e.dish.line == li):
			continue
		var rack: Variant = crew.room_view.rack_with_plates()
		if rack == null or rack.count - new_plates <= 0:
			continue
		var src: Variant = crew.room_view.loose_for_line(l.item.ingredients, near, taken, ticket, h)
		if src == null:
			continue
		taken[src] = true
		crew._claims[src] = h
		new_plates += 1
		var needs: Array = l.item.ingredients.duplicate()
		for k: Variant in crew.room_view.loose_ings(crew.game.world.station_at(src)):
			needs.erase(k)
		plates[li] = [src, needs]
		out.append({"do": "take_plate", "at": rack.cell, "ticket": ticket, "line": li, "vessel": Tray.vessel_of(l.item)})
		out.append({"do": "under", "at": src})
	var lifts := 0
	for li: int in plates:
		var needs: Array = plates[li][1]
		while not needs.is_empty():
			var src: Variant = crew.room_view.loose_for_line(needs, near, taken, ticket, h)
			if src == null:
				break
			taken[src] = true
			crew._claims[src] = h
			for k: Variant in crew.room_view.loose_ings(crew.game.world.station_at(src)):
				needs.erase(k)
			lifts += 1
			out.append({"do": "lift", "at": src})
			out.append({"do": "onto", "at": plates[li][0]})
	return out if lifts > 0 or new_plates > 0 else null

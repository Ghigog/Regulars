class_name CrewAhead
extends RefCounted
## Dishes the cooks make ahead of any order. Each is an order shaped like a `game.tickets`
## entry (one line, a negative id, no guest) kept here, not on the rail: it is never carried,
## billed or shown. `CrewRoomView.world()` hands them to the board as tickets flagged `ahead`,
## so the usual fetch, prep and plating steps build them, ranked below every real order's task.
## A finished dish is untagged to -1 and the next guest to order it is given it (`_adopt`).

const FIRST_ID := -10   # ids count down from here; -1 is an unclaimed dish and -2 an orphaned one

var crew: Crew
var enabled := true   # off: no dish is started ahead (tests of other crew work set it)
var orders: Array[Dictionary] = []
var _next := FIRST_ID


func _init(crew_: Crew) -> void:
	crew = crew_


## Whether a dish's ticket is an order's (a guest's, or one made ahead), not unclaimed.
static func is_order(id: int) -> bool:
	return id >= 0 or id <= FIRST_ID


func clear() -> void:
	orders.clear()
	_next = FIRST_ID


func find(id: int) -> Dictionary:
	for o in orders:
		if int(o.id) == id:
			return o
	return {}


## Starts one more dish ahead when the room allows it and no real order has food to make.
func refill() -> void:
	var game: Game = crew.game
	if not enabled or game.phase != Game.Phase.SERVICE or not _cooks_hired() or _real_work_open():
		return
	var free := crew.room_view._free_surfaces()
	if JobBoard.ahead_room(free, _unplaced()) <= 0:
		return
	var item := _pick()
	if item.is_empty():
		return
	var order := Tray.new()
	order.assign(_next, [item])
	orders.append({"id": _next, "items": [item], "order": order, "ahead": true})
	_next -= 1


## Finished dishes are untagged to -1 and forgotten; orders whose dish left the menu are dropped.
func settle() -> void:
	var menu: Array = crew.game.menu_stock.tonight_menu()
	for o in orders.duplicate():
		var done := false
		for st: Station in crew.game.stations.values():
			if st.item == "dish" and st.dish != null and st.dish.ticket == int(o.id) and st.dish.is_ready(crew.game.menu.items):
				st.dish.ticket = -1
				st.dish.line = -1
				done = true
		if done or not menu.has(o.items[0]):
			orders.erase(o)


func _cooks_hired() -> bool:
	for h in crew.helpers:
		if (crew.game.staff.employee(h.person).get("duties", []) as Array).any(Staff.is_cooking):
			return true
	return false


func _real_work_open() -> bool:
	for task: Dictionary in crew.board.tasks.values():
		if not task.get("ahead", false) and task.type in ["fetch", "prep", "plate_up"]:
			return true
	return false


## Ahead orders with nothing of theirs set down on a worktop yet.
func _unplaced() -> int:
	var n := 0
	for o in orders:
		var placed := false
		for st: Station in crew.game.stations.values():
			if st.item == "dish" and st.dish != null and st.dish.ticket == int(o.id):
				placed = true
				break
		if not placed:
			n += 1
	return n


## The menu item with the fewest finished, unclaimed plates waiting (ties in menu order)
## that nobody is already making ahead and that the room can make; {} for none.
func _pick() -> Dictionary:
	var waiting := {}
	for st: Station in crew.game.stations.values():
		if st.item == "dish" and st.dish != null and st.dish.ticket == -1:
			var it := st.dish.item_of(crew.game.menu.items)
			if not it.is_empty():
				waiting[int(it.id)] = int(waiting.get(int(it.id), 0)) + 1
	for o in orders:
		waiting[int(o.items[0].id)] = int(waiting.get(int(o.items[0].id), 0)) + 1
	var best := {}
	var fewest := 1 << 30
	for it: Dictionary in crew.game.menu_stock.tonight_menu():
		if it.course == "drink" or not _makeable(it):
			continue
		var n: int = waiting.get(int(it.id), 0)
		if n < fewest:
			fewest = n
			best = it
	return best


## Every ingredient is in a box, and a tool in the room does its job.
func _makeable(it: Dictionary) -> bool:
	for kind: String in it.ingredients:
		if crew.game.menu_stock.storage_of(Pantry.source_of(kind)) == null:
			return false
		var job := Pantry.tool_of(kind) if Pantry.ITEMS.has(kind) else ""
		if not job in ["", "none"] and not crew.game.menu_stock.kitchen_tools().has(job):
			return false
	return true

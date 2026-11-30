class_name DishSlot
extends RefCounted
## A dish rack or cup stack kept in a storage slot (counter drawer, cabinet, shelf, fridge).
## It answers the way a standing rack or cup stack does (`type`, `cell`, `count`, `refresh`,
## `global_position`, `used`), so helpers, the night tidy and the chef's Use treat both
## alike. The count lives in `Kitchen` (`dishes_at`), keyed by cell and slot.

var game: Game
var type: String
var cell: Vector2i


func _init(game_: Game, type_: String, cell_: Vector2i) -> void:
	game = game_
	type = type_
	cell = cell_


var count: int:
	get:
		return game.kitchen.dishes_at(cell, type)
	set(n):
		game.kitchen.set_dishes(cell, type, n)


## The stand-in for a standing piece's `count` check: whether one more dish fits.
func has_room() -> bool:
	return count < Kitchen.DISH_CAPACITY[type]


var global_position: Vector3:
	get:
		return Grid.center(cell)


## Redraws the load the cell shows.
func refresh() -> void:
	game.world._show_boxes(cell)


## The cabinet or fridge door swings, as for an ingredient box.
func used() -> void:
	var st: Station = game.stations.get(cell)
	if game.highs.has(cell) and game.kitchen.dish_layer(cell, type) == "high":
		st = game.highs[cell]
	if st != null:
		st.used()

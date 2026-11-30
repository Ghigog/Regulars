class_name Beauty
extends RefCounted
## The restaurant's beauty rating: points from decor, floors, wall finishes and room size,
## a named grade for the points, and the price multiplier that grade earns. Pure sums,
## no scene (the Game side gathers the inputs: GameDecor.beauty_points).

## Grades, lowest first: "at" is the points needed, "mult" the blanket price multiplier.
const GRADES: Array[Dictionary] = [
	{"name": "Plain", "at": 0, "mult": 1.0},
	{"name": "Pleasant", "at": 100, "mult": 1.5},
	{"name": "Smart", "at": 250, "mult": 2.5},
	{"name": "Grand", "at": 500, "mult": 4.0},
]
## Size points: SIZE_FACTOR * sqrt(floored indoor cells), so doubling a room adds less than double.
const SIZE_FACTOR := 4.0


## pieces: [{"id", "tier"}] of placed decor; floors: kind -> tiles laid; finishes: id -> wall
## lengths covered; floored_cells: indoor floored cells (outdoor seating is not counted).
static func points(pieces: Array, floors: Dictionary, finishes: Dictionary, floored_cells: int) -> int:
	var total := SIZE_FACTOR * sqrt(maxf(floored_cells, 0))
	for p: Dictionary in pieces:
		total += Catalog.beauty_of(p.id, int(p.get("tier", 1)))
	for k: String in floors:
		total += Catalog.beauty_of("floor_" + k) * int(floors[k])
	for id: String in finishes:
		total += Catalog.beauty_of(id) * int(finishes[id])
	return roundi(total)


## {name, index, floor: points the grade starts at, next: points of the next grade, or -1 at the top}.
static func grade_for(pts: int) -> Dictionary:
	var i := 0
	for j in GRADES.size():
		if pts >= int(GRADES[j].at):
			i = j
	return {"name": GRADES[i].name, "index": i, "floor": int(GRADES[i].at),
		"next": int(GRADES[i + 1].at) if i + 1 < GRADES.size() else -1}


## "2.5" or "1": a multiplier as written in the menu note and on the receipt.
static func mult_text(mult: float) -> String:
	return String.num(mult, 2).trim_suffix(".0")


static func mult_for(pts: int) -> float:
	return float(GRADES[grade_for(pts).index].mult)

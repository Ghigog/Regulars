class_name Goals
extends RefCounted
## What a run must reach to be won, by difficulty. Easy is the five-star review; Medium adds a
## room for 10 and 10 guests seated at once; Hard adds a reputation above 90%. A goal that is
## ticked stays ticked. A run with no goals (infinite mode) is never won. Knows nothing about
## the scene.

const DIFFICULTIES: Array[String] = ["easy", "medium", "hard"]

const STARS := "stars"
const SEATS := "seats"
const AT_ONCE := "at_once"
const REP := "rep"

## Goal targets. (tunable)
const TARGET_STARS := 5
const TARGET_SEATS := 10
const TARGET_AT_ONCE := 10
const TARGET_REP := 90

const TARGETS := {STARS: TARGET_STARS, SEATS: TARGET_SEATS, AT_ONCE: TARGET_AT_ONCE, REP: TARGET_REP}
const LABELS := {
	STARS: "Get 5 stars",
	SEATS: "A restaurant that can serve 10 people",
	AT_ONCE: "10 people at once in your restaurant",
	REP: "Reputation above 90%",
}

var difficulty := "easy"
var ticked: Array[String] = []
## The best value seen so far for each goal id.
var best := {}


func _init(difficulty_: String = "easy") -> void:
	difficulty = difficulty_ if difficulty_ in DIFFICULTIES else "easy"


## The goal ids of a difficulty, in the order shown.
static func goals_for(difficulty_: String) -> Array[String]:
	match difficulty_:
		"easy":
			return [STARS]
		"medium":
			return [STARS, SEATS, AT_ONCE]
		"hard":
			return [STARS, SEATS, AT_ONCE, REP]
	return []


func goals() -> Array[String]:
	return goals_for(difficulty)


## Record this moment's numbers; returns the goal ids ticked for the first time by this call.
func observe(stars: float, seats: float, seated: float, reputation: float) -> Array[String]:
	var now := {STARS: stars, SEATS: seats, AT_ONCE: seated, REP: reputation}
	var fresh: Array[String] = []
	for id in goals():
		best[id] = maxf(float(best.get(id, 0.0)), float(now[id]))
		if id not in ticked and _reached(id, float(best[id])):
			ticked.append(id)
			fresh.append(id)
	return fresh


func _reached(id: String, value: float) -> bool:
	if id == REP:
		return value > TARGETS[id]
	return value >= TARGETS[id]


## (best so far clamped to the target, target)
func progress(id: String) -> Vector2i:
	var target: int = TARGETS[id]
	return Vector2i(clampi(int(float(best.get(id, 0.0))), 0, target), target)


func is_ticked(id: String) -> bool:
	return id in ticked


## True when every goal is ticked. False with no goals.
func all_met() -> bool:
	var list := goals()
	if list.is_empty():
		return false
	for id in list:
		if id not in ticked:
			return false
	return true


func label(id: String) -> String:
	return LABELS.get(id, "")


func to_dict() -> Dictionary:
	return {"difficulty": difficulty, "ticked": ticked.duplicate(), "best": best.duplicate()}


static func from_dict(d: Dictionary) -> Goals:
	var g := Goals.new(str(d.get("difficulty", "easy")))
	for id in d.get("ticked", []):
		if str(id) in TARGETS:
			g.ticked.append(str(id))
	var saved: Dictionary = d.get("best", {})
	for id in saved:
		g.best[str(id)] = float(saved[id])
	return g

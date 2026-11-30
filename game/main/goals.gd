class_name GameGoals
extends RefCounted
## The run's goals in play: ticks them from the room, the crowd, the reputation and the critic's
## stars, announces each new one, and remembers the difficulty picked on the title card.

var game: Game
var today: Array[String] = []   # goals ticked since the last receipt; the night's end copies them to last_day


func _init(game_: Game) -> void:
	game = game_


## Every frame in BUILD and SERVICE: note this moment's numbers and announce new ticks.
func check() -> void:
	if game.phase != Game.Phase.BUILD and game.phase != Game.Phase.SERVICE:
		return
	for id in game.goals_state.observe(_stars(), seats(), game.seat_taken.size(), game.ledger.reputation):
		_announce(id)


## After the receipt: the critic's stars of the night just ended count even if no frame saw them.
func observe_review() -> void:
	var stars := maxf(_stars(), float(game.last_day.get("review", {}).get("stars", 0)))
	game.goals_state.observe(stars, seats(), game.seat_taken.size(), game.ledger.reputation)


## At the receipt: tick what the night's review earned, then hand the receipt what ticked today.
func settle() -> void:
	var stars := maxf(_stars(), float(game.last_day.get("review", {}).get("stars", 0)))
	for id in game.goals_state.observe(stars, seats(), game.seat_taken.size(), game.ledger.reputation):
		_announce(id)
	stamp_day()


## After last_day is rebuilt: the receipt carries the goals ticked since the last one.
func stamp_day() -> void:
	game.last_day["goals"] = today.duplicate()
	today.clear()


func _stars() -> float:
	return float(game.critic.last_review.get("stars", 0))


## Seats at every table of the room.
func seats() -> int:
	var n := 0
	for t: Dictionary in game.tables.list:
		var lead := game.paying.table_by_number(int(t.pieces.min()))
		if lead != null:
			n += game.tables.seats_of(lead).size()
	return n


func _announce(id: String) -> void:
	today.append(id)
	game.last_day["goals"] = today.duplicate()
	game.hud.day_ui.say("Goal reached: %s" % game.goals_state.label(id))
	var at := game.chefs[0].position + Vector3(0, 1.5, 0) if not game.chefs.is_empty() else Vector3(0, 1.5, 0)
	game.audio.burst(at, "stars")
	game.audio.sfx("perfect")


func choose_difficulty(id: String) -> void:
	if id not in Goals.DIFFICULTIES:
		return
	var cfg := ConfigFile.new()
	cfg.load(game.theme_path)   # keeps the theme saved beside it
	cfg.set_value("run", "difficulty", id)
	cfg.save(game.theme_path)
	Game._difficulty = id
	Game._difficulty_picked = true


func remembered_difficulty() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(game.theme_path) == OK:
		var id := str(cfg.get_value("run", "difficulty", "easy"))
		if id in Goals.DIFFICULTIES:
			return id
	return "easy"

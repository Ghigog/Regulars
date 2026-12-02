extends SceneTree
## Profiles the scene boot that test/helpers/game_case.gd repeats in every before_each.
##
##   godot --headless --import                                   # once, fresh checkout
##   godot --headless -s tools/profile_tests.gd                  # 30 boots
##   godot --headless -s tools/profile_tests.gd -- runs=60       # more boots
##
## Prints (1) how many test methods / files run the game_case before_each, (2) the per-test
## boot split: load, instantiate, add_child (_ready of Game), game_case's set-up, free,
## and (3) the share of boot spent in game/build/. Method is in docs/TEST_PERF.md.
## Nothing under game/, sim/ or test/ is changed: for (3) the build scripts' source is
## rewritten IN MEMORY (each static func gets a timing wrapper) and never saved.

const BUILD_SCRIPTS := [
	"res://game/build.gd", "res://game/build/stations.gd", "res://game/build/station_body.gd",
	"res://game/build/food.gd", "res://game/build/clean.gd", "res://game/build/seat_card.gd",
]
const TEST_DIR := "res://test/unit/"

var runs := 30


func _initialize() -> void:
	await process_frame   # autoloads and the root are ready only after the first frame
	await _main()


func _main() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("runs="):
			runs = int(a.get_slice("=", 1))
	_count_tests()
	var plain := _boot_many("plain")
	_report("Plain boot (no instrumentation)", plain)
	var wrapped := _instrument()
	var inst := _boot_many("instrumented")
	_report("Instrumented boot (timing wrappers on %d build funcs)" % wrapped, inst)
	var b := _build_numbers()
	var cold: float = _med(inst.boot) # placeholder to keep names short
	print("\n--- game/build/ share (instrumented runs, boots 2..N, caches warm) ---")
	print("build time per boot : %.1f ms (median), %d outermost calls per boot" % [b.ms, b.calls])
	print("share of boot       : %.0f%% of the instrumented boot (%.1f ms)" % [100.0 * b.ms / cold, cold])
	print("share vs plain boot : %.0f%% (instrumented build ms / plain boot ms; wrappers inflate it a little)" % [100.0 * b.ms / _med(plain.boot)])
	print("first (cold-cache) boot, plain: %.1f ms vs warm median %.1f ms" % [plain.boot[0], _med(plain.boot)])
	quit()


# ------------------------------------------------------------------ counting

func _count_tests() -> void:
	var files := 0
	var methods := 0
	var all_methods := 0
	var all_files := 0
	var cases := {}   # helper path -> extends game_case (directly or via helper)
	for f in DirAccess.get_files_at(TEST_DIR):
		if not f.ends_with(".gd"):
			continue
		var src := FileAccess.get_file_as_string(TEST_DIR + f)
		var n := src.count("\nfunc test_") + (1 if src.begins_with("func test_") else 0)
		all_files += 1
		all_methods += n
		if src.contains('extends "res://test/helpers/game_case.gd"'):
			files += 1
			methods += n
	print("test files: %d, test methods: %d" % [all_files, all_methods])
	print("files extending game_case.gd: %d, methods running its before_each: %d (%.0f%% of methods)\n"
			% [files, methods, 100.0 * methods / maxf(all_methods, 1)])


# ------------------------------------------------------------------ boot

## One boot as game_case.before_each does it. Returns phase times in ms.
func _boot_once() -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var scene: PackedScene = load("res://game/main.tscn")
	var t1 := Time.get_ticks_usec()
	var game = scene.instantiate()
	var t2 := Time.get_ticks_usec()
	game.first_night = false
	root.add_child(game)   # _ready of Game runs here, as add_child_autofree does
	var t3 := Time.get_ticks_usec()
	game.set_process(false)
	game.best_path = "user://regulars_best_test.json"
	game.theme_path = "user://regulars_theme_test.cfg"
	game.arrivals.assign([{"time": 99999.0, "idx": 13}])
	game.menu_stock.test_kitchen()
	for p in game.town.people:
		p.likes = []
		p.dislikes = []
		p.tolerance = {"food": 3, "service": 3, "clean": 3}
	game.floor_dirt.drops = false
	game.price_mult = 1.0
	game.menu_stock.clear_walls()
	var t4 := Time.get_ticks_usec()
	root.remove_child(game)
	game.free()   # GUT's autofree frees after the test
	var t5 := Time.get_ticks_usec()
	return {"load": (t1 - t0) / 1000.0, "inst": (t2 - t1) / 1000.0, "ready": (t3 - t2) / 1000.0,
			"setup": (t4 - t3) / 1000.0, "free": (t5 - t4) / 1000.0, "boot": (t4 - t0) / 1000.0}


func _boot_many(_label: String) -> Dictionary:
	var out := {"load": [], "inst": [], "ready": [], "setup": [], "free": [], "boot": []}
	for i in runs:
		var r := _boot_once()
		for k in out:
			out[k].append(r[k])
	return out


func _med(a: Array) -> float:
	var s := a.duplicate()
	s.sort()
	return s[s.size() / 2]


func _report(title: String, d: Dictionary) -> void:
	print("--- %s, %d boots, median ms ---" % [title, runs])
	for k in ["load", "inst", "ready", "setup", "free", "boot"]:
		print("  %-6s %8.1f" % [k, _med(d[k])])
	print("  (boot = load + inst + ready + setup; free is the teardown, extra)\n")


# ------------------------------------------------------------------ instrumentation

## Rewrites each build script in memory: every `static func f(args) -> T:` becomes
## `_p_f` and a same-signature `f` wrapper times it, counting only the outermost call.
## Returns the number of functions wrapped.
func _instrument() -> int:
	var re := RegEx.create_from_string("^static func (\\w+)\\((.*)\\)( -> [\\w\\.\\[\\]]+)?:(.*)$")
	var total := 0
	Engine.set_meta("bp", {"d": 0, "t": 0, "n": 0})   # depth, microseconds, calls
	for path: String in BUILD_SCRIPTS:
		var lines := FileAccess.get_file_as_string(path).split("\n")
		var out := PackedStringArray()
		for line in lines:
			var m := re.search(line)
			if m == null or m.get_string(1).begins_with("_p_"):
				out.append(line)
				continue
			var fname := m.get_string(1)
			var params := m.get_string(2)
			var ret := m.get_string(3)
			var names := PackedStringArray()
			for p in _split_params(params):
				names.append(p.strip_edges().split(":")[0].split("=")[0].strip_edges())
			var call := "_p_%s(%s)" % [fname, ", ".join(names)]
			var body := "\tvar _b: Dictionary = Engine.get_meta(\"bp\")\n\tvar _o: bool = _b.d == 0\n\t_b.d += 1\n\tvar _t := Time.get_ticks_usec()\n"
			if ret.strip_edges() == "-> void":
				body += "\t%s\n\t_b.d -= 1\n\tif _o:\n\t\t_b.t += Time.get_ticks_usec() - _t\n\t\t_b.n += 1" % call
			else:
				body += "\tvar _r = %s\n\t_b.d -= 1\n\tif _o:\n\t\t_b.t += Time.get_ticks_usec() - _t\n\t\t_b.n += 1\n\treturn _r" % call
			out.append("static func %s(%s)%s:\n%s" % [fname, params, ret, body])
			out.append("static func _p_%s(%s)%s:%s" % [fname, params, ret, m.get_string(4)])
			total += 1
		var src := "\n".join(out)
		var s := load(path) as GDScript
		s.source_code = src
		var err := s.reload()
		if err != OK:
			push_error("could not instrument %s: %d" % [path, err])
			quit(1)
	return total


func _split_params(s: String) -> PackedStringArray:
	var out := PackedStringArray()
	var depth := 0
	var cur := ""
	for c in s:
		if c in "([{":
			depth += 1
		elif c in ")]}":
			depth -= 1
		if c == "," and depth == 0:
			out.append(cur)
			cur = ""
		else:
			cur += c
	if cur.strip_edges() != "":
		out.append(cur)
	return out


## Build time and call count of one boot, from the counters, measured on extra boots.
func _build_numbers() -> Dictionary:
	var ms := []
	var calls := []
	for i in 10:
		var b: Dictionary = Engine.get_meta("bp")
		b.t = 0
		b.n = 0
		_boot_once()
		ms.append(b.t / 1000.0)
		calls.append(b.n)
	return {"ms": _med(ms), "calls": int(_med(calls))}

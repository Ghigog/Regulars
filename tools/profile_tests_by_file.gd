## Lists where the test suite spends its time, per file and per test method.
##
##   godot --headless -s addons/gut/gut_cmdln.gd -gexit -gjunit_xml_file=/tmp/j.xml
##   godot --headless -s tools/profile_tests_by_file.gd -- xml=/tmp/j.xml top=10 methods=5
##
## Reads GUT's JUnit XML (it carries the time of every file and method), prints the top files
## with their share of the total, and the slowest methods of each. Touches nothing.
extends SceneTree


func _init() -> void:
	var xml := "/tmp/j.xml"
	var top := 10
	var methods := 5
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() != 2:
			continue
		match kv[0]:
			"xml": xml = kv[1]
			"top": top = int(kv[1])
			"methods": methods = int(kv[1])
	var files := _read(xml)
	if files.is_empty():
		push_error("no test files in %s" % xml)
		quit(1)
		return
	files.sort_custom(func(a, b): return a.time > b.time)
	var total := 0.0
	for f in files:
		total += f.time
	print("%d files, %.1f s in tests (GUT's own times)" % [files.size(), total])
	for i in mini(top, files.size()):
		var f: Dictionary = files[i]
		print("%2d. %6.1f s %5.1f%%  %s  (%d tests)" % [i + 1, f.time, 100.0 * f.time / total, f.name, f.tests.size()])
		var ts: Array = f.tests
		ts.sort_custom(func(a, b): return a[1] > b[1])
		for j in mini(methods, ts.size()):
			print("        %5.2f s  %s" % [ts[j][1], ts[j][0]])
	quit()


func _read(path: String) -> Array:
	var out := []
	var p := XMLParser.new()
	if p.open(path) != OK:
		return out
	var cur := {}
	while p.read() == OK:
		if p.get_node_type() != XMLParser.NODE_ELEMENT:
			continue
		match p.get_node_name():
			"testsuite":
				cur = {"name": p.get_named_attribute_value_safe("name"), "time": float(p.get_named_attribute_value_safe("time")), "tests": []}
				out.append(cur)
			"testcase":
				cur.tests.append([p.get_named_attribute_value_safe("name"), float(p.get_named_attribute_value_safe("time"))])
	return out

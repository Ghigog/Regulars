extends GutTest
## A dining wall's wainscot and rail stop at the face of a knee-high wall that meets
## them, and still run right into a tall corner.

const LOW_FACE := 4.0 - Scenery.WALL_T / 2

var _theme := ""


func before_each():
	_theme = Scenery.theme_id


func after_each():
	Scenery.theme_id = _theme


## A 4x3 plank room: tall back wall along y = 0, tall wall on the left, knee-high
## wall on the right (a street edge), so the back wall ends at the low wall.
func _room() -> Node3D:
	var plan := Floorplan.new(Rect2i(0, 0, 8, 8))
	plan.fill(Rect2i(0, 0, 4, 3), "planks")
	var root := Node3D.new()
	add_child_autofree(root)
	Scenery.build_room(root, plan, Vector2i(-9, -9))
	return root


## [min x, max x] over the wainscot and rail boxes standing on the back wall.
func _extent(root: Node3D) -> Array:
	var lo := INF
	var hi := -INF
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		if not n is MeshInstance3D:
			continue
		var sz: Vector3 = n.mesh.get_aabb().size
		var diner := (is_equal_approx(sz.y, 0.82) and is_equal_approx(sz.z, 0.05)) or (is_equal_approx(sz.y, 0.06) and is_equal_approx(sz.z, 0.09))
		var sea := is_equal_approx(sz.y, 0.3) and is_equal_approx(sz.z, 0.04)
		if not (sea if Scenery.seaside() else diner) or absf(n.position.z) > 0.05:
			continue
		lo = minf(lo, n.position.x - sz.x / 2)
		hi = maxf(hi, n.position.x + sz.x / 2)
	return [lo, hi]


func _check(theme: String) -> void:
	Scenery.theme_id = theme
	var e := _extent(_room())
	assert_lt(e[1], LOW_FACE + 0.001, "%s: wainscot stops at the low wall's room face" % theme)
	assert_gt(e[1], LOW_FACE - 0.001, "%s: and reaches it" % theme)
	assert_lt(e[0], 0.001, "%s: still runs into the tall corner" % theme)


func test_diner_wainscot_stops_at_low_wall():
	_check("diner")


func test_seaside_clapboard_stops_at_low_wall():
	_check("seaside")


## Every box mesh under `root` as [centre, size, colour], in the room's frame.
func _boxes(root: Node3D) -> Array:
	var out := []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		if n is MeshInstance3D:
			var m: MeshInstance3D = n
			var mat := m.material_override as ShaderMaterial
			if mat == null:
				continue
			var bb := m.global_transform * m.mesh.get_aabb()
			out.append([bb.get_center(), bb.size, mat.get_shader_parameter("albedo")])
	return out


## The back wall (z in -T..0 at y = 0) ends at x = 4 + T/2, flush with the low
## wall's street face. Its cut face must sit inside that end, and the low wall's
## cap must not overhang it or share a plane with the cut face.
func _corner(theme: String) -> void:
	Scenery.theme_id = theme
	var root := _room()
	var end := 4.0 + Scenery.WALL_T / 2
	var cut := Color(Scenery.t().cut)
	var cuts := []
	var caps := []
	for b: Array in _boxes(root):
		var c: Vector3 = b[0]
		var sz: Vector3 = b[1]
		if b[2].is_equal_approx(cut) and sz.y > Scenery.CUT_H + 0.5 and absf(c.x - end) < 0.1:
			cuts.append(b)
		if b[2].is_equal_approx(Color(Scenery.t().wall)) and absf(sz.y - 0.12) < 0.001 and absf(c.x - 4.0) < 0.2:
			caps.append(b)
	assert_eq(cuts.size(), 1, "%s: one coral cut face" % theme)
	assert_eq(caps.size(), 1, "%s: one cap on the low wall" % theme)
	if cuts.is_empty() or caps.is_empty():
		return
	var cut_out: float = cuts[0][0].x + cuts[0][1].x / 2
	var cap_out: float = caps[0][0].x + caps[0][1].x / 2
	assert_lt(cut_out, end - 0.001, "%s: cut face stays inside the slab's end" % theme)
	assert_lt(cap_out, end + 0.001, "%s: cap does not poke past the slab's end" % theme)
	assert_gt(absf(cut_out - cap_out), 0.001, "%s: cut face and cap end do not share a plane" % theme)
	# No tall slab reaches past the cut face either.
	for b: Array in _boxes(root):
		if b[1].y > Scenery.CUT_H + 0.5 and not b[2].is_equal_approx(cut) and absf(b[0].z + Scenery.WALL_T / 2) < 0.01:
			assert_lt(b[0].x + b[1].x / 2, cut_out + 0.001, "%s: slab ends at the cut face" % theme)


func test_diner_cut_face_corner_is_clean():
	_corner("diner")


func test_seaside_cut_face_corner_is_clean():
	_corner("seaside")

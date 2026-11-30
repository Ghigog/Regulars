extends GutTest
## Chefs and helpers have painted-wood mitts; guests keep cream ones.


func _mats(peg: Peg) -> Array:
	var out: Array = []
	for hand: Node3D in peg._hands:
		for mi: Node in hand.get_children():
			out.append((mi as MeshInstance3D).material_override)
	return out


func _albedos(peg: Peg) -> Array:
	return _mats(peg).map(func(m: ShaderMaterial): return m.get_shader_parameter("albedo"))


func _check_wood(peg: Peg) -> void:
	var mats := _mats(peg)
	assert_eq(mats.size(), 6, "mitt, thumb, cuff on two hands")
	for i in [0, 1, 3, 4]:
		assert_eq(mats[i].get_shader_parameter("albedo"), Color(Build.WOOD))
		assert_eq(mats[i].get_shader_parameter("grain"), 1.0, "wood grain")
	assert_eq(mats[2].get_shader_parameter("albedo"), Color(Build.WOOD_DARK))
	assert_eq(mats[5].get_shader_parameter("albedo"), Color(Build.WOOD_DARK))


func test_chef_hands_are_wood():
	var p := Peg.chef()
	add_child_autofree(p)
	_check_wood(p)


func test_helper_hands_are_wood():
	var p := Peg.guest("Ada", true)
	add_child_autofree(p)
	_check_wood(p)


func test_guest_hands_stay_cream():
	var p := Peg.guest("Ada")
	add_child_autofree(p)
	var cols := _albedos(p)
	assert_eq(cols[0], Color(Peg.MITT))
	assert_eq(cols[1], Color(Peg.MITT))
	assert_null(_mats(p)[0].get_shader_parameter("grain"))

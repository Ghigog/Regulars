extends GutTest
# The ink hull must not tear at crisp lathe rims: one push direction per position.


func test_lathe_ink_direction_is_shared_while_normals_split() -> void:
	var m := Build.lathe_mesh([[0.0, 0.0], [0.3, 0.0], [0.3, 0.2], [0.0, 0.2]], 12)
	var arr := m.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var ink: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM0]
	assert_eq(ink.size(), verts.size() * 3, "CUSTOM0 carries an ink direction per vertex")
	var first := {}
	var split := false
	for i in verts.size():
		var d := Vector3(ink[i * 3], ink[i * 3 + 1], ink[i * 3 + 2])
		var k := Vector3i((verts[i] * 1000.0).round())
		if first.has(k):
			assert_lt((first[k][0] as Vector3).distance_to(d), 0.001, "same ink direction at %s" % verts[i])
			if (first[k][1] as Vector3).distance_to(normals[i]) > 0.1:
				split = true
		else:
			first[k] = [d, normals[i]]
	assert_true(split, "surface normals stay split at the rim")

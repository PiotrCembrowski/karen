extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var head = preload("Head.gd").new()
	root.add_child(head)
	var expected: Array = []
	for level in [0,1]:
		head.build(level)
		var total := 0
		var verts := 0
		for p in head.pieces:
			assert(p.material_override != null)
			var mesh: ArrayMesh = p.mesh
			total += mesh.surface_get_array_index_len(0)/3
			verts += mesh.surface_get_array_len(0)
			for shape in mesh.surface_get_blend_shape_arrays(0):
				assert(shape[Mesh.ARRAY_VERTEX].size()==mesh.surface_get_array_len(0))
				assert(shape[Mesh.ARRAY_VERTEX].to_byte_array().size()>0)
		print("LOD",level," imported vertices ",verts," triangles ",total)
		assert(total == [300484,144646][level])
		assert(head.keys.size()==66)
		if level==0: expected = head.keys.keys()
		else:
			for k in expected: assert(head.keys.has(k))
		for i in head.POSES.size():
			head.pose(i)
			for k in head.target: assert(head.keys.has(k))
			head.advance(.4)
			for k in head.keys: assert(head.w(k)>=0. and head.w(k)<=1.)
		for k in head.keys:
			head.target = {k:1.}
			head.advance(2.)
			var pair = head.keys[k][0]
			assert(pair[0].get_blend_shape_value(pair[1])>.99)
		head.pose(0)
		head.advance(2.)
		for k in head.keys: assert(head.w(k)<.0001)
	print("PASS head import, morph lengths, poses, controls and neutral reset")
	quit()

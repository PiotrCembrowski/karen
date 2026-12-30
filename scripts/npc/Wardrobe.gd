extends RefCounted

# Profiles are height, half width, depth and forward offset in metres.
static func garment(parent: Node3D, rings: Array, mat: Material, bob := false) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 104 if bob else 24
	for i in rings.size():
		var r: Vector4 = rings[i]
		var t := float(i)/(rings.size()-1)
		for j in sides+1:
			var u := float(j)/sides
			var a := u*TAU
			var p := Vector3(r.y*sin(a), r.x, r.z*cos(a)+r.w)
			if bob:
				p.y += smoothstep(.38,1.,t)*smoothstep(.52,.98,-cos(a))*(.205+.049*sin(a))
				p.y += smoothstep(.51,1.,t)*smoothstep(-.63,.65,cos(a))*.104
				p.y += t*t*(.029*sin(a)+.004*sin(19*a))
				p.x += .026*pow(1.-t,4) + .014*sin(t*4.4)*smoothstep(.41,1.,-cos(a))
				p *= 1.+.022*sin(a*18.+t*3.)*t
				p.x += .016*sin(t*PI)*sin(a)
				p.z += .012*sin(t*PI)*cos(a)
			st.set_uv(Vector2(u,t))
			st.add_vertex(p)
			if i and j:
				var k := i*(sides+1)+j
				for n: int in [k-sides-2,k-sides-1,k,k,k-1,k-sides-2]: st.add_index(n)
	st.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	node.material_override = mat
	parent.add_child(node)
	return node

static func cut(head: Node3D, color: Color, bob: bool) -> MeshInstance3D:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/Hair.gdshader")
	mat.set_shader_parameter("tint",color)
	var rings := [Vector4(.151,.001,.001,0),Vector4(.145,.044,.061,0),Vector4(.126,.079,.095,0),Vector4(.095,.098,.118,.004),Vector4(.056,.104,.121,.011)]
	if bob:
		rings.append_array([Vector4(.01,.108,.122,.015),Vector4(-.05,.111,.117,.014),Vector4(-.114,.106,.114,.011),Vector4(-.136,.098,.103,.012)])
	else:
		rings.push_back(Vector4(.044,.094,.1,.018))
	return garment(head,rings,mat,bob)

static func trim(parent: Node3D, pos: Vector3, size: Vector3, color: Color, ring := false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if ring:
		var shape := TorusMesh.new()
		shape.inner_radius = .38
		shape.outer_radius = .5
		shape.rings = 28
		shape.ring_segments = 8
		node.mesh = shape
		node.rotation.x = PI/2
	else:
		node.mesh = BoxMesh.new()
	node.position = pos
	node.scale = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = .8 if ring else .09
	mat.roughness = .24 if ring else .53
	node.material_override = mat
	parent.add_child(node)
	return node

static func accessories(head: Node3D, torso: Node3D) -> Node3D:
	var gold := Color("e7b064")
	var amber := Color("532b19")
	for s: int in [-1,1]:
		var hoop := trim(head,Vector3(s*.103,-.081,-.008),Vector3(.034,.043,.046),gold,true)
		hoop.rotation.y = s*.96
		var rim := trim(head,Vector3(s*.042,.128,-.091),Vector3(.079,.063,.056),amber,true)
		rim.rotation.x -= .46
		var lens := MeshInstance3D.new()
		lens.mesh = SphereMesh.new()
		rim.add_child(lens)
		lens.scale = Vector3(.84,.064,.85)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color("261d19")
		glass.roughness = .14
		lens.material_override = glass
		trim(head,Vector3(.082*s,.105,-.027),Vector3(.007,.009,.138),amber).rotation.x=.34
	trim(head,Vector3(0,.134,-.091),Vector3(.022,.007,.008),amber)
	var leather := Color("965d34")
	var bag := Node3D.new()
	torso.add_child(bag)
	bag.position = Vector3(-.171,1.43,.017)
	trim(bag,Vector3(-.069,-.547,.143),Vector3(.135,.234,.29),leather)
	trim(bag,Vector3(-.07,-.473,.151),Vector3(.144,.088,.29),leather.lightened(.09))
	trim(bag,Vector3(-.074,-.507,.298),Vector3(.049,.036,.012),gold)
	for s: int in [-1,1]:
		var strap := trim(bag,Vector3(-.036,-.214,.062+.096*s),Vector3(.027,.495,.012),leather)
		strap.rotation = Vector3(-.27,-.11,-.16)
		trim(bag,Vector3(-.067,-.422,.124+.096*s),Vector3(.035,.045,.042),gold,true)
	return bag

static func linen() -> StandardMaterial3D:
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color("fff1dc")
	cloth.roughness = .86
	return cloth

extends Node3D

var blocks: Array[Rect2] = []
var doors: Array[Node3D] = []
var products: Array[Vector3] = []
var materials := {}
var cube := BoxMesh.new()
const WHITE := "ebeee7"
const INK := "153641"
const TEAL := "008d80"
const RED := "e44632"

func material(color: String) -> StandardMaterial3D:
	if not materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = .62 if color == WHITE else .39
		if color == "ffffee":
			mat.emission_enabled = true
			mat.emission = Color.WHITE * 2
		if color.length() == 8:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		materials[color] = mat
	return materials[color]

func box(pos: Vector3, size: Vector3, color: String, solid: bool = false) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = cube
	mesh.material_override = material(color)
	mesh.scale = size
	mesh.position = pos
	add_child(mesh)
	if solid:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var rect := BoxShape3D.new()
		rect.size = size
		shape.shape = rect
		body.position = pos
		add_child(body)
		body.add_child(shape)
		if size.y < 4:
			blocks.append(Rect2(Vector2(pos.x-size.x/2,pos.z-size.z/2),Vector2(size.x,size.z)).grow(.42))
	return mesh

func sign_at(title: String,pos: Vector3,width: float,color: String = TEAL) -> void:
	box(pos,Vector3(width,.58,.07),color)
	var label := Label3D.new()
	label.text = title
	label.position = pos + Vector3(0,0,.045)
	label.font_size = 82
	label.pixel_size = minf(.005,width/(title.length()*58))
	label.outline_size = 0
	add_child(label)

func shelf(x: float,z: float,cold: bool = false) -> void:
	box(Vector3(x,1,z),Vector3(1,2,5),INK if cold else "a4b5ba",true)
	var batch := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var package := BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	package.material = mat
	mm.mesh = package
	mm.instance_count = 240
	batch.multimesh = mm
	add_child(batch)
	var index := 0
	for level in 5:
		var y := .15+.39*level
		box(Vector3(x,y,z),Vector3(1.48,.06,5),WHITE)
		for side: int in [-1,1]:
			for j in 24:
				var pos := Vector3(x+side*.59,y+.18,z-2.3+j*.2)
				mm.set_instance_transform(index,Transform3D(Basis.from_scale(Vector3(.24,.27+.03*sin(j*3.1+level),.18)).rotated(Vector3.UP,.055*sin(j+level)),pos))
				mm.set_instance_color(index,Color([RED,"e9b837","356da1",WHITE,"66a54d"][(level+floori(j/4.0))%5]))
				index += 1
			if cold:
				box(Vector3(x+side*.74,y+.33,z),Vector3(.02,.04,5),"ffffee")
	products.append(Vector3(x,1,z+2.55))
	sign_at("$1.49",products.back(),1,RED)

var env := Environment.new()
var sun := DirectionalLight3D.new()

func _ready() -> void:
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("bedced")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e6efff")
	env.ambient_light_energy = .58
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .95
	sun.directional_shadow_max_distance = 30
	sun.shadow_blur = 1.65
	sun.light_color = Color("fff3df")
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)

	sun.rotation_degrees = Vector3(-58,32,0)
	sun.light_energy = .38
	add_child(sun)
	box(Vector3.ZERO-Vector3.UP*.1,Vector3(50,.2,60),"69737b")
	var floor_mat := ShaderMaterial.new()
	floor_mat.shader = preload("res://shaders/Surface.gdshader")
	floor_mat.set_shader_parameter("tint", Color("898580"))
	box(Vector3(0,-.045,-1),Vector3(30,.1,30),"d6d5cb").material_override = floor_mat
	for i in range(-14,15,2):
		box(Vector3(i,.006,-1),Vector3(.013,.002,30),"726f69")
		box(Vector3(0,.006,i),Vector3(30,.002,.013),"726f69")
	box(Vector3(0,5,-1),Vector3(30,.15,30),"acbaba").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	box(Vector3(0,2.5,-16),Vector3(30,5,.25),WHITE,true)
	for side: int in [-1,1]:
		box(Vector3(side*15,2.5,-1),Vector3(.2,5,30),WHITE,true)
		box(Vector3(side*8.4,2.5,14),Vector3(13.2,5,.15),"85bbcf55",true)
		box(Vector3(side*8.4,1,14),Vector3(13.2,.15,.2),TEAL)
		doors.append(box(Vector3(side*.9,1.4,14),Vector3(1.8,2.8,.08),"a1d6e980"))
		box(Vector3(side*4,4,13),Vector3(.28,.25,.5),INK).rotation.x = -.52
		for i in 4:
			var x := side*(3+i*3)
			box(Vector3(x,.52,21),Vector3(2,1,4),[RED,WHITE,INK,TEAL][i])
			box(Vector3(x,1.2,21),Vector3(1.8,.65,2.3),"344e5f")
	for z in range(-13,14,4):
		for x in range(-12,13,4):
			box(Vector3(x,4.84,z),Vector3(.42,.06,3),"ffffee")
	for i in 4:
		var x := -1.15-i*3.35
		box(Vector3(x,.47,1),Vector3(1.04,.94,3.8),TEAL,true)
		box(Vector3(x,.98,1),Vector3(1.1,.1,3.8),INK)
		box(Vector3(x,1.26,.15),Vector3(.48,.44,.17),"293645")
		box(Vector3(x,1.28,.25),Vector3(.41,.32,.04),"ffffee")
		box(Vector3(x,2,2.6),Vector3(.06,3.9,.06),INK)
		sign_at("01  OPEN" if i == 0 else "0%d  CLOSED"%(i+1),Vector3(x,3.3,2.6),2.1,TEAL if i == 0 else RED)
	for x in [-12,-8,-4,0,4]:
		shelf(x,-8,x == -12)
	sign_at("FRESH   /   DAIRY",Vector3(-10,3,-15.8),7)
	sign_at("GROCERIES",Vector3(0,3,-15.8),6)
	box(Vector3(10,1.6,-10),Vector3(9,3.2,.18),WHITE,true)
	box(Vector3(5.5,1.6,-14),Vector3(.18,3.2,4),WHITE,true)
	box(Vector3(7,1.15,-9.88),Vector3(1.3,2.3,.09),INK)
	sign_at("STAFF ONLY",Vector3(7,2.65,-9.8),3,INK)
	sign_at("MANAGER",Vector3(10,3.7,-14),4)
	for i in 2:
		var z := -5+i*6
		box(Vector3(11,.5,z),Vector3(5,1,3),"ab7646",true)
		sign_at(["BAKERY","PRODUCE"][i],Vector3(11,2.5,z),4)
		for j in 60:
			box(Vector3(9+j%12*.35,1.14,z-1+floori(j/12.0)*.46),Vector3(.31,.28,.4),"e7ac55" if not i else ["76ac37",RED][int(j>29)])
	box(Vector3(10,.6,9),Vector3(6,1.2,1.3),TEAL,true)
	sign_at("CUSTOMER SERVICE",Vector3(10,2.8,9),6)
	box(Vector3(3,.55,10),Vector3(1.6,1.1,1.6),RED,true)
	for j in 16:
		box(Vector3(2.44+j%4*.37,1.27,9.44+floori(j/4.0)*.37),Vector3(.32,.34,.32),"ffc445")
	products.append(Vector3(3,1.6,10))
	sign_at("SALE   $1.49",Vector3(3,1.95,10),2,RED)
	for j in 6:
		var cart_x := -4-j*.63
		box(Vector3(cart_x,.68,12),Vector3(.56,.5,.92),"8b9ea899",true)
		for edge: int in [-1,1]:
			box(Vector3(cart_x+edge*.26,.92,12),Vector3(.04,.04,.94),INK)
			box(Vector3(cart_x+edge*.23,.3,12),Vector3(.04,.38,.04),INK)
			for axle: int in [-1,1]:
				box(Vector3(cart_x+edge*.23,.095,12+axle*.34),Vector3(.09,.18,.16),INK)
			box(Vector3(cart_x+edge*.23,.2,12),Vector3(.05,.06,.85),INK)
		box(Vector3(-4-j*.63,.97,12.46),Vector3(.6,.09,.09),RED)
		box(Vector3(5,.1+j*.12,12),Vector3(.65,.15,.53),TEAL if j%2 else INK)
	box(Vector3(11,.42,-14),Vector3(2,.84,1),INK,true)
	box(Vector3(11,1.22,-14),Vector3(.75,.56,.14),"58616b")
	for i in 4:
		box(Vector3(-1.15-i*3.35,1.04,1.12),Vector3(.9,.03,.38),"81919c")
		box(Vector3(-1.15-i*3.35,1.06,1.12),Vector3(.62,.02,.055),RED)
	for x in [-9,0,9]:
		for z in [-6,6]:
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(x,4.4,z)
			lamp.light_energy = .49
			lamp.omni_range = 8
			add_child(lamp)
	sign_at("RETURNS   /   Receipt required. Volume optional.",Vector3(10,1.55,9),6,INK)
	sign_at("SMILES GUARANTEED*",Vector3(-3.1,2.52,-1.7),3.7,RED)
	sign_at("FRESHWAY     +     Open every day",Vector3(0,3.8,13.8),7)
	for i in 4:
		var x := -1.15-i*3.35
		for j in 4:
			box(Vector3(x-.14,1.36-.05*j,.277),Vector3(.24-.03*j,.018,.012),TEAL)
		box(Vector3(x+.33,1.14,.55),Vector3(.28,.2,.3),INK)
		box(Vector3(x+.33,1.245,.55),Vector3(.19,.012,.2),WHITE)
		for j in 6:
			box(Vector3(x+.33,1.254,.48+.025*j),Vector3(.14,.004,.006),INK)
	for i in 9:
		box(Vector3(10.5, .86+.019*i,-14),Vector3(.32,.019,.42),WHITE).rotation.y = .12*sin(i)
	for x in [-12,-8,-4,0,4]:
		sign_at("OATLYN   /   BREAKFAST" if x != -12 else "COLD   /   MILK", Vector3(x,2.34,-5.5), 2.8, INK)
	make_navigation()

# Shared grid vertices keep navigation connected around the solid fixtures.
func make_navigation() -> void:
	var region := NavigationRegion3D.new()
	var nav := NavigationMesh.new()
	var vertices := PackedVector3Array()
	for z in range(-30,34):
		for x in range(-28,29):
			vertices.append(Vector3(x*.5,0,z*.5))
	nav.vertices = vertices
	for i in 57*63:
		if i%57 == 56: continue
		var p := vertices[i]+Vector3(.25,0,.25)
		var free := true
		for block: Rect2 in blocks:
			if block.has_point(Vector2(p.x,p.z)):
				free = false
				break
		if free:
			nav.add_polygon(PackedInt32Array([i,i+1,i+58,i+57]))
	region.navigation_mesh = nav
	add_child(region)

func slide(distance: float,dt: float) -> void:
	for i in 2:
		doors[i].position.x = move_toward(doors[i].position.x,(1 if i else -1)*(2.7 if distance<3 else .9),dt*4)

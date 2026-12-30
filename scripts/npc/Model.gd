extends Node3D

var clock := randf()*5
var gait := 0.0
var pace := 0.0
var bag: Node3D
var locks: Array[Node3D] = []
var outfit: ShaderMaterial
const Wardrobe := preload("Wardrobe.gd")
var face := preload("Performance.gd").new()
static var surfaces := {}
static var unit: SphereMesh
var timer := 0.0
var gesture := ""
var limbs: Array[Node3D] = []
var torso := Node3D.new()
var head := Node3D.new()


func part(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	if not unit:
		unit = SphereMesh.new()
		unit.radial_segments = 16
		unit.rings = 9
	mesh.mesh = unit
	mesh.scale = size
	mesh.position = pos
	if not surfaces.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = .62
		surfaces[color] = mat
	mesh.material_override = surfaces[color]
	parent.add_child(mesh)
	return mesh

func build(role: String, shirt: Color) -> void:
	var karen := role == "Karen"
	var skin: Color = Color("dba085") if karen else [Color("ad6746"),Color("f1bb91"),Color("734637")].pick_random()
	var pants := Color("b49776") if karen else Color("283951")
	if role == "Cashier":
		skin = Color("c48e71")
		shirt = Color("115a60")
	if not karen:
		scale = Vector3(randf_range(.91,1.1),randf_range(.94,1.064),1)
	outfit = ShaderMaterial.new()
	outfit.shader = preload("res://shaders/Surface.gdshader")
	if karen: shirt = Color("bc5d54")
	else: shirt = shirt.lerp(Color("545662"),.24)
	outfit.set_shader_parameter("tint",shirt)
	outfit.set_shader_parameter("fabric",true)
	add_child(torso)
	Wardrobe.garment(torso,[
		Vector4(1.469,.048,.057,.01),Vector4(1.429,.178,.105,0),Vector4(1.381,.221,.115,0),
		Vector4(1.28,.196,.146,-.015),Vector4(1.21,.185,.139,-.017),Vector4(1.088,.166,.127,0),
		Vector4(1.043,.171,.132,0),Vector4(1.03,.168,.126,0),Vector4(.917,.208,.15,0),Vector4(.87,.211,.152,0)],outfit)
	part(torso,Vector3(0,.87,0),Vector3(.4,.24,.282),pants)
	torso.add_child(head)
	head.position.y = 1.606
	head.scale.x = 1. if karen else randf_range(.917,1.09)
	part(torso,Vector3(0,1.46,.014),Vector3(.109,.192,.129),skin)
	face.setup(role,skin)
	face.attach(head)
	var hair := Color("be9969") if karen else Color("423332")
	if role == "Elderly": hair = Color("c2b9af")
	if role == "Friendly": hair = Color("704331")
	var cut := Wardrobe.cut(head,hair,karen or role in ["Elderly","Nervous"])
	if karen:
		bag = Wardrobe.accessories(head, torso)
		locks.append(cut)
		Wardrobe.garment(torso,[Vector4(1.46,.06,.062,0),Vector4(1.41,.071,.085,-.044),Vector4(1.34,.044,.057,-.1),Vector4(1.238,.002,.003,-.164)],Wardrobe.linen())
		Wardrobe.trim(torso,Vector3(0,1.145,.136),Vector3(.003,.42,.004),shirt.darkened(.18))
		for i in 5:
			part(torso,Vector3(0,1.32-.072*i,-.154+.007*abs(i-1)),Vector3(.018,.018,.02),Color("ebbf72"))
	if role == "Cashier":
		part(head,Vector3(0,.121,.087),Vector3(.147,.131,.143),hair)
		part(head,Vector3(0,.054,.084),Vector3(.186,.177,.084),hair)
	if role in ["Cashier","Manager","Security"]:
		var badge := part(torso,Vector3(.094,1.26,-.134),Vector3(.097,.05,.019),Color("f7f3e5"))
		badge.rotation.y = -.25
	for side: int in [-1,1]:
		if karen or role == "Cashier":
			var collar := part(torso,Vector3(side*.065,1.37,-.113),Vector3(.056,.2,.022),shirt.lightened(.12))
			collar.rotation = Vector3(.49,0,-side*.46)
		part(torso, Vector3(side*.191,1.355,0), Vector3(.114,.129,.135), shirt)
		for hand: bool in [false,true]:
			var joint := Node3D.new()
			torso.add_child(joint)
			limbs.append(joint)
			joint.position = Vector3(side*(.209 if hand else .098),1.36 if hand else .89,0)
			if hand:
				Wardrobe.garment(joint,[Vector4(0,.055,.064,0),Vector4(-.09,.068,.071,0),Vector4(-.296,.048,.052,.026),Vector4(-.35,.052,.057,.018),Vector4(-.53,.036,.039,-.042)],outfit)
			else:
				Wardrobe.garment(joint,[Vector4(0,.094,.133,0),Vector4(-.14,.097,.123,0),Vector4(-.411,.07,.07,-.022),Vector4(-.53,.071,.083,0),Vector4(-.75,.058,.063,0),Vector4(-.787,.065,.067,0)],surfaces[pants])
			if hand:
				part(joint,Vector3(0,-.579,-.045),Vector3(.059,.121,.091),skin)
				for finger in 4:
					var length := .084-.008*absf(finger-1.)
					part(joint,Vector3(-side*.005,-.61-length*.4,-.074+finger*.02),Vector3(.026,length,.022),skin)
				var thumb := part(joint,Vector3(-side*.024,-.602,-.081),Vector3(.026,.078,.031),skin)
				thumb.rotation.x = .42
			else:
				part(joint,Vector3(0,-.81,-.045),Vector3(.139,.15,.273),Color.WHITE)
			if hand and karen and side > 0:
				var phone := MeshInstance3D.new()
				var body := BoxMesh.new()
				body.size = Vector3(.11,.025,.21)
				phone.mesh = body
				phone.position = Vector3(.014,-.68,.016)
				var material := StandardMaterial3D.new()
				material.albedo_color = Color("172431")
				phone.material_override = material
				joint.add_child(phone)

func pose(action: String, duration: float = 2.0) -> void:
	gesture = action
	timer = duration

func animate(dt: float, speed: float) -> void:
	clock += dt
	timer -= dt
	pace = lerpf(pace,speed,1.-exp(-dt*12))
	gait += dt * (5.0+pace*1.53)
	var wave := sin(gait)
	if bag:
		bag.rotation.x = .047*sin(gait-.5)*minf(1,pace)
		for lock in locks: lock.rotation.x = -.01+.045*wave*minf(1,pace)
	if timer>0: wave = sin(clock*6.4)
	torso.position.y = .009*sin(clock*3)+abs(wave)*minf(.04,speed*.01)
	var tilt := 0.0
	var speaking := timer > 0 and gesture not in ["glance", "record"]
	if speaking:
		match gesture:
			"nod": tilt = -.3 * absf(wave)
			"watch": tilt = -.38
			"shield": tilt = .15
			_: tilt = .06 * wave
	face.update(dt,head,tilt)
	for i in 4:
		var angle := sin(gait) * minf(.78,pace*.19) * [1,-1,-1,1][i] as float
		var roll := 0.0
		if timer > 0 and i%2:
			match gesture:
				"glance", "nod": angle = .05
				"wave":
					angle = 2.3 if i == 3 else .15
					roll = .28 * wave if i == 3 else 0.0
				"shield":
					angle = 1.95
					roll = .28 if i == 1 else -.28
				"watch":
					angle = 1.05
					roll = .44 if i == 1 else -.44
				"shrug":
					angle = .6
					roll = -.83 if i == 1 else .83
				"record": angle = 1.95 if i == 3 else 0.0
				"point": angle = 1.55 if i == 3 else .15
				"celebrate","drama": angle = 2.6+.38*wave
				"cross":
					angle = .5
					roll = .83 if i == 1 else -.83
				"complain": angle = 1.5+wave*.68
				_: angle = .62+wave*.28
		if i%2 == 0:
			limbs[i].position.y = .89 + maxf(0.,cos(gait)*(1 if i==0 else -1))*.058*minf(1.,pace)
		limbs[i].rotation = limbs[i].rotation.lerp(Vector3(angle,0,roll),minf(1,dt*12))

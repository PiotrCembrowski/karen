extends Node3D

var clock := 0.0
var timer := 0.0
var gesture := ""
var limbs: Array[Node3D] = []
var torso := Node3D.new()
var head := Node3D.new()
var mouth: MeshInstance3D

func part(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radial_segments = 12
	ball.rings = 6
	mesh.mesh = ball
	mesh.scale = size
	mesh.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	parent.add_child(mesh)
	return mesh

func build(role: String, shirt: Color) -> void:
	var karen := role == "Karen"
	var skin: Color = Color("eab18a") if karen else [Color("ad6746"),Color("f1bb91"),Color("734637")].pick_random()
	var pants := Color("283951")
	add_child(torso)
	part(torso,Vector3(0,1.15,0),Vector3(.48,.71,.32),shirt)
	part(torso, Vector3(0,.89,0), Vector3(.43,.23,.28), pants)
	torso.add_child(head)
	head.position.y = 1.59
	var hair := Color("eac16e") if karen else Color("423332")
	if role == "Elderly": hair = Color("d7d4cb")
	if role == "Friendly": hair = Color("804433")
	part(head, Vector3.ZERO, Vector3(.28,.35,.29), skin)
	part(head, Vector3(0,.098,.035), Vector3(.324,.21,.33), hair)
	part(head, Vector3(0,.024,.09), Vector3(.283,.25,.17), hair)
	mouth = part(head, Vector3(0,-.077,-.129), Vector3(.072,.01,.015), Color("693a32"))
	for side: int in [-1,1]:
		part(head, Vector3(side*.056,.003,-.132), Vector3(.029,.031,.021), Color("272133"))
		var brow := part(head, Vector3(side*.06,.042,-.13), Vector3(.064,.012,.014), hair)
		brow.rotation.z = side * (.33 if role == "Angry" else -.18)
		if karen:
			part(head, Vector3(side*.133,0,.012), Vector3(.094,.32,.28), hair)
		part(torso, Vector3(side*.195,1.35,0), Vector3(.178,.18,.17), shirt)
		for hand: bool in [false,true]:
			var joint := Node3D.new()
			torso.add_child(joint)
			limbs.append(joint)
			joint.position = Vector3(side*(.24 if hand else .12),1.37 if hand else .89,0)
			part(joint,Vector3(0,-.28 if hand else -.4,0),Vector3(.142,.63,.16) if hand else Vector3(.21,.89,.23),shirt if hand else pants)
			part(joint,Vector3(0,-.61 if hand else -.81,-.045),Vector3(.12,.17,.13) if hand else Vector3(.19,.16,.32),skin if hand else Color.WHITE)
			if hand and karen:
				if side < 0:
					part(joint, Vector3(-.07,-.57,.02), Vector3(.14,.28,.36), Color("753923"))
				else:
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
	var wave := sin(clock * (12 if speed > 3 else 8))
	torso.position.y = .009*sin(clock*3)+abs(wave)*minf(.04,speed*.01)
	var tilt := 0.0
	var speaking := timer > 0 and gesture not in ["glance", "record"]
	if speaking:
		match gesture:
			"nod": tilt = -.3 * absf(wave)
			"watch": tilt = -.38
			"shield": tilt = .15
			_: tilt = .06 * wave
	head.rotation.x = lerpf(head.rotation.x, tilt, minf(1, dt * 12))
	mouth.scale.y = .01 + (.035 * absf(wave) if speaking else 0.0)
	for i in 4:
		var angle := wave * minf(.78,speed*.19) * [1,-1,-1,1][i] as float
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
		limbs[i].rotation = limbs[i].rotation.lerp(Vector3(angle,0,roll),minf(1,dt*12))

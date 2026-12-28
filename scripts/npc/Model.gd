extends Node3D

var clock := 0.0
var timer := 0.0
var gesture := ""
var limbs: Array[Node3D] = []
var torso := Node3D.new()

func part(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radial_segments = 12
	ball.rings = 6
	mesh.mesh = ball
	mesh.scale = size / Vector3(1,2,1)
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
	part(torso,Vector3(0,1.56,0),Vector3(.27,.34,.28),skin)
	part(torso,Vector3(0,1.65,.035),Vector3(.325,.26,.34),Color("eac16e") if karen else Color("423332"))
	for side: int in [-1,1]:
		part(torso,Vector3(side*.06,1.59,-.13),Vector3(.032,.024,.021),Color("272133"))
		if karen:
			part(torso,Vector3(side*.133,1.56,.012),Vector3(.094,.32,.28),Color("edc775"))
		for hand: bool in [false,true]:
			var joint := Node3D.new()
			torso.add_child(joint)
			limbs.append(joint)
			joint.position = Vector3(side*(.24 if hand else .12),1.37 if hand else .89,0)
			part(joint,Vector3(0,-.28 if hand else -.4,0),Vector3(.142,.63,.16) if hand else Vector3(.21,.89,.23),shirt if hand else pants)
			part(joint,Vector3(0,-.61 if hand else -.81,-.045),Vector3(.12,.17,.13) if hand else Vector3(.19,.16,.32),skin if hand else Color.WHITE)
			if hand and karen:
				part(joint,Vector3(side*.07,-.57,.02),Vector3(.14,.28,.36) if side < 0 else Vector3(.035,.18,.09),Color("753923") if side < 0 else Color("182336"))

func pose(action: String, duration: float = 2.0) -> void:
	gesture = action
	timer = duration

func animate(dt: float, speed: float) -> void:
	clock += dt
	timer -= dt
	var wave := sin(clock * (12 if speed > 3 else 8))
	torso.position.y = .009*sin(clock*3)+abs(wave)*minf(.04,speed*.01)
	for i in 4:
		var angle := wave * minf(.78,speed*.19) * [1,-1,-1,1][i] as float
		var roll := 0.0
		if timer > 0 and i%2:
			match gesture:
				"record": angle = 1.95 if i == 3 else 0.0
				"point": angle = 1.55 if i == 3 else .15
				"celebrate","drama": angle = 2.6+.38*wave
				"cross":
					angle = .5
					roll = .83 if i == 1 else -.83
				"complain": angle = 1.5+wave*.68
				_: angle = .62+wave*.28
		limbs[i].rotation = limbs[i].rotation.lerp(Vector3(angle,0,roll),minf(1,dt*12))

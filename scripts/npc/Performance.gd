extends RefCounted

# Brow, asymmetry, compression, aperture | smile, side, jaw, press | pitch, yaw, roll, cheek
const TAKES := {
	"polite":[Vector4(.62,0,0,0),Vector4(.76,0,.09,0),Vector4(.03,0,.09,0)],
	"excuse":[Vector4(.45,.69,0,.47),Vector4(-.18,0,.32,0),Vector4(-.08,0,-.12,0)],
	"manager":[Vector4(-.38,.06,.93,.01),Vector4(-.15,0,.04,.62),Vector4(.19,0,0,0)],
	"disbelief":[Vector4(.95,0,0,.48),Vector4(0,0,.42,0),Vector4(.1,.4,0,0)],
	"passive":[Vector4(.03,.24,.14,-.27),Vector4(.36,.39,0,.72),Vector4(-.05,0,.13,.4)],
	"victory":[Vector4(.1,.25,0,-.23),Vector4(.58,.33,0,0),Vector4(.17,-.14,.04,.7)],
	"rage":[Vector4(-.4,.04,.97,-.31),Vector4(-.45,0,0,.99),Vector4(-.085,0,0,.4)],
	"meltdown":[Vector4(-.24,.15,1,.48),Vector4(-.55,0,.8,.05),Vector4(.12,0,.095,.8)],
	"wrong":[Vector4(.5,-.35,0,.16),Vector4(.23,-.27,0,.78),Vector4(-.21,-.37,.05,0)],
	"calm":[Vector4(0,0,0,-.13),Vector4(.12,0,0,.21),Vector4(.14,.28,0,0)],
	"exhausted":[Vector4(.08,0,0,-.54),Vector4(.12,0,0,.34),Vector4(-.11,0,0,.1)],
	"laugh":[Vector4(.37,.1,0,-.28),Vector4(.94,.1,.25,.13),Vector4(.09,.25,-.11,1)]
}
var mat := ShaderMaterial.new()
var clock := randf()*20
var blink_due := randf_range(.6,4.)
var blink := 0.
var next_look := 0.
var gaze := Vector2.ZERO
var dart := Vector2.ZERO
var mood := Vector4.ZERO
var base := Vector4.ZERO
var brows := Vector4.ZERO
var lips := Vector4.ZERO
var pose := Vector4.ZERO
var take := "calm"
var elapsed := 10.
var duration := 2.
var rate := 6.
var strength := 1.
var speech := ""
var partner: Node3D
var batch := 0.
var variant := 1.

func setup(role: String, skin: Color) -> void:
	mat.shader = preload("res://shaders/Portrait.gdshader")
	mat.set_shader_parameter("skin",skin)
	mat.set_shader_parameter("iris",Color("448383") if role == "Karen" else Color("794e28"))
	mat.set_shader_parameter("age",1. if role == "Elderly" else .62 if role == "Karen" else .27)
	mat.set_shader_parameter("makeup",.88 if role == "Karen" else 0.)
	match role:
		"Cashier": base.w = -.36
		"Nervous": base = Vector4(.34,.1,0,.21)
		"Angry","Security": base.z = .43
		"Impatient": base.y = .34
		"Friendly": base.x = .18

func play(id: String, amount := 1., seconds := 2.4, speed := 6., delay := 0., words := "") -> void:
	take = id
	strength = clampf(amount,0,1)
	duration = seconds
	rate = speed
	variant = [-1.,1.].pick_random()
	elapsed = -delay
	speech = words

func update(dt: float, head: Node3D, tilt: float) -> void:
	clock += dt
	elapsed += dt
	batch += dt
	var camera := head.get_viewport().get_camera_3d()
	var far := camera and camera.global_position.distance_squared_to(head.global_position)>64
	if far and batch < .18: return
	dt = batch
	batch = 0
	var t := elapsed
	var weight := strength * smoothstep(0.,.24,t) * (1.-smoothstep(duration*.7,duration,t))
	var blend := 1.-exp(-dt*rate)
	var data: Array = TAKES[take]
	var b: Vector4 = data[0]
	var l: Vector4 = data[1]
	var h: Vector4 = data[2]
	h.z *= variant
	if take == "excuse": b.x *= smoothstep(.3,.72,t)
	if take == "meltdown": h.y += .14*sin(13*t)
	if take in ["victory","passive"]: h.x += .095*sin(t*4)
	if take == "wrong": h.y *= 1.-smoothstep(.72,1.6,t)
	if take == "disbelief": h.y *= sin(3*t)
	var attention := Vector2.ZERO
	if is_instance_valid(partner) and partner.is_inside_tree():
		var v: Vector3 = head.get_parent().to_local(partner.global_position+Vector3.UP*1.58)-head.position
		attention = Vector2(clampf(v.x,-.4,.4),clampf(v.y,-.19,.19))
		h.y -= attention.x*.55
	var look := attention*.11
	if take in ["disbelief","wrong","calm","victory"]: look.x -= weight*.075*signf(h.y)
	next_look -= dt
	if next_look <= 0:
		next_look = randf_range(.33,1.6)
		dart = Vector2(randf_range(-.012,.012),randf_range(-.009,.009))
	gaze = gaze.lerp(look+dart,1.-exp(-dt*28))
	blink_due -= dt
	if blink_due <= 0:
		blink = .18
		blink_due = randf_range(2.2,5.6)-mood.z
	blink = maxf(0,blink-dt)
	var closed := sin(blink*PI/.18)
	if take in ["disbelief","wrong"] and t>0 and t<.55: closed = pow(absf(sin(t*TAU/.55)),3)
	if take == "exhausted": closed = maxf(closed,weight*smoothstep(.1,.4,t)*(1.-smoothstep(.67,1.,t)))
	if t>=0 and t<duration and speech.length()>0:
		var letter := speech.substr(int(t*13)%speech.length(),1).to_lower()
		l.z = .06 if letter in "bmp " else .63 if letter in "aeiou" else .24
		if letter in "ou": l.w = .8
	brows = brows.lerp((base+mood).lerp(b,weight),blend)
	lips = lips.lerp(l*weight, minf(1,blend*2))
	pose = pose.lerp(h*weight,blend)
	head.rotation = Vector3(tilt+pose.x,pose.y,pose.z+.013*sin(clock*1.8))
	mat.set_shader_parameter("expression",brows)
	for i in 2:
		var side := "left" if i==0 else "right"
		var sign_side := 1. if i==0 else -1.
		eyes[i].rotation = Vector3(gaze.y*5.,-gaze.x*5.+sign_side*.018,0.)
		var lift := brows.x+sign_side*brows.y
		set_unit("eyebrows-"+side+"-inner-up",lift*.8)
		set_unit("eyebrows-"+side+"-extern-up",lift)
		set_unit("eyebrows-"+side+"-down",brows.z*.83-lift*.27)
		set_unit("eye-"+side+"-closure",closed)
		set_unit("eye-"+side+"-opened-up",brows.w*(1.-closed))
		set_unit("eye-"+side+"-slit",-brows.w*(1.-closed))
		set_unit("nose-"+side+"-dilatation",brows.z*.64)
		set_unit("cheek-"+side,pose.w*.69)
		var corner := lips.x+sign_side*lips.y
		set_unit("mouth-corner-puller-"+side,corner*.75)
		set_unit("mouth-depression-"+side,-corner*.7)
		set_unit("mouth-compression-"+side,lips.w*.65)
		set_unit("dimple-"+side,corner*.5)
	set_unit("mouth-open",lips.z*.77)

var mesh := MeshInstance3D.new()
var eyes: Array[Node3D] = []
var keys := {}
func set_unit(key: String, value: float) -> void:
	mesh.set_blend_shape_value(keys[key],clampf(value,0.,1.))

func attach(head: Node3D) -> void:
	mesh.mesh = preload("res://assets/Head.res")
	mesh.material_override = mat
	mat.set_shader_parameter("lip_mask",preload("res://assets/lips.jpg"))
	head.add_child(mesh)
	for i in mesh.get_blend_shape_count():
		keys[mesh.mesh.get_blend_shape_name(i)] = i
	for side: int in [1,-1]:
		var eye := Node3D.new()
		head.add_child(eye)
		eyes.append(eye)
		eye.position = Vector3(side*.0323,0,-.074)
		detail(eye,0,Vector3(.034,.033,.036),Color("afa497"))
		var lens := detail(eye,-.0172,Vector3(.0138,.0138,.003),Color.WHITE) as MeshInstance3D
		var pigments := ShaderMaterial.new()
		pigments.shader = preload("res://shaders/Iris.gdshader")
		pigments.set_shader_parameter("color",mat.get_shader_parameter("iris"))
		lens.material_override = pigments

		detail(eye,-.019,Vector3(.002,.002,.001),Color.WHITE).position += Vector3(.002,.002,0)
	detail(head,-.078,Vector3(.071,.064,.021),Color("351417")).position.y = -.07
	detail(head,-.094,Vector3(.047,.011,.009),Color("e6decb")).position.y = -.056

func detail(parent: Node3D, z: float, size: Vector3, color: Color) -> Node3D:
	var piece := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radial_segments = 16
	shape.rings = 9
	piece.mesh = shape
	piece.scale = size
	piece.position.z = z
	var surface := StandardMaterial3D.new()
	surface.albedo_color = color
	surface.roughness = .24
	piece.material_override = surface
	parent.add_child(piece)
	return piece

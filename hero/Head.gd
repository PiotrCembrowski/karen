extends Node3D
const POSES = preload("Expressions.gd").POSES
var weights := {}
var target := {}
var pieces: Array[MeshInstance3D] = []
var keys := {}
var skin: ShaderMaterial
var irises: Array[ShaderMaterial] = []
var pupils := .37
var convergence := .022
var detail := 0
var gaze := Vector2.ZERO
var clock := 0.
var automatic := false

func shader(file: String, maps: Array) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://hero/"+file+".gdshader")
	for tex in maps:
		mat.set_shader_parameter(tex,load("res://hero/maps/"+tex+".png"))
	return mat

func surface(part: MeshInstance3D) -> Material:
	var kind := part.mesh.surface_get_material(0).resource_name
	match kind:
		"Skin":
			skin = shader("Skin",["Complexion","Dermis","Depth","SkinNormal","Pores","Contraction","CreaseZones","MouthZones"])
			return skin
		"Glass": return shader("Cornea",[])
		"Eye":
			var eye := shader("Eye",[])
			eye.set_shader_parameter("handed",1. if part.name == "Eye_Left" else -1.)
			irises.append(eye)
			return eye
		"Base","Hair":
			var hair := shader("Hair",["Strands"])
			hair.set_shader_parameter("foundation",kind=="Base")
			return hair
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .38
	var colors := {"Inside":"391720","Enamel":"e9d8bd","Tongue":"aa535e","Gums":"96434a","Duct":"ca7673","Brow":"4b2d1f","Lash":"291b19","Fuzz":"edc497","Glass":"ffffff14","Wet":"ffded65d"}
	mat.albedo_color = Color(colors.get(kind,"ff00ff"))
	if kind in ["Glass","Wet"]:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = .08
		mat.metallic_specular = .86
	if kind in ["Brow","Lash","Fuzz"]: mat.roughness = .72
	return mat

func build(level: int) -> void:
	detail = level
	if get_child_count(): get_child(0).free()
	keys.clear()
	irises.clear()
	pieces.clear()
	var scene = load("res://hero/KarenLOD%d.glb"%level).instantiate()
	add_child(scene)
	for part: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		pieces.append(part)
		part.material_override = surface(part)
		for i in part.get_blend_shape_count():
			var k = part.mesh.get_blend_shape_name(i)
			if not keys.has(k): keys[k] = []
			keys[k].append([part,i])
	apply()

func pose(index: int, strength: float = 1.) -> void:
	target.clear()
	for k in POSES.values()[index]:
		var value: float = POSES.values()[index][k]*clampf(strength,0,1)
		if k.ends_with("Both"):
			for s in ["Left","Right"]: target[k.trim_suffix("Both")+s] = value
		else: target[k] = value

func w(key: String) -> float:
	return weights.get(key,0.)

func both(key: String) -> float:
	return maxf(w(key+"Left"),w(key+"Right"))

func apply() -> void:
	var jaw = find_child("JawPivot",true,false)
	jaw.rotation.x = .33*w("jawOpen")
	jaw.position = Vector3(.006*(w("jawLeft")-w("jawRight")),-.027,.014+.007*w("jawForward"))
	for i in 2:
		var s := "Left" if i==0 else "Right"
		var side := 1. if i==0 else -1.
		var blink := w("eyeBlink"+s)
		var vertical := w("eyeLookUp"+s)-w("eyeLookDown"+s)
		var lateral := w("eyeLookOut"+s)-w("eyeLookIn"+s)
		var pivot = find_child("Eye_"+s+"Pivot",true,false)
		pivot.rotation = Vector3(clampf(-.39*vertical-gaze.y,-.41,.4),clampf(gaze.x+side*(lateral*.48-convergence),-.54,.54),0.)
		irises[i].set_shader_parameter("pupil",clampf(pupils,.21,.56))
		weights["blinkSmileFix"+s] = maxf(target.get("blinkSmileFix"+s,0.),blink*w("cheekSquint"+s))
	for k in keys:
		var v := w(k)
		if k.begins_with("eye") and not k.begins_with("eyeBlink"):
			v *= 1.-w("eyeBlinkLeft" if k.ends_with("Left") else "eyeBlinkRight")
		for pair in keys[k]: pair[0].set_blend_shape_value(pair[1],v)
	skin.set_shader_parameter("upper",Vector4(maxf(w("browInnerUp"),both("browOuterUp")),both("browDown"),both("mouthSmile"),maxf(w("noseWrinkle"),both("noseSneer"))))
	skin.set_shader_parameter("lower",Vector3(both("mouthPress"),w("chinTension"),both("mouthSmile")))

func advance(dt: float) -> void:
	clock += dt
	for k in keys: weights[k] = lerpf(w(k),target.get(k,0.),1.-exp(-dt*11.))
	if automatic:
		var blink = maxf(0.,1.-absf(fmod(clock,3.8)-3.5)*9.)
		for s in ["Left","Right"]: weights["eyeBlink"+s] = blink
		gaze = Vector2(.012*sin(clock*8.),.007*cos(clock*11.))
		pupils = .36+.029*sin(clock)
	apply()

# Supply one complete capture frame, using ARKit names. Omitted channels relax.
func capture(frame: Dictionary) -> void:
	automatic = false
	gaze = Vector2.ZERO
	target.clear()
	for k in frame:
		if keys.has(k) and is_finite(float(frame[k])):
			target[k] = clampf(float(frame[k]),0.,1.)

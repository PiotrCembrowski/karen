extends Node3D
var head := preload("Head.gd").new()
var camera := Camera3D.new()
var key := DirectionalLight3D.new()
var index := 0
var amount := 1.
var channel := -1
var piece := -1
var mode := 0
var original := {}
var orbit := Vector2.ZERO
var distance := .63
var center := Vector3.ZERO

func light(node: DirectionalLight3D, angle: Vector3, color: Color, power: float) -> void:
	add_child(node)
	node.rotation_degrees = angle
	node.light_color = color
	node.light_energy = power

func _ready() -> void:
	RenderingServer.set_debug_generate_wireframes(true)
	add_child(camera)
	camera.near = .008
	camera.fov = 30
	camera.environment = Environment.new()
	var env := camera.environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("49505a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("f7f4ff")
	env.ambient_light_energy = .39
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	light(key,Vector3(-29,33,0),Color("fff8ef"),.36)
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 1.7
	key.shadow_bias = .04
	key.shadow_blur = 2.
	light(DirectionalLight3D.new(),Vector3(-11,-56,0),Color("d4e4ff"),.17)
	light(DirectionalLight3D.new(),Vector3(-27,-147,0),Color("ffe5c7"),.42)
	add_child(head)
	rebuild(0)
	view()

func rebuild(level: int) -> void:
	head.build(level)
	original.clear()
	for p in head.pieces: original[p] = p.material_override
	piece = -1
	mode = 0
	center = Vector3.ZERO
	distance = .63
	view()
	get_viewport().debug_draw = Viewport.DEBUG_DRAW_DISABLED

func view() -> void:
	camera.position = center + Basis.from_euler(Vector3(orbit.y,orbit.x,0))*Vector3(0,0,distance)
	camera.look_at(center)

func display(which: int) -> void:
	mode = which
	get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME if mode==1 else Viewport.DEBUG_DRAW_DISABLED
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = "shader_type spatial;render_mode cull_disabled;void fragment(){"+["","", "ALBEDO=vec3(fract(UV*16.),.4);","ALBEDO=NORMAL*.5+.5;","ALBEDO=vec3(.51);ROUGHNESS=.75;",""][mode]+"}"
	for i in head.pieces.size():
		var p := head.pieces[i]
		p.material_override = mat if mode in [2,3,4] else original[p]
		p.position = Vector3((i%6-2.5)*.24,(2-floori(i/6.))*.28,0) if mode==5 else Vector3.ZERO
		p.visible = piece<0 or i==piece
	center = Vector3.ZERO
	distance = 3.55 if mode==5 else .69
	if piece>=0:
		var obj := head.pieces[piece]
		var bounds := obj.global_transform * obj.get_aabb()
		center = bounds.get_center()
		distance = maxf(.045,bounds.get_longest_axis_size()*2.35)
	view()

func _process(dt: float) -> void:
	head.advance(dt)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.keycode in [KEY_J,KEY_SPACE]:
		var value := 1. if e.pressed else 0.
		if e.keycode == KEY_J: head.target["jawOpen"] = value
		else:
			head.automatic = false
			for side in ["Left","Right"]: head.target["eyeBlink"+side] = value
		return
	if e is InputEventMouseMotion:
		if e.button_mask & MOUSE_BUTTON_MASK_LEFT:
			orbit -= e.relative*.008
			orbit.y = clampf(orbit.y,-1.56,1.56)
		if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			head.gaze = (e.position/get_viewport().get_visible_rect().size-Vector2(.5,.5))*Vector2(.78,-.59)
			head.convergence = .015+.07*e.position.y/get_viewport().get_visible_rect().size.y
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: distance = maxf(.014,distance*.9)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: distance = minf(4.,distance*1.1)
	elif e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_LEFT,KEY_RIGHT:
				index = posmod(index+(1 if e.keycode==KEY_RIGHT else -1),head.POSES.size())
				channel = -1
			KEY_UP,KEY_DOWN: amount = clampf(amount+(.1 if e.keycode==KEY_UP else -.1),0,1)
			KEY_COMMA,KEY_PERIOD: channel = posmod(channel+(1 if e.keycode==KEY_PERIOD else -1),head.keys.size())
			KEY_BRACKETLEFT,KEY_BRACKETRIGHT:
				piece = posmod(piece+1+(1 if e.keycode==KEY_BRACKETRIGHT else -1),head.pieces.size()+1)-1
				display(mode)
			KEY_V: display((mode+1)%6)
			KEY_B:
				head.automatic = not head.automatic
				head.gaze = Vector2.ZERO
			KEY_L: rebuild(1-head.detail)
			KEY_A,KEY_D: key.rotate_y(.1 if e.keycode==KEY_A else -.1)
			KEY_W,KEY_S: key.light_energy = clampf(key.light_energy+(.1 if e.keycode==KEY_W else -.1),0,3)
			KEY_R: get_tree().reload_current_scene(); return
		if channel<0: head.pose(index,amount)
		else: head.target = {head.keys.keys()[channel]:amount}
		print(head.POSES.keys()[index] if channel<0 else head.keys.keys()[channel]," ",amount," ",head.pieces[piece].name if piece>=0 else "All")
	view()

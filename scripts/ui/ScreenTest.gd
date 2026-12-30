extends Node

# Main-menu rehearsal. Only the actors' presentation runs, so mission state stays paused.
var camera := Camera3D.new()
var actors: Array[Node3D] = []
var status: Label
var elapsed := 0.
var index := 0
var strength := 1.
var audition := false
var coupon: Node3D
var shot := -1
var names: Array
var game: Node
const BEATS := [0.,1.5,2.7,4.,5.2,6.6,7.8,9.3,10.6,12.,13.3,15.,16.4,18.,20.,21.5]

func start(scene: Node, preview: bool) -> void:
	game = scene
	process_mode = PROCESS_MODE_ALWAYS
	audition = preview
	game.ui.hide()
	game.ui.mode = "studio"
	actors.assign([game.player,game.cashier,game.queue.line[0],game.guard,game.manager])
	for npc in game.people:
		if npc not in actors and npc.slot in [1,2]: npc.hide()
	actors[0].position = Vector3(-.25,0,-.52)
	actors[1].position = Vector3(-2,0,-.52)
	actors[2].position = Vector3(.3,0,.81)
	actors[3].position = Vector3(-2,0,-2.5)
	actors[4].position = Vector3(-4,0,-4)
	for i in actors.size():
		actors[i].model.rotation.y = [PI/2,-PI/2,1.1,PI,-2.5][i]
	actors[0].model.face.partner = actors[1]
	actors[1].model.face.partner = actors[0]
	add_child(camera)
	camera.make_current()
	camera.fov = 43
	names = actors[0].model.face.TAKES.keys()
	if audition:
		var overlay := CanvasLayer.new()
		add_child(overlay)
		status = Label.new()
		overlay.add_child(status)
		status.position = Vector2(48,945)
		status.add_theme_font_size_override("font_size",27)
		status.add_theme_constant_override("outline_size",8)
		preview_take()
	else:
		var hand: Node3D = actors[0].model.limbs[3]
		for prop in hand.get_children():
			if prop is MeshInstance3D and prop.mesh is BoxMesh: prop.hide()
		coupon = Node3D.new()
		hand.add_child(coupon)
		coupon.position = Vector3(0,-.711,.009)
		var art := preload("../npc/Wardrobe.gd")
		art.trim(coupon,Vector3.ZERO,Vector3(.158,.088,.003),Color("fff1d2"))
		for i in 25:
			art.trim(coupon,Vector3(-.052+i*.004,-.023,.003),Vector3(.001+i%3*.0007,.019,.001),Color("241a18"))
		var stamp := Label3D.new()
		stamp.text = "EXPIRED"
		stamp.modulate = Color("a32921")
		stamp.outline_size = 0
		stamp.pixel_size = .00081
		stamp.position = Vector3(0,.015,.004)
		coupon.add_child(stamp)
		coupon.hide()

func preview_take() -> void:
	actors[0].model.face.play(names[index],strength,3.)
	status.text = "%s   × %.1f     ← →  Expression     ↑ ↓  Intensity     Esc  Exit" % [names[index],strength]
	elapsed = 0.
	portrait(0)

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode == KEY_ESCAPE:
		game.ui.reload(false)
		return
	if audition:
		match event.keycode:
			KEY_LEFT: index = posmod(index-1,names.size())
			KEY_RIGHT: index = (index+1)%names.size()
			KEY_UP: strength = minf(1.,strength+.1)
			KEY_DOWN: strength = maxf(0.,strength-.1)
			_: return
		preview_take()

func portrait(i: int) -> void:
	var actor := actors[i]
	var pivot: Vector3 = actor.model.head.global_position
	camera.position = pivot + actor.model.basis * Vector3(.21,0,-.56)
	camera.look_at(pivot-Vector3.UP*.024)

func wide() -> void:
	camera.position = Vector3(-1.04,1.68,-3.56)
	camera.look_at(Vector3(-1.1,1.27,-.36))

func beat(n: int) -> void:
	var k: Node3D = actors[0].model
	var c: Node3D = actors[1].model
	match n:
		0: wide()
		1:
			portrait(1)
			c.face.play("polite")
		2:
			wide()
			k.face.play("polite",1.,4.)
			k.pose("point",4.)
			coupon.show()
		3:
			c.pose("watch",1.3)
			camera.position = coupon.global_position + Vector3(0,.01,-.24)
			camera.look_at(coupon.global_position)
		4:
			portrait(1)
			c.face.play("wrong",.52)
		5:
			portrait(0)
			coupon.hide()
			k.face.play("calm",.31)
		6: k.face.play("excuse")
		7:
			portrait(1)
			c.face.play("passive",.63)
		8:
			portrait(0)
			k.face.play("disbelief")
		9:
			portrait(2)
			actors[2].model.face.play("excuse")
		10:
			portrait(0)
			k.pose("point")
			k.face.play("manager",1.,3.,5.,0.,"Manager")
		11:
			portrait(1)
			c.face.play("exhausted",1.,2.,11.)
		12: wide()
		13:
			actors[4].model.face.play("exhausted")
			camera.position = Vector3(-1.6,1.7,-1.7)
			camera.look_at(Vector3(-3.3,1.3,-3.7))
		14:
			portrait(0)
			k.face.play("polite",1.,3.,11.)
		15:
			portrait(2)
			actors[2].model.face.play("laugh",.68)

func _process(dt: float) -> void:
	elapsed += dt
	if audition:
		if elapsed >= 3.2: preview_take()
	else:
		while shot+1 < BEATS.size() and elapsed >= BEATS[shot+1]:
			shot += 1
			beat(shot)
		actors[0].position.x = lerpf(1.35,-.25,smoothstep(0,1.46,elapsed))
		actors[3].position.z = -2.5-3*smoothstep(16.4,19.,elapsed)
		actors[4].position = Vector3(-4,0,-4).lerp(Vector3(-2.6,0,-2),smoothstep(18.,20.,elapsed))
		if elapsed > 24:
			game.ui.reload(false)
			return
	for i in actors.size():
		var walk := not audition and ((i==0 and shot==0) or (i==3 and elapsed>=16.4 and elapsed<19.) or (i==4 and shot==13))
		actors[i].model.animate(dt,1.5 if walk else 0.)
	if coupon and coupon.visible: coupon.global_rotation = Vector3(0,PI,0)

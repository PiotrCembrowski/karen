extends CharacterBody3D

enum State {IDLE, SHOPPING, WALKING, WAITING_IN_QUEUE, MOVING_FORWARD, OBSERVING_KAREN, TALKING, COMPLAINING, ARGUING, CALLING_SECURITY, CALLING_MANAGER, LEAVING_STORE}
@export var patience := 50
@export var confidence := 50
@export var assertiveness := 50
@export var stress := 0
@export var anger := 0
@export var cooperation := 40
@export var tolerance := 40
const REPLY_TIME := 6.0
var profile: Dictionary = {}
var answering := false
var last_action := ""
var last_reply := ""
var offended := false
var role := ""
var state := State.IDLE
var resume := State.IDLE
var hesitation := 0.0
var pending_pose := ""
var reaction := 0.0
var agent := NavigationAgent3D.new()
var model := preload("Model.gd").new()
var goal := Vector3.ZERO
var route: Array[Vector3] = []
var slot := -1
var target: Node3D
var caption := Label3D.new()

func setup(title: String, pos: Vector3, color: Color, player: Node3D) -> void:
	role = title
	target = player
	position = pos
	goal = pos
	collision_layer = 4
	collision_mask = 1
	var hit := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = .29
	shape.height = 1.7
	hit.shape = shape
	hit.position.y = .85
	add_child(hit)
	add_child(model)
	model.build(role,color)
	add_child(agent)
	agent.radius = .34
	agent.path_desired_distance = .32
	agent.target_desired_distance = .1
	match role:
		"Friendly": cooperation = 90
		"Nervous": confidence = 15
		"Angry":
			assertiveness = 90
			tolerance = 10
		"Elderly": patience = 85
		"Impatient": patience = 18
	caption.position.y = 2.03
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	caption.pixel_size = .0045
	caption.font_size = 34
	add_child(caption)

func go(point: Vector3, mode: State) -> void:
	state = mode
	answering = false
	reaction = 0
	caption.text = ""
	goal = point
	agent.target_position = point

func has_follow_up() -> bool:
	return slot >= 0 and last_action == "chat" and last_reply == profile.chat

func display_name() -> String:
	return profile.get("name", role)

func will_help() -> bool:
	return slot >= 0 and not offended and cooperation + patience - anger >= 110

func react(id: String, impact: int, direct: bool, has_item: bool = true) -> String:
	if reaction <= 0: resume = state
	answering = direct
	reaction = REPLY_TIME if direct else 2.8
	stress = clampi(stress + impact, 0, 100)
	patience = clampi(patience - impact, 0, 100)
	anger = clampi(anger + impact * assertiveness / 50, 0, 100)
	state = State.TALKING if direct else State.OBSERVING_KAREN
	if impact > 0:
		if anger >= tolerance or patience < 15:
			offended = true
			state = State.CALLING_SECURITY if anger >= 80 else State.ARGUING
		elif direct or stress > 30:
			state = State.COMPLAINING

	var cue := id if direct else "aside"
	if state == State.CALLING_SECURITY:
		cue = "security"
	elif direct and id == "chat":
		if offended: cue = "rebuff"
		elif has_follow_up(): cue = "chat_more"
	elif direct and id == "polite" and not has_item:
		cue = "missing"
	elif direct and id == "polite" and (offended or (not will_help() and role in ["Friendly", "Elderly"])):
		cue = "rebuff"
	elif direct and id == last_action and id != "wait" and not (id == "polite" and will_help()):
		cue = "again"
	var line: String
	if cue == "missing":
		line = "One item? Your hands are empty."
	elif not direct and impact < 0:
		line = ""
	elif profile.is_empty():
		line = _shopper_line(cue)
	else:
		line = profile[cue]

	# The full answer goes in the HUD. Only short interjections belong in 3D.
	caption.text = ""
	if direct:
		last_action = id
		last_reply = line
		caption.text = display_name()
	pending_pose = _gesture(id, direct)
	hesitation = .09 + (.29 if role in ["Nervous","Elderly"] else .05)
	if not direct: hesitation += position.distance_to(target.position)*.086 + randf_range(.04,.31)
	var take := "excuse"
	if role == "Nervous": take = "wrong"
	elif role == "Impatient": take = "exhausted"
	elif role == "Angry": take = "rage"
	elif role == "Friendly": take = "polite" if direct else "laugh"
	elif id in ["lie","ego","drama"]: take = "disbelief"
	if offended: take = "rage" if anger < 75 else "meltdown"
	elif impact < 0: take = "calm"
	model.face.partner = target
	model.face.mood = Vector4(stress*.002,0,anger*.005,-stress*.002)
	model.face.play(take,.88,3.8 if direct else 2.,5.,hesitation,line if direct else "")
	model.pose(pending_pose, 2.4 if direct else 1.6)
	return line

func _shopper_line(cue: String) -> String:
	match cue:
		"record": return "Please keep me out of the video."
		"wait": return "Thank you."
		"polite", "priority": return "I'm still shopping. Try asking at the register."
		"security": return "Security!"
		"aside": return "What's going on?"
		_: return "I'm just here for groceries."

func _gesture(id: String, direct: bool) -> String:
	if id == "wait": return "nod"
	if state == State.CALLING_SECURITY: return "point"
	if confidence < 30: return "shield" if id == "record" else "cross"
	if state == State.ARGUING: return "complain"
	if offended and id in ["chat", "polite"]: return "cross"
	if direct and id == "chat" and role == "Friendly": return "wave"
	if not direct: return "cross" if stress > 20 else "glance"
	if id == "polite" and will_help(): return "wave"
	match role:
		"Impatient": return "watch"
		"Angry": return "point"
		"Elderly": return "talk"
		_: return "shrug" if id in ["friend", "ego", "lie"] else "talk"

# Each slot is a reserved, straight stretch of the lane. Navigation resumes on exit.
func step_in_line(dt: float, speed: float) -> void:
	position = position.move_toward(goal, speed * dt)
	velocity = Vector3.FORWARD * speed
	if position.is_equal_approx(goal):
		state = State.WAITING_IN_QUEUE
		velocity = Vector3.ZERO

func face_player(dt: float) -> void:
	var toward := target.position - position
	model.rotation.y = lerp_angle(model.rotation.y, atan2(-toward.x, -toward.z), minf(1, dt * 9))

func _physics_process(dt: float) -> void:
	if state == State.MOVING_FORWARD:
		model.rotation.y = lerp_angle(model.rotation.y, 0, dt * 6)
		model.animate(dt, velocity.length())
		velocity = Vector3.ZERO
		return
	velocity = Vector3.ZERO
	if reaction > 0 and hesitation > 0:
		reaction -= dt
		model.timer = 0
		hesitation -= dt
		if hesitation <= 0: model.pose(pending_pose, 2.1 if answering else 1.2)
		model.animate(dt, 0)
		return
	if reaction > 0:
		reaction -= dt
		face_player(dt)
		if reaction <= 0:
			model.face.partner = null
			answering = false
			state = resume
			caption.text = ""
	elif position.distance_to(goal) > .12:
		if NavigationServer3D.map_get_iteration_id(get_world_3d().navigation_map) > 0:
			var dir := agent.get_next_path_position()-global_position
			dir.y = 0
			velocity = dir.normalized() * (1.1 if role == "Elderly" else 1.85)
			model.rotation.y = lerp_angle(model.rotation.y,atan2(-dir.x,-dir.z),dt*10)
			move_and_slide()
	elif state == State.WAITING_IN_QUEUE:
		model.rotation.y = lerp_angle(model.rotation.y,0,dt*6)
	elif role in ["Manager","Cashier","Security"]:
		var look := target.position - position
		if look.length()<5:
			model.rotation.y = lerp_angle(model.rotation.y,atan2(-look.x,-look.z),dt*6)
	elif state == State.LEAVING_STORE:
		if route:
			go(route.pop_front(),state)
		else:
			hide()
			set_physics_process(false)
			collision_layer = 0
	elif state == State.SHOPPING and route:
		route.append(goal)
		go(route.pop_front(),state)
	model.animate(dt,velocity.length())

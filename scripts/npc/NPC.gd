extends CharacterBody3D

enum State {IDLE, SHOPPING, WALKING, WAITING_IN_QUEUE, MOVING_FORWARD, OBSERVING_KAREN, TALKING, COMPLAINING, ARGUING, CALLING_SECURITY, CALLING_MANAGER, LEAVING_STORE}
@export var patience := 50
@export var confidence := 50
@export var assertiveness := 50
@export var stress := 0
@export var anger := 0
@export var cooperation := 40
@export var tolerance := 40
var offended := false
var role := ""
var state := State.IDLE
var resume := State.IDLE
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
	caption.pixel_size = .007
	caption.font_size = 34
	add_child(caption)

func go(point: Vector3, mode: State) -> void:
	state = mode
	reaction = 0
	caption.text = ""
	goal = point
	agent.target_position = point

func react(impact: int, direct: bool) -> String:
	if reaction <= 0: resume = state
	reaction = 2.6
	stress = clampi(stress+impact,0,100)
	patience = clampi(patience-impact,0,100)
	anger = clampi(anger+impact*assertiveness/50,0,100)
	state = State.OBSERVING_KAREN
	var line := "What's going on?"
	if impact < 0:
		state = State.TALKING
		line = "Thanks for understanding."
	elif direct and cooperation + patience - anger >= 110:
		state = State.TALKING
		line = "Go ahead, just this once."
	elif confidence < 30:
		line = "Please don't film me."
	elif anger >= tolerance or patience < 15:
		offended = true
		state = State.CALLING_SECURITY if anger >= 80 else State.ARGUING
		line = "Security!" if anger >= 80 else "Back of the line!"
	elif direct or stress > 30:
		state = State.COMPLAINING
		line = "We're all in a hurry."
	caption.text = line
	model.pose("complain" if state == State.ARGUING else "talk")
	return line

func _physics_process(dt: float) -> void:
	velocity = Vector3.ZERO
	if reaction > 0:
		reaction -= dt
		var toward := target.position-position
		model.rotation.y = atan2(-toward.x,-toward.z)
		if reaction <= 0:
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
	elif state == State.MOVING_FORWARD:
		state = State.WAITING_IN_QUEUE
		model.rotation.y = 0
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

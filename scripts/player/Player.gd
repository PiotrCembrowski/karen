extends CharacterBody3D

var pivot := Node3D.new()
var arm := SpringArm3D.new()
var camera := Camera3D.new()
var sensitivity := 0.003
var talking := false
var conversation_yaw := 0.0
var reply_time := 0.0
var yaw := 0.0
var pitch := -0.22
var model: Node3D

func _ready() -> void:
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.position.y = 0.9
	add_child(shape)
	collision_layer = 2
	collision_mask = 5
	add_child(pivot)
	pivot.position.y = 1.56
	pivot.add_child(arm)
	arm.add_child(camera)
	arm.spring_length = 3.2
	arm.collision_mask = 1
	arm.margin = 0.12
	var clearance := SphereShape3D.new()
	clearance.radius = .32
	arm.shape = clearance
	camera.near = 0.04
	camera.h_offset = 0.22
	camera.fov = 65
	model = preload("res://scripts/npc/Model.gd").new()
	add_child(model)
	model.build("Karen", Color("cb385c"))

func set_conversation(active: bool, speaker: Node3D = null) -> void:
	talking = active
	# Keep the camera easing while the simulation and its timers are paused.
	process_mode = Node.PROCESS_MODE_ALWAYS if active else Node.PROCESS_MODE_INHERIT
	if active:
		velocity = Vector3.ZERO
		reply_time = 0.0
		face(speaker)

func face(speaker: Node3D) -> void:
	conversation_yaw = yaw
	if speaker:
		var toward := speaker.position - position
		conversation_yaw = atan2(-toward.x, -toward.z)

func watch_reply(speaker: Node3D, duration: float) -> void:
	face(speaker)
	reply_time = duration

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if not event.relative.is_zero_approx(): reply_time = 0.0
		yaw -= event.relative.x * sensitivity
		pitch = clampf(pitch - event.relative.y * sensitivity, -0.95, 0.32)

func _physics_process(delta: float) -> void:
	var weight := 1.0 - exp(-18 * delta)
	var input := Input.get_vector("left","right","forward","back")
	if input: reply_time = 0.0
	reply_time = maxf(0.0, reply_time - delta)
	var focus := talking or reply_time > 0
	var aim := conversation_yaw + .7 if focus else yaw
	pivot.rotation.y = lerp_angle(pivot.rotation.y, aim, weight)
	pivot.rotation.x = lerpf(pivot.rotation.x, -.14 if focus else pitch, weight)
	arm.spring_length = lerpf(arm.spring_length, 1.85 if focus else 3.2, weight)
	camera.h_offset = lerpf(camera.h_offset, -.22 if focus else .22, weight)
	model.visible = arm.get_hit_length() > .55
	if focus:
		velocity = Vector3.ZERO
		model.rotation.y = lerp_angle(model.rotation.y, conversation_yaw, weight)
		model.animate(delta, 0)
		return
	var dir := Vector3(input.x,0,input.y).rotated(Vector3.UP,yaw)
	velocity = velocity.move_toward(dir * (5.4 if Input.is_action_pressed("run") else 2.7),24*delta)
	move_and_slide()
	position.x = clampf(position.x,-14.35,14.35)
	position.z = clampf(position.z,-15.3,17.4)
	var target := atan2(-dir.x,-dir.z) if input else yaw
	model.rotation.y = lerp_angle(model.rotation.y,target,weight)
	model.animate(delta,velocity.length())

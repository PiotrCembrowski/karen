extends CharacterBody3D

const Graphics := preload("../systems/Graphics.gd")
var free_angle := 0.
var free_pitch := 0.
var dramatic := false
var optics := CameraAttributesPractical.new()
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
	arm.collision_mask = 5
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		camera.attributes = optics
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
	dramatic = model.face.take in ["manager","disbelief","meltdown","rage","excuse","wrong"]
	reply_time = duration

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if not event.relative.is_zero_approx(): reply_time = 0.0
		if Input.is_key_pressed(KEY_ALT):
			free_angle -= event.relative.x * sensitivity
			free_pitch = clampf(free_pitch-event.relative.y*sensitivity,-.55,.4)
			return
		yaw -= event.relative.x * sensitivity
		pitch = clampf(pitch - event.relative.y * sensitivity, -0.95, 0.32)

func _physics_process(delta: float) -> void:
	var weight := 1.0 - exp(-18 * delta)
	var input := Input.get_vector("left","right","forward","back")
	if input: reply_time = 0.0
	reply_time = maxf(0.0, reply_time - delta)
	var focus := talking or reply_time > 0
	if not Input.is_key_pressed(KEY_ALT):
		free_angle = lerp_angle(free_angle,0,1.-exp(-6*delta))
		free_pitch = lerpf(free_pitch,0,weight)
	var frame := focus and Graphics.cinematic
	var close := frame and not talking and dramatic and reply_time > 4.1
	var aim := yaw + free_angle
	var length := Graphics.distance
	var offset := .22
	var angle := clampf(pitch+free_pitch,-1.,.45)
	if frame:
		aim = conversation_yaw + (2.43 if close else 1.03)
		length = .89 if close else 1.98
		offset = 0. if close else -.17
		angle = -.08
	var ease := 1.-exp(-delta*(7. if frame else 16.))
	pivot.rotation.y = lerp_angle(pivot.rotation.y, aim, ease)
	pivot.rotation.x = lerpf(pivot.rotation.x, angle, ease)
	arm.spring_length = lerpf(arm.spring_length,length,ease)
	camera.h_offset = lerpf(camera.h_offset,offset,ease)
	camera.fov = lerpf(camera.fov,43. if close else 65.,ease)
	if camera.attributes:
		optics.dof_blur_far_enabled = close and Graphics.depth
		optics.dof_blur_far_distance = 1.6
		optics.dof_blur_amount = .08
	if not focus: model.face.partner = null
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

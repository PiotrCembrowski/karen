extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := preload("../scripts/Game.gd").new()
	root.add_child(game)
	game.ui.play()
	var p := game.player
	p.position = Vector3(0,0,-11.6)
	for i in 30: await physics_frame
	print("Camera near shelf ",p.arm.get_hit_length())
	assert(p.arm.get_hit_length() < 1.4)
	p.yaw = PI
	for i in 45: await physics_frame
	assert(p.arm.get_hit_length() > 2.9)
	Input.action_press("forward")
	for i in 60: await physics_frame
	assert(p.position.z < -10.8)
	Input.action_release("forward")
	print("PASS camera and shelf collision")
	quit()

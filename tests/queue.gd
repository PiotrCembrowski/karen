extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := preload("../scripts/Game.gd").new()
	root.add_child(game)
	game.ui.play()
	for i in 5: await physics_frame
	var q := game.queue
	assert(q.line.size()==8)
	assert(not q.priority and not q.joined)
	assert(q.line[1].react(0,true) != q.line[2].react(0,true))
	q.line[4].react(24,true)
	assert(q.line[4].offended)
	var social := game.mission.social
	assert(social.use("complain"))
	assert(not social.use("complain"))
	social.tick(6)
	assert(social.chaos < social.peak)
	var first := q.line[0]
	q.advance()
	for i in 180: await physics_frame
	assert(q.line.size()==7)
	for i in 7: assert(q.line[i].position.distance_to(q.spot(i)) < .2)
	for i in 800:
		if not first.visible: break
		await physics_frame
	assert(not first.visible and first.position.z>15.5)
	print("PASS queue")
	quit()

extends SceneTree

var rank := ""

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for route: String in ["polite","manager","pressure","drama","wait","loss"]:
		var game := preload("../scripts/Game.gd").new()
		root.add_child(game)
		game.ui.play()
		var m := game.mission
		m.finished.connect(func(result: String,_stats: String) -> void: rank = result)
		var p := game.player
		Input.action_press("forward")
		for i in 120: await physics_frame
		Input.action_release("forward")
		assert(m.entered)
		p.position = Vector3(1.7,0,10)
		m.interact()
		assert(m.item)
		p.position = Vector3(1,0,8.4)
		await physics_frame
		assert(m.visited and m.social.chaos==0 and not m.queue.priority)
		match route:
			"polite": m.act("polite")
			"manager":
				m.act("manager")
				p.position = Vector3(.9,0,.4)
				for i in 950: await physics_frame
				print("Manager ",m.manager.position)
				assert(m.approved)
			"pressure":
				m.act("complain")
				m.act("review")
			"drama":
				m.act("drama")
				m.act("ego")
				m.act("review")
			"wait":
				m.interact()
				assert(m.queue.joined)
				Input.action_press("hurry_wait")
				for i in 3000:
					if not m.queue.line: break
					await physics_frame
				Input.action_release("hurry_wait")
			"loss":
				m.act("drama")
				m.act("ego")
				m.act("complain")
				m.act("review")
				for i in 450: await physics_frame
				assert(rank=="HUMILIATING DEFEAT")
		if route!="loss":
			p.position = Vector3(.9,0,.4)
			m.interact()
			assert(m.paid)
			p.position = Vector3(0,0,15)
			await physics_frame
			assert(m.done)
			assert(rank=={"polite":"PERFECT KAREN","pressure":"PERFECT KAREN","wait":"ORDINARY CITIZEN","manager":"CUSTOMER IS ALWAYS RIGHT","drama":"PUBLIC MENACE"}[route])
		print("PASS ",route," ",rank)
		game.queue_free()
		await process_frame
	quit()

extends SceneTree

const Graphics := preload("res://scripts/systems/Graphics.gd")

func _initialize():
	run.call_deferred()

func run():
	for preview in [true,false]:
		change_scene_to_file("res://scenes/Main.tscn")
		await scene_changed
		var game = current_scene
		for level in Graphics.PRESETS.size():
			Graphics.level = level
			Graphics.apply(game)
			assert(game.store.sun.shadow_enabled == (level > 0))
		var evt = InputEventKey.new()
		evt.pressed = true
		evt.keycode = KEY_F7 if preview else KEY_F8
		game.ui._unhandled_input(evt)
		var stage = game.get_child(-1)
		stage.set_process(false)
		assert(paused and game.ui.mode == "studio")
		if preview:
			var face = game.player.model.face
			assert(face.mesh.get_blend_shape_count() == 54)
			for i in stage.names.size():
				stage.index = i
				stage.preview_take()
				for step in 15: stage._process(.05)
				assert(face.take == stage.names[i])
				assert(stage.camera.global_transform.is_finite())
				var active = false
				for key in face.keys.values():
					var weight = face.mesh.get_blend_shape_value(key)
					assert(weight >= 0 and weight <= 1)
					active = active or weight > 0
				assert(active)
		else:
			for i in 237:
				stage._process(.1)
				if stage.shot == 3:
					assert(stage.coupon.visible)
					var to_camera = stage.camera.position - stage.coupon.global_position
					assert(stage.coupon.global_basis.z.dot(to_camera.normalized()) > .9)
			assert(stage.shot == 15 and not stage.coupon.visible)
	print("PASS graphics presets, facial expressions and checkout sequence")
	quit()

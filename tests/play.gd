extends SceneTree

var game: Node

func _initialize() -> void:
	run.call_deferred()

func press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event.duplicate())
	Input.flush_buffered_events()
	await process_frame
	event.pressed = false
	Input.parse_input_event(event.duplicate())
	Input.flush_buffered_events()
	await process_frame

func walk(action: String, frames: int) -> void:
	Input.action_press(action)
	for i in frames: await physics_frame
	Input.action_release(action)
	for i in 9: await physics_frame
	print(action," ",game.player.position," ",game.mission.prompt())

func run() -> void:
	change_scene_to_file("res://scenes/Main.tscn")
	await scene_changed
	game = current_scene
	assert(paused and game.ui.mode=="main")
	game.ui.column.get_child(3).pressed.emit()
	await press("pause")
	assert(paused)
	await press("pause")
	await walk("forward",122)
	await walk("right",31)
	await press("interact")
	assert(game.mission.item)
	await walk("forward",40)
	await press("choices")
	assert(game.ui.mode=="dialogue")
	game.ui.column.get_child(2).pressed.emit()
	assert(game.queue.priority)
	await walk("forward",168)
	await press("interact")
	assert(game.mission.paid)
	await walk("back",328)
	assert(game.ui.mode=="results")
	game.ui.column.get_child(3).pressed.emit()
	await scene_changed
	assert(current_scene.ui.mode=="play" and not paused)
	assert(not current_scene.mission.item and current_scene.queue.line.size()==8)
	print("PASS full walk, controls and restart")
	quit()

extends SceneTree

const Game := preload("../scripts/Game.gd")
const NPC := preload("../scripts/npc/NPC.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := Game.new()
	root.add_child(game)
	var ui := game.ui
	var q := game.queue
	var m := game.mission
	var p := game.player
	ui.play()
	m.entered = true
	m.item = true
	p.position = Vector3(1.25, 0, q.spot(0).z)
	var drew := q.line[0]
	var june := q.line[1]
	var sam := q.line[3]
	var names := {}
	for customer in q.line:
		names[customer.display_name()] = true
		for action: String in m.social.actions:
			assert(not customer.profile.get(action, "").is_empty())
	assert(names.size() == 8)
	assert(q.interval >= 35)
	q.joined = true
	q.tick(10)
	assert(is_equal_approx(q.remaining, q.interval - 10))

	# Start a conversation right before the scan. Reading shouldn't cost a place or score.
	q.remaining = .15
	var before := m.elapsed
	ui.dialogue()
	assert(paused and ui.speaker == drew)
	for i in 3600: await physics_frame
	assert(q.line.size() == 8 and q.line[0] == drew)
	assert(is_equal_approx(q.remaining, .15) and m.elapsed == before)
	assert(ui.column.get_rect().end.y < ui.panel.size.y)
	ui.choose("polite")
	assert(not paused and ui.respondent == drew and not q.priority)
	assert(ui.quote.text == drew.profile.polite and june.last_reply.is_empty())
	for i in 300: await physics_frame
	assert(q.line.size() == 8 and ui.reply.visible)
	ui.dialogue()
	assert(ui.speaker == drew and ui.quote.text == drew.last_reply)
	assert(ui.attribution.text.contains("LAST REPLY"))
	ui.choose("polite")
	assert(drew.last_reply == drew.profile.again)
	for i in 420: await physics_frame
	assert(q.line.size() == 7 and q.line[0] == june)
	assert(june.state == NPC.State.MOVING_FORWARD)

	# Opening Q while the line is shuffling holds both the speaker and the people behind.
	var mid_step := june.position
	ui.dialogue()
	assert(ui.speaker == june and not ui.reply.visible)
	for i in 130: await physics_frame
	assert(june.position == mid_step)
	ui.choose("friend")
	assert(june.last_reply == june.profile.friend)
	for i in 240: await physics_frame
	assert(june.position == mid_step)
	for i in 370: await physics_frame
	for i in q.line.size():
		assert(q.line[i].position.is_equal_approx(q.spot(i)))

	p.position = Vector3(1.25, 0, sam.position.z)
	ui.dialogue()
	assert(ui.speaker == sam)
	ui.choose("record")
	assert(sam.last_reply == sam.profile.record and sam.model.gesture == "shield")
	assert(ui.quote.text == sam.profile.record)
	assert(p.reply_time > 0)
	Input.action_press("back")
	for i in 3: await physics_frame
	Input.action_release("back")
	assert(p.reply_time == 0 and p.position.z > sam.position.z)
	assert(sam.react("priority", 10, true) == sam.profile.priority)
	assert(sam.model.gesture == "cross")
	var luis := q.line.back() as NPC
	p.position = luis.position + Vector3.RIGHT
	q.joined = true
	var chaos := m.social.chaos
	ui.dialogue()
	ui.choose("chat")
	assert(ui.quote.text == luis.profile.chat and m.social.chaos == chaos)
	assert(q.joined and not q.priority)
	ui.dialogue()
	ui.choose("chat")
	assert(ui.quote.text == luis.profile.chat_more)
	june.react("drama", 46, true)
	assert(june.offended and not june.will_help())
	assert(june.react("polite", 0, true) == june.profile.rebuff)
	print("PASS conversation, queue timing, memory and gestures")
	quit()

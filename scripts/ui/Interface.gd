extends CanvasLayer

const Graphics := preload("../systems/Graphics.gd")
const NPC := preload("../npc/NPC.gd")
const Mission := preload("../missions/OneItem.gd")
const DARK := Color("10252cef")
const LIME := Color("ccf451")
const PAPER := Color("f6f7ed")
var mission: Mission
var mode := ""

var panel := ColorRect.new()
var column := VBoxContainer.new()
var hud := Control.new()
var objective: Label
var prompt: Label
var subtitle: Label
var speaker: NPC
var respondent: NPC
var reply := ColorRect.new()
var attribution: Label
var quote: Label
var meters: Array[ProgressBar] = []
var values: Array[Label] = []
var remaining := 0.0
var started := false
static var restart := false
static var sensitivity := .003

func text_node(parent: Node, title: String, size: int, color: Color = PAPER) -> Label:
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)
	return label

func button(title: String, handler: Callable, bright: bool = false) -> void:
	var btn := Button.new()
	btn.text = "   "+title
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.custom_minimum_size.y = 50 if mode == "dialogue" else 56
	btn.add_theme_font_size_override("font_size",24)
	for state: String in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = (LIME if bright else Color("26414a")) if state=="normal" else Color("49727b")
		if state=="focus":
			style.draw_center = false
			style.set_border_width_all(2)
			style.border_color = PAPER
		btn.add_theme_stylebox_override(state,style)
	btn.add_theme_color_override("font_color",DARK if bright else PAPER)
	btn.pressed.connect(handler)
	column.add_child(btn)

func card(pos: Vector2, dimensions: Vector2) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = DARK
	rect.position = pos
	rect.size = dimensions
	hud.add_child(rect)
	return rect

func bind(current: Mission) -> void:
	mission = current
	process_mode = Node.PROCESS_MODE_ALWAYS
	mission.player.sensitivity = sensitivity
	mission.message.connect(say)
	mission.customer_spoke.connect(show_reply)
	mission.finished.connect(results)
	add_child(hud)
	var task := card(Vector2(48,46),Vector2(760,114))
	text_node(task,"01    /    I ONLY HAVE ONE ITEM!",21,LIME).position = Vector2(26,16)
	objective = text_node(task,"",27)
	objective.position = Vector2(26,53)
	var stats := card(Vector2(1462,46),Vector2(410,225))
	for i in 3:
		var y := 16+i*69
		text_node(stats,["KAREN POWER","CHAOS LEVEL","SECURITY ATTENTION"][i],19).position = Vector2(24,y)
		var value := text_node(stats,"",19)
		value.position = Vector2(340,y)
		values.append(value)
		var bar := ProgressBar.new()
		bar.position = Vector2(24,y+34)
		bar.size = Vector2(360,11)
		bar.show_percentage = false
		var fill := StyleBoxFlat.new()
		fill.bg_color = [LIME,Color("ffb053"),Color("ff6262")][i]
		bar.add_theme_stylebox_override("fill",fill)
		stats.add_child(bar)
		meters.append(bar)
	prompt = text_node(card(Vector2(570,953),Vector2(780,68)),"",26,LIME)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	subtitle = text_node(hud,"",29)
	subtitle.position = Vector2(0,856)
	subtitle.size.x = 1920
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_constant_override("outline_size",9)
	add_child(reply)
	reply.hide()
	reply.color = DARK
	reply.size = Vector2(960, 142)
	attribution = text_node(reply, "", 21, LIME)
	attribution.position = Vector2(26, 15)
	quote = text_node(reply, "", 28)
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote.position = Vector2(26, 48)
	quote.size = Vector2(908, 88)
	add_child(panel)
	panel.color = DARK
	panel.size = Vector2(800,1080)
	panel.add_child(column)
	column.position = Vector2(72,90)
	column.size.x = 656
	column.add_theme_constant_override("separation",13)
	if restart:
		restart = false
		play()
	else: menu()

func screen(id: String, title: String) -> void:
	mode = id
	get_tree().paused = true
	reply.hide()
	mission.player.set_conversation(id == "dialogue", speaker)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.hide()
	panel.show()
	for child in column.get_children():
		column.remove_child(child)
		child.queue_free()
	column.size = Vector2(656,0)
	var heading := "TIME PAUSED    /    Q TO RETURN" if id == "dialogue" else "FRESHWAY    /    CUSTOMER RELATIONS     +"
	text_node(column, heading, 20, LIME)
	text_node(column,title,42 if title.length()>13 else 70)

func play() -> void:
	started = true
	panel.hide()
	hud.show()
	mode = "play"
	speaker = null
	reply.hide()
	mission.player.set_conversation(false)
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func menu() -> void:
	screen("main","KAREN\nSIMULATOR")
	text_node(column,"One item. Eight people in your way.\n",28)
	button("New Game",play,true)
	button("Mission selection",selection)
	button("Settings",settings)
	button("Quit",get_tree().quit)
	text_node(column,"F7   Expressions     F8   Coupon screen test",20,LIME)
	text_node(column,"\nWASD   Move     Shift   Run     Mouse   Look\nE   Interact     Q   Talk     F   Complain\nR   Manager     Tab   Goals     Esc   Pause",22)

func selection() -> void:
	screen("missions","MISSIONS")
	button("01    I ONLY HAVE ONE ITEM!",play,true)
	button("Back",menu)

func pause() -> void:
	screen("paused","PAUSED")
	button("Resume",play,true)
	button("Settings",settings)
	button("Restart mission",reload.bind(true))
	button("Main menu",reload.bind(false))

func settings() -> void:
	screen("settings","SETTINGS")
	text_node(column,"Mouse sensitivity",24)
	var slider := HSlider.new()
	slider.min_value = .001
	slider.max_value = .009
	slider.step = .00025
	slider.value = sensitivity
	slider.value_changed.connect(func(value: float) -> void:
		sensitivity = value
		mission.player.sensitivity = value)
	column.add_child(slider)
	text_node(column,"Camera distance   /   Hold Alt to orbit",24)
	var zoom := HSlider.new()
	zoom.min_value = 2.
	zoom.max_value = 5.
	zoom.step = .1
	zoom.value = Graphics.distance
	zoom.value_changed.connect(func(value: float) -> void: Graphics.distance = value)
	column.add_child(zoom)
	var quality := OptionButton.new()
	for preset: String in Graphics.PRESETS: quality.add_item(preset)
	quality.selected = Graphics.level
	quality.add_theme_font_size_override("font_size",24)
	quality.item_selected.connect(func(index: int) -> void:
		Graphics.level = index
		Graphics.apply(get_parent())
		settings.call_deferred())
	column.add_child(quality)
	toggle("Automatic cinematic camera",Graphics.cinematic,func(v: bool) -> void: Graphics.cinematic = v)
	toggle("Reaction depth of field (Forward+)",Graphics.depth,func(v: bool) -> void: Graphics.depth = v)
	if Graphics.level == 4:
		toggle("Sun shadows",Graphics.shadows,func(v: bool) -> void: Graphics.shadows = v)
		toggle("Ambient occlusion",Graphics.ao,func(v: bool) -> void: Graphics.ao = v)
		toggle("Reflections",Graphics.reflections,func(v: bool) -> void: Graphics.reflections = v)
	text_node(column,"Camera shake and motion blur are off.",19)
	button("Back",pause if started else menu)

func toggle(title: String, enabled: bool, action: Callable) -> void:
	var check := CheckButton.new()
	check.text = title
	check.button_pressed = enabled
	check.add_theme_font_size_override("font_size",23)
	check.toggled.connect(func(value: bool) -> void:
		action.call(value)
		Graphics.apply(get_parent()))
	column.add_child(check)

func reload(next: bool) -> void:
	restart = next
	get_tree().paused = false
	get_tree().reload_current_scene()

func goals() -> void:
	screen("goals","OBJECTIVES")
	text_node(column,"01    Enter Freshway\n02    Take one item\n03    Approach checkout 01\n04    Skip the queue or wait\n05    Handle the customers\n06    Secure service\n07    Pay $1.49\n08    Leave through the entrance\n",27)
	text_node(column,mission.objective(),24,LIME)
	button("Resume",play)

func dialogue() -> void:
	if not mission.entered or mission.paid: return
	speaker = mission.closest()
	var title_text := "Social actions"
	if speaker:
		title_text = "Speak to " + speaker.display_name()
		if speaker.slot >= 0: title_text += "   /   " + speaker.role
	screen("dialogue", title_text)
	if speaker and speaker.last_reply:
		display_quote(speaker, true)
	for id: String in mission.social.actions:
		if id == "chat" and (not speaker or speaker.slot < 0): continue
		var delay := ceili(mission.social.cooldowns.get(id,0))
		var title: String = mission.social.actions[id][0]
		if id == "chat" and speaker.has_follow_up(): title = "Tell me more."
		if delay: title += "   (%ds)"%delay
		button(title,choose.bind(id),id=="polite")
	button("Back",play)

func choose(id: String) -> void:
	var selected := speaker
	play()
	mission.act(id, selected)

func show_reply(customer: NPC) -> void:
	mission.player.watch_reply(customer, customer.reaction)
	respondent = customer
	remaining = 0
	display_quote(customer, false)

func display_quote(customer: NPC, history: bool) -> void:
	reply.position = Vector2(880, 852) if history else Vector2(480, 696)
	attribution.text = customer.display_name().to_upper() + ("    /    LAST REPLY" if history else "")
	quote.text = customer.last_reply
	reply.show()

func results(rank: String, stats: String) -> void:
	screen("results",rank)
	# Keep the visual rig animating while the rest of the world is frozen.
	mission.player.model.process_mode = Node.PROCESS_MODE_ALWAYS
	text_node(column,stats,26)
	button("Restart mission",reload.bind(true),true)
	button("Main menu",reload.bind(false))

func say(line: String) -> void:
	subtitle.text = line
	remaining = 3.8

func _process(dt: float) -> void:
	if mode == "dialogue" and speaker:
		speaker.face_player(dt)
		speaker.model.animate(dt,0.)
	if mode=="results":
		mission.player.model.animate(dt,0)
	if mode!="play": return
	if respondent and respondent.answering and not mission.paid:
		if not reply.visible: display_quote(respondent, false)
	else:
		respondent = null
		reply.hide()
	remaining -= dt
	subtitle.visible = remaining>0
	objective.text = mission.objective()
	prompt.text = mission.prompt()
	prompt.get_parent().visible = not prompt.text.is_empty()
	prompt.reset_size()
	prompt.position = (Vector2(780,68)-prompt.size)*.5
	var social := mission.social
	for i in 3:
		meters[i].value = [social.power,social.chaos,social.attention][i]
		values[i].text = str(roundi(meters[i].value))

func _unhandled_input(event: InputEvent) -> void:
	if mode == "main" and event is InputEventKey and event.pressed and event.keycode in [KEY_F7,KEY_F8]:
		var test := preload("ScreenTest.gd").new()
		get_parent().add_child(test)
		test.start(get_parent(), event.keycode == KEY_F7)
		return
	if event.is_action_pressed("pause"):
		match mode:
			"play": pause()
			"paused","dialogue","goals": play()
			"missions": menu()
			"settings":
				if started: pause()
				else: menu()
	elif mode=="play":
		if event.is_action_pressed("interact") and mission.interact(): dialogue()
		elif event.is_action_pressed("choices"): dialogue()
		elif event.is_action_pressed("complain"): mission.act("complain")
		elif event.is_action_pressed("manager"): mission.act("manager")
		elif event.is_action_pressed("objectives"): goals()
	elif mode=="goals" and event.is_action_pressed("objectives"): play()
	elif mode == "dialogue":
		if event.is_action_pressed("choices"): play()
		elif event.is_action_pressed("complain"): choose("complain")
		elif event.is_action_pressed("manager"): choose("manager")

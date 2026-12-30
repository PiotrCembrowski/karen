extends Node

const NPC := preload("../npc/NPC.gd")
const DESK := Vector3(.65,0,.4)
const DOOR := Vector3(0,0,14)
signal message(text: String)
signal customer_spoke(customer: NPC)
signal finished(rank: String, stats: String)
signal sound(id: String)
var social := preload("../systems/Social.gd").new()
const QueueSystem := preload("../systems/Queue.gd")
const Player := preload("../player/Player.gd")
var queue: QueueSystem
var player: Player
var people: Array[NPC]
var manager: NPC
var guard: NPC
var cashier: NPC
var products: Array[Vector3]
var entered := false
var item := false
var paid := false
var done := false
var elapsed := 0.0
var skipped := 0
var interventions := 0
var called := false
var approved := false
var watching := false
var pressure := 0
var support := 0
var public_scene := false
var visited := false
var last_door := false
var footsteps := 0.0

func bind(game: Node) -> void:
	queue = game.queue
	player = game.player
	people = game.people
	manager = game.manager
	guard = game.guard
	cashier = game.cashier
	products = game.store.products
	queue.scanned.connect(func() -> void:
		cashier.model.pose("talk")
		sound.emit("scan"))

func near(point: Vector3, radius: float) -> bool:
	return player.position.distance_to(point) < radius

func closest() -> NPC:
	var nearest: NPC
	var distance := 2.45
	for npc in people:
		var d := player.position.distance_to(npc.position)
		if npc.visible and d < distance and npc.state != NPC.State.LEAVING_STORE:
			distance = d
			nearest = npc
	return nearest

func product_near() -> bool:
	for product in products:
		if near(product,2.55): return true
	return false

func objective() -> String:
	if not entered: return "Enter Freshway through the sliding doors"
	if not item: return "Pick up a $1.49 item • red stand on your right"
	if paid: return "Leave through the entrance"
	if not visited: return "Approach the line at checkout 01"
	if queue.priority or not queue.line: return "Pay at the green register 01"
	if called and not approved: return "Meet the manager beside register 01"
	if queue.joined: return "Wait your turn • %d ahead • Hold Space to hurry" % queue.line.size()
	return "Ask for priority [Q] or join the line [E]"

func prompt() -> String:
	if not entered or paid: return ""
	if not item and product_near(): return "E    Take item   /   $1.49"
	var npc := closest()
	var talk := "Q   Talk to %s" % npc.display_name() if npc else "Q   Negotiate"
	if item and near(DESK,2.05):
		return "E    Pay $1.49" if queue.priority or not queue.line else "E    Request early service     " + talk
	if npc:
		if npc.slot >= 0 and item:
			if queue.joined or queue.priority: return talk
			return "%s   •   %s     E   Join line" % [npc.role, talk]
		return "E   Talk to %s" % npc.display_name()
	return "Q    Social actions"

func interact() -> bool:
	if not entered or paid: return false
	if not item and product_near():
		item = true
		message.emit("Karen: A single granola bar. Practically zero items.")
		sound.emit("scan")
	elif item and near(DESK,2.05):
		if queue.priority or not queue.line:
			paid = true
			player.model.face.play("victory")
			skipped = queue.line.size()
			queue.priority = false
			cashier.model.pose("talk")
			sound.emit("scan")
			message.emit("Cashier: $1.49. Enjoy the rest of your very busy day.")
		else:
			act("priority")
	elif closest():
		if item and closest().slot >= 0 and not queue.joined and not queue.priority: act("wait")
		else: return true
	return false

func _reactions(id: String, impact: int, other: NPC) -> void:
	var witness: NPC
	var aside := ""
	var radius := 12.0 if id == "drama" else 4.0 + social.chaos * .05
	for npc in people:
		if not npc.visible or (npc.slot < 0 and npc.role != "Shopper"): continue
		var direct := npc == other
		if not direct and (impact == 0 or not near(npc.position, radius)): continue
		if not direct:
			var ray := PhysicsRayQueryParameters3D.create(player.position+Vector3.UP*1.52,npc.position+Vector3.UP*1.52,1)
			if not player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(): continue
		var line := npc.react(id, impact, direct, item)
		if direct:
			customer_spoke.emit(npc)
		elif not witness or player.position.distance_to(npc.position) < player.position.distance_to(witness.position):
			witness = npc
			aside = line
		if npc.state == NPC.State.CALLING_SECURITY:
			social.attention = minf(100, social.attention + 5)
		if id == "drama" and npc.role == "Shopper":
			npc.route.push_front(npc.goal)
			npc.goal = npc.position.lerp(player.position, .45)
			npc.agent.target_position = npc.goal
	# Everyone can react, but only one bystander chimes in over the speaker.
	if witness: witness.caption.text = aside

func act(id: String, speaker: NPC = null) -> void:
	if paid or done or not entered: return
	if not social.use(id):
		message.emit("Give it another %d seconds." % ceili(social.cooldowns[id]))
		return
	var action: Array = social.actions[id]
	player.model.pose(action[2])
	sound.emit("reaction")
	var other := speaker if speaker else closest()
	var in_line := item and (near(DESK,2.05) or (other != null and other.slot >= 0))
	var response := "" if other else "Karen: " + str(action[0])
	var impact := int(action[3])
	var takes := {"polite":"polite","chat":"polite","manager":"manager","ego":"passive","lie":"wrong","review":"rage","drama":"meltdown","complain":"disbelief","wait":"calm","priority":"excuse"}
	player.model.face.partner = other
	player.model.face.play(takes.get(id,"passive"),1.,2.8,6.,0.,action[0])
	cashier.model.face.play("exhausted" if impact > 0 else "polite",.86,3.,4.,.48)
	_reactions(id, impact, other)
	if id == "chat": return
	if social.chaos >= 81 and not public_scene:
		public_scene = true
		sound.emit("reaction")
	if id == "manager":
		called = true
		manager.model.face.play("exhausted",1.,2.8)
		cashier.state = NPC.State.CALLING_MANAGER
		manager.go(Vector3(2.4,0,.25),NPC.State.WALKING)
		response = "Cashier: Management is on the way to register 01."
	elif id == "wait":
		queue.joined = in_line or queue.joined
		response = "You've joined the line. Hold Space to pass time." if queue.joined else "Everyone takes a breath."
	elif in_line and queue.line and not queue.priority:
		queue.joined = false
		if id == "polite":
			if other and other.will_help():
				support += 1
				queue.priority = true
				response = "Priority granted  •  Pay at register 01"
			else:
				response = "Try asking someone else."
		else:
			pressure += impact
			if social.chaos >= 81:
				queue.priority = true
				response = "Cashier: Just pay before security gets here!"
			elif pressure >= 40 and social.power >= 60:
				queue.priority = true
				response = "Cashier: Fine! One item. Then please leave."
			elif id in ["priority", "lie", "friend"]:
				response = "Keep your place or try another customer."
	if other == cashier and not in_line and id != "manager":
		cashier.model.pose("talk")
		response = "Cashier: Pick something up before we discuss your emergency."
	elif other == guard and not in_line and id != "manager":
		guard.model.pose("cross")
		response = "Security: I'm keeping an eye on you."
	elif other == manager and not in_line and id != "manager":
		manager.model.pose("talk")
		response = "Manager: Let's discuss this at checkout 01."
	if response: message.emit(response)

func tick(dt: float) -> void:
	if done: return
	elapsed += dt
	social.tick(dt)
	var door := near(DOOR,3)
	if door != last_door: sound.emit("doors")
	last_door = door
	if player.velocity.length() > .2:
		footsteps -= dt
		if footsteps <= 0:
			sound.emit("step")
			footsteps = .95/player.velocity.length()
	if player.position.z < 13.6: entered = true
	if item and (near(DESK,2.05) or (closest() and closest().slot >= 0)): visited = true
	if entered: queue.tick(dt, Input.is_action_pressed("hurry_wait"))
	if called and not approved and not paid and manager.position.distance_to(manager.goal)<.3:
		if near(manager.position,3) and item and social.chaos <= 60:
			manager.state = NPC.State.TALKING
			manager.model.pose("talk")
			approved = true
			queue.priority = true
			message.emit("Manager: A one-time exception. Please don't point at me.")
		elif social.chaos > 60:
			manager.caption.text = "Calm down first!"
		if social.chaos <= 60: manager.caption.text = ""
	if social.chaos > 60 or social.attention >= 60:
		if not watching:
			watching = true
			guard.model.face.play("rage",.7,4.)
			interventions += 1
			message.emit("Security: Last warning. Step away or calm down.")
		if guard.goal.distance_to(player.position) > .6 and not near(guard.position,1.15):
			guard.go(player.position,NPC.State.WALKING)
		if near(guard.position,1.65):
			if social.attention >= 90 or social.chaos >= 99:
				finish(true)
				return
			if guard.position.distance_to(player.position) < 1.15:
				guard.goal = guard.position
				guard.state = NPC.State.OBSERVING_KAREN
			guard.model.pose("cross")
	elif watching:
		watching = false
		guard.go(Vector3(5,0,6),NPC.State.WALKING)
	if paid and player.position.z > 14.6: finish(false)

func finish(lost: bool) -> void:
	done = true
	var rank := "PERFECT KAREN"
	if lost: rank = "HUMILIATING DEFEAT"
	elif skipped == 0: rank = "ORDINARY CITIZEN"
	elif social.peak >= 81: rank = "PUBLIC MENACE"
	elif approved: rank = "CUSTOMER IS ALWAYS RIGHT"
	elif interventions or skipped < 8: rank = "LINE CUTTER"
	var offended := 0
	for npc in people:
		if npc.offended: offended += 1
	var score := 0 if lost else maxi(0,500+skipped*125+support*100-int(elapsed)-offended*30-interventions*80-social.calls*20)
	if not lost: player.model.pose("celebrate",4)
	finished.emit(rank,"Time   %ds        Skipped   %d        Offended   %d\nComplaints   %d        Manager calls   %d\nPeak chaos   %d        Security interventions   %d\n\nKAREN SCORE     %d" % [elapsed,skipped,offended,social.complaints,social.calls,social.peak,interventions,score])

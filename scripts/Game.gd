extends Node

var store := preload("res://scenes/locations/Market.gd").new()
var player := preload("res://scripts/player/Player.gd").new()

func _ready() -> void:
	var keys := {"forward":KEY_W,"back":KEY_S,"left":KEY_A,"right":KEY_D,"run":KEY_SHIFT,"hurry_wait":KEY_SPACE,"interact":KEY_E,"complain":KEY_F,"manager":KEY_R,"choices":KEY_Q,"objectives":KEY_TAB,"pause":KEY_ESCAPE}
	for action: String in keys:
		if InputMap.has_action(action): continue
		InputMap.add_action(action)
		var key := InputEventKey.new()
		key.physical_keycode = keys[action]
		InputMap.action_add_event(action,key)
	add_child(store)
	player.position = Vector3(0,0,15.6)
	add_child(player)
	preload("systems/Graphics.gd").apply(self)
	var customers: Array = JSON.parse_string(FileAccess.get_file_as_string("res://resources/customers.json"))
	for i in customers.size():
		var profile: Dictionary = customers[i]
		var npc := spawn(profile.role, queue.spot(i), colors[i % colors.size()])
		npc.profile = profile
		npc.slot = i
		npc.state = NPC.State.WAITING_IN_QUEUE
		queue.line.append(npc)
	cashier = spawn("Cashier",Vector3(-2,0,.2),"008d80")
	manager = spawn("Manager",Vector3(9,0,-13),"222439")
	guard = spawn("Security",Vector3(5,0,6),"233e66")
	for i in 4:
		var x := -10.0+4*i
		var shopper := spawn("Shopper",Vector3(x,0,-4),colors[i])
		shopper.route = [Vector3(x,0,-4)]
		shopper.go(Vector3(x,0,-13),NPC.State.SHOPPING)
	add_child(queue)
	add_child(mission)
	mission.bind(self)
	var audio := preload("systems/Audio.gd").new()
	add_child(audio)
	mission.sound.connect(audio.play)
	add_child(ui)
	ui.bind(mission)

const NPC := preload("npc/NPC.gd")
var colors := ["5584af","be6432","7a548d","498479","e6b64e","5a6584","ab7391","3e8964"]
var queue := preload("systems/Queue.gd").new()
var people: Array[NPC] = []
var cashier: NPC
var manager: NPC
var guard: NPC

func spawn(role: String, pos: Vector3, color: String) -> NPC:
	var npc := NPC.new()
	store.add_child(npc)
	npc.setup(role,pos,Color(color),player)
	people.append(npc)
	return npc

var mission := preload("missions/OneItem.gd").new()

func _physics_process(dt: float) -> void:
	var distance := player.position.distance_to(mission.DOOR)
	for npc in people:
		if npc.visible: distance = minf(distance,npc.position.distance_to(mission.DOOR))
	store.slide(distance,dt)
	mission.tick(dt)
var ui := preload("ui/Interface.gd").new()

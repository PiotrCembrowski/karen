extends Node

const NPC := preload("../npc/NPC.gd")
signal scanned
var line: Array[NPC] = []
var interval := 19.0
var remaining := interval
var joined := false
var priority := false

func spot(index: int) -> Vector3:
	return Vector3(0,0,.4+index*1.14)

func advance() -> void:
	if line.is_empty(): return
	var first: NPC = line.pop_front()
	first.slot = -1
	first.route = [Vector3(2,0,-1.6),Vector3(1.3,0,12),Vector3(0,0,16)]
	first.go(Vector3(0,0,-1.6),NPC.State.LEAVING_STORE)
	for i in line.size():
		line[i].slot = i
		line[i].go(spot(i),NPC.State.MOVING_FORWARD)
	remaining = interval
	scanned.emit()

func tick(dt: float) -> void:
	if not line or priority: return
	if line[0].position.distance_to(spot(0)) < .2:
		remaining -= dt*(4 if joined else 1)
		if remaining <= 0: advance()

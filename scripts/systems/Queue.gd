extends Node

const NPC := preload("../npc/NPC.gd")
signal scanned

# A quick checkout is a deliberate choice after joining, never a side effect of E.
@export var interval := 42.0
@export var step_speed := 0.64
@export var step_delay := 0.26
const WAIT_MULTIPLIER := 14.0
var line: Array[NPC] = []
var remaining := interval
var joined := false
var priority := false
var step_time := 0.0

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
	step_time = 0.0
	remaining = interval
	scanned.emit()

func tick(dt: float, hurry: bool = false) -> void:
	if not line: return
	# Keep everyone's spacing intact when a reply interrupts a step.
	for customer in line:
		if customer.reaction > 0: return
	step_time += dt
	for customer in line:
		if customer.state != NPC.State.MOVING_FORWARD: continue
		if step_time >= (customer.slot + 1) * step_delay:
			customer.step_in_line(dt, step_speed)
	if priority or line[0].state != NPC.State.WAITING_IN_QUEUE: return
	remaining -= dt * (WAIT_MULTIPLIER if joined and hurry else 1.0)
	if remaining <= 0: advance()

extends RefCounted

var actions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/actions.json"))
var cooldowns := {}
var power := 32.0
var chaos := 0.0
var attention := 0.0
var peak := 0.0
var quiet := 0.0
var complaints := 0
var calls := 0

func use(id: String) -> bool:
	if cooldowns.get(id,0)>0: return false
	var action: Array = actions[id]
	cooldowns[id] = action[1]
	quiet = 0
	chaos = clampf(chaos+action[3],0,100)
	power = clampf(power+action[4],0,100)
	attention = clampf(attention+action[5],0,100)
	peak = maxf(peak,chaos)
	if id == "complain": complaints += 1
	if id == "manager": calls += 1
	return true

func tick(dt: float) -> void:
	for key: String in cooldowns:
		cooldowns[key] = maxf(0,cooldowns[key]-dt)
	quiet += dt
	if quiet > 5:
		chaos = maxf(0,chaos-1.6*dt)
		attention = maxf(0,attention-2*dt)

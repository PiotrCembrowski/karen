extends Node

var clips := {}
var voices: Array[AudioStreamPlayer] = []
var index := 0

func _ready() -> void:
	for title: String in ["Ambience","Dialogue","Sound effects","Music"]:
		if AudioServer.get_bus_index(title)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,title)
		var track := AudioStreamPlayer.new()
		track.bus = title
		track.name = title
		add_child(track)
	for i in 6:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	clips["scan"] = synth(1260,.115,.01)
	clips["step"] = synth(86,.12,.65)
	clips["doors"] = synth(210,.54,.88)
	clips["reaction"] = synth(175,.28,.13)
	var ambience := get_node("Ambience") as AudioStreamPlayer
	ambience.stream = synth(60,2,.075,true)
	ambience.volume_db = -34
	if AudioServer.get_driver_name() != "Dummy": ambience.play()

# Original mono cues. Replace these with recordings as they become available.
func synth(hz: float, length: float, noise: float, loop: bool=false) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var frames := int(wav.mix_rate*length)
	var samples := PackedByteArray()
	samples.resize(frames*2)
	for i in frames:
		var t := float(i)/wav.mix_rate
		var envelope := 1.0 if loop else sin(PI*t/length)
		var signal_value := sin(TAU*t*hz + (sin(18*t)*4 if hz==175 else 0.0))
		samples.encode_s16(i*2,int(24000*envelope*lerpf(signal_value,randf_range(-1,1),noise)))
	wav.data = samples
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = frames
	return wav

func play(id: String) -> void:
	if AudioServer.get_driver_name() == "Dummy": return
	var voice := voices[index]
	index = (index+1)%voices.size()
	voice.bus = "Dialogue" if id=="reaction" else "Sound effects"
	voice.stream = clips[id]
	voice.volume_db = -27 if id=="step" else -19
	voice.play()

func _exit_tree() -> void:
	for track: AudioStreamPlayer in get_children():
		track.stop()

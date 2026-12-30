extends RefCounted

const PRESETS := ["Low","Medium","High","Ultra","Custom"]
static var level := 2
static var cinematic := true
static var depth := false
static var distance := 3.2
static var shadows := true
static var ao := true
static var reflections := false
static var scale_factor := 1.0

static func apply(game: Node) -> void:
	var viewport := game.get_viewport()
	var env: Environment = game.store.env
	if level < 4:
		shadows = level >= 1
		ao = level >= 2
		reflections = level == 3
		scale_factor = [.75,.88,1.,1.][level]
	viewport.scaling_3d_scale = scale_factor
	viewport.msaa_3d = Viewport.MSAA_DISABLED if level < 2 else Viewport.MSAA_2X
	game.store.sun.shadow_enabled = shadows
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		env.ssao_enabled = ao
		env.ssr_enabled = reflections

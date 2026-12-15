class_name ScreenFx
extends Control
## The feel of a blow (web SHK, HS, HURT, fxTime): the view shakes, the game holds for a split second,
## and a red edge when you are hit. One per local player, inside the HUD. Anyone may call shake().

static var shk := 0.0     # web SHK, in screen pixels
static var hurt := 0.0
static var _hold := 0.0   # web HS: seconds the world stands still

var player: Node
var _last := 0
var _red: GradientTexture2D

static func shake(amount: float, hold := 0.0) -> void:
	shk = maxf(shk, amount)
	_hold = maxf(_hold, hold)

## A blow landed on a foe or an animal (web impact()).
static func impact(killed: bool, big: bool) -> void:
	shake(8.0 if killed else (6.0 if big else 4.0), 0.14 if killed else (0.07 if big else 0.065))

static func player_hit() -> void:
	shake(10.0, 0.12)
	hurt = 1.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var g := Gradient.new()
	var red := Color(180 / 255.0, 30 / 255.0, 20 / 255.0)
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(red, 0.0), Color(red, 0.0), Color(red, 0.55)])
	_red = GradientTexture2D.new()
	_red.gradient = g
	_red.fill = GradientTexture2D.FILL_RADIAL
	_red.fill_from = Vector2(0.5, 0.5)
	_red.fill_to = Vector2(1.0, 1.0)
	_red.width = 128
	_red.height = 128
	shk = 0.0
	hurt = 0.004   # the red edge is drawn once, faintly, while loading: its first real use has nothing to prepare
	_hold = 0.0
	_last = Time.get_ticks_msec()

func _exit_tree() -> void:
	Engine.time_scale = 1.0

func _process(_dt: float) -> void:
	var now := Time.get_ticks_msec()
	var dt := minf(0.05, (now - _last) / 1000.0)   # real time: the hold must not slow its own end
	_last = now
	var paused := get_tree().paused
	if not paused:
		# the world only holds still when there is one player (online play will not freeze)
		_hold = maxf(0.0, _hold - dt)
		var freeze := _hold > 0.0 and get_tree().get_nodes_in_group("players").size() == 1
		Engine.time_scale = 0.02 if freeze else 1.0
	else:
		Engine.time_scale = 1.0
	shk = shk * pow(0.0015, dt) if shk > 0.3 else 0.0
	hurt = maxf(0.0, hurt - dt * 2.0)
	if player:
		var cam: Camera2D = player.get_node("Camera2D")
		cam.offset = Vector2(randf() - 0.5, randf() - 0.5) * shk * 2.0 / cam.zoom.x if shk > 0.0 else Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	if hurt > 0.0:
		draw_texture_rect(_red, Rect2(Vector2.ZERO, size), false, Color(1, 1, 1, hurt))

class_name MapEdge
extends Node2D
## The natural border of an open land (web edges.js: eSide, drawEdgeGround, eGen): a band of darker ground along the
## edges and the trees, bushes and rocks standing on it. Positions are in data/edges.json (made by the web's own
## generator); the pictures in assets/edge/ are drawn once from the game's own tree and rock drawings.

const THICK := {"forest": {"t": 72.0, "b": 58.0, "l": 80.0, "r": 80.0}, "reaper": {"t": 86.0, "b": 72.0, "l": 92.0, "r": 92.0}}
const SEED := {"t": 1.3, "b": 2.9, "l": 4.1, "r": 5.7}
# picture kind -> [where its foot is inside the picture, how many times bigger the picture is than the thing]
const ART := {
	"pine": [Vector2(50, 122), 2.0], "round": [Vector2(50, 122), 2.0], "bush": [Vector2(50, 122), 2.0],
	"rock": [Vector2(50, 56), 2.0], "rrock": [Vector2(50, 56), 2.0], "rtree": [Vector2(110, 226), 1.5]}

var map := "forest"
var world: ForestWorld
var origin := Vector2.ZERO
var size := Vector2.ZERO
var _sway: Array[Sprite2D] = []
var _glows: Array[Node2D] = []

## Web eSide(). The forest's has gaps for the river and the gate, so the world answers for it.
static func thickness(of_map: String, side: String, a: float) -> float:
	var s: float = SEED[side]
	var n := sin(a * .011 + s) * .55 + sin(a * .029 + s * 2.3) * .3 + sin(a * .067 + s * 4.1) * .15
	return maxf(0.0, THICK[of_map][side] * (1.0 + .42 * n))

func _thick(side: String, a: float) -> float:
	return world.edge_side(side, a) if map == "forest" else thickness(map, side, a)

func _ready() -> void:
	_ground()
	_objects()
	set_process(not _sway.is_empty())

func _ground() -> void:
	var fill := Color(52 / 255.0, 68 / 255.0, 30 / 255.0, .88) if map == "forest" else Color(5 / 255.0, 3 / 255.0, 9 / 255.0, .96)
	var rim := Color(30 / 255.0, 40 / 255.0, 18 / 255.0, .55) if map == "forest" else Color(120 / 255.0, 70 / 255.0, 190 / 255.0, .45)
	var brush := MeshBrush.new()
	var glow: Array[MeshBrush] = [MeshBrush.new(), MeshBrush.new(), MeshBrush.new(), MeshBrush.new()]
	for side in ["t", "b", "l", "r"]:
		var horiz: bool = side == "t" or side == "b"
		var length := size.x if horiz else size.y
		var line := PackedVector2Array()
		var far := PackedVector2Array()
		var a := 0.0
		while true:
			var at := minf(a, length)
			var th := _thick(side, at)
			match side:
				"t":
					line.append(Vector2(at, th))
					far.append(Vector2(at, -600))
				"b":
					line.append(Vector2(at, size.y - th))
					far.append(Vector2(at, size.y + 600))
				"l":
					line.append(Vector2(th, at))
					far.append(Vector2(-600, at))
				"r":
					line.append(Vector2(size.x - th, at))
					far.append(Vector2(size.x + 600, at))
			if a >= length:
				break
			a += 18.0
		for i in line.size() - 1:
			brush.tri(far[i], line[i], line[i + 1], fill, fill, fill)
			brush.tri(far[i], line[i + 1], far[i + 1], fill, fill, fill)
		brush.line(line, rim, 10.0 if map == "forest" else 14.0)
		if map == "reaper":
			for i in range(0, line.size(), 3):
				glow[i / 3 % 4].ell(line[i].x, line[i].y, 34, 14, Color(150 / 255.0, 90 / 255.0, 230 / 255.0), 14)
	_sheet(brush, -7)
	if map == "reaper":   # a slow violet shimmer along the lip of the abyss
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		for g in glow:
			var sheet := _sheet(g, -6)
			sheet.material = add
			_glows.append(sheet)

func _sheet(brush: MeshBrush, z: int) -> Node2D:
	var sheet := MeshBrush.sheet(brush.mesh())
	sheet.position = origin
	sheet.z_index = z
	add_child(sheet)
	return sheet

func _objects() -> void:
	var data: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/edges.json"))[map]
	var textures := {}
	for it in data:
		var kind: String = it["k"]
		var name := "%s%d" % [kind, int(it["v"])]
		if not textures.has(name):
			textures[name] = load("res://assets/edge/%s.png" % name)
		var art: Array = ART[kind]
		var s := Sprite2D.new()
		s.texture = textures[name]
		s.centered = false
		s.offset = -art[0] * art[1]
		s.scale = Vector2.ONE * float(it.get("sz", 1.0)) / art[1]
		s.position = origin + Vector2(it["x"], it["y"])
		s.set_meta("kind", kind)
		world.actors.add_child(s)
		if kind != "rock" and kind != "rrock":
			_sway.append(s)

func _process(_dt: float) -> void:
	var ts := float(Time.get_ticks_msec())
	for i in _glows.size():
		_glows[i].modulate.a = .06 + (.5 + .5 * sin(ts / 1000.0 * 1.3 + i * 1.6)) * .07
	var view := ViewUtil.visible_rect(self).grow(120.0)
	var ws := world.ws
	for s in _sway:
		if not view.has_point(s.position):
			continue
		match s.get_meta("kind"):
			"rtree":
				s.rotation = sin(ts / 1900.0 + s.position.x) * .006
			var kind:
				s.rotation = (sin(ts / 650.0 + s.position.x * .013) * (.008 + .03 * ws) + ws * .02) * (.6 if kind == "bush" else 1.0)

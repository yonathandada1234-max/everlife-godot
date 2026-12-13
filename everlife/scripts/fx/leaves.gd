class_name Leaves
extends Node2D
## Leaves carried on the wind, thick in a gust (web LEAVES, updWind, drawLeaves). Seen by this device.

const INK := Color("2e2418")
const COLORS := [Color("7a9a4d"), Color("a8b85a"), Color("d9a441"), Color("c4703a"), Color("8fae5a")]

var wind: Wind
var _all: Array = []
var _oval := SkelArt.ell_pts(0, 0, 6.0, 2.8)
var _leaf := {}   # colour -> Mesh
var _most := Mobile.fewer(Mobile.fewer(70))   # a phone gets a quarter

func _ready() -> void:
	z_index = 1400   # over everything standing, under the dark of the cave

func _process(dt: float) -> void:
	var p := get_tree().get_first_node_in_group("players") as Node2D
	if p == null:
		return
	var at := p.global_position
	if (House.inside(at) and not Cave.inside(at)):   # none under a roof (the cave keeps them, like the web)
		_all.clear()
		queue_redraw()
		return
	var cam: Camera2D = p.get_node("Camera2D")
	var view := get_viewport().get_visible_rect().size / cam.zoom
	var corner := cam.get_screen_center_position() - view / 2.0
	var ws := wind.strength
	if randf() < ws * dt * 10.0 and _all.size() < _most:
		_all.append({"x": corner.x - 20.0 - randf() * 40.0, "y": corner.y + randf() * view.y, "z": 30.0 + randf() * 80.0,
				"vx": 120.0 + ws * 140.0 + randf() * 60.0, "vy": 15.0 + randf() * 25.0, "rot": randf() * 6.0,
				"sp": (randf() - 0.5) * 8.0, "ph": randf() * 6.0, "c": COLORS.pick_random(), "t": 0.0})
	for i in range(_all.size() - 1, -1, -1):
		var q: Dictionary = _all[i]
		q["t"] += dt
		q["x"] += q["vx"] * (0.35 + ws * 0.75) * dt
		q["y"] += (q["vy"] + sin(q["t"] * 3.0 + q["ph"]) * 30.0) * dt
		q["z"] = maxf(4.0, q["z"] - 6.0 * dt)
		q["rot"] += q["sp"] * dt
		if q["x"] > corner.x + view.x + 60.0 or q["t"] > 12.0:
			_all.remove_at(i)
	queue_redraw()

func _draw() -> void:
	for q in _all:
		var flip: float = 0.55 + 0.45 * cos(q["t"] * 4.0 + q["ph"])
		var turn := Transform2D(q["rot"], Vector2(q["x"], q["y"] - q["z"])) * Transform2D(0.0, Vector2(1, flip if absf(flip) > 0.1 else 0.1), 0.0, Vector2.ZERO)
		draw_set_transform_matrix(turn)
		draw_mesh(_mesh_of(q["c"]), null)

func _mesh_of(col: Color) -> Mesh:
	if not _leaf.has(col):
		var m := MeshBrush.new()
		m.poly(_oval, col)
		m.line(_oval, INK, 1.1, true)
		m.segment(Vector2(-5, 0), Vector2(5, 0), INK, 1.1)
		_leaf[col] = m.mesh()
	return _leaf[col]

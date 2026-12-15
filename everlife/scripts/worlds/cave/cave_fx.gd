class_name CaveFx
extends Node2D
## The dark of the cave, with holes of light at the torches, the players, the daylight at the mouth,
## the wizard, the dead and every spell (web drawDark).

const MAX_LIGHTS := 48
const CODE := "
shader_type canvas_item;
uniform vec4 lights[48];
uniform int count = 0;
varying vec2 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	float a = 0.9;
	for (int i = 0; i < count; i++) {
		float d = distance(at, lights[i].xy) / lights[i].z;
		if (d < 1.0) {
			float h = d < 0.5 ? mix(1.0, 0.72, d * 2.0) : mix(0.72, 0.0, (d - 0.5) * 2.0);
			a *= 1.0 - h * lights[i].w;
		}
	}
	COLOR = vec4(6.0 / 255.0, 4.0 / 255.0, 12.0 / 255.0, a);
}"

var cave: Node
var _mat := ShaderMaterial.new()
var _torches: Array = []

func _ready() -> void:
	z_index = 2000
	var sh := Shader.new()
	sh.code = CODE
	_mat.shader = sh
	material = _mat
	_torches = Cave.torches()
	visible = false

func _view() -> Rect2:
	var p := get_tree().get_first_node_in_group("players") as Node2D
	var cam: Camera2D = p.get_node("Camera2D")
	var size := get_viewport().get_visible_rect().size / cam.zoom
	return Rect2(cam.get_screen_center_position() - size / 2.0, size).grow(40)

func _process(_dt: float) -> void:
	var p := get_tree().get_first_node_in_group("players") as Node2D
	visible = p != null and Cave.inside(p.global_position)
	if not visible:
		return
	var view := _view()
	var lights: Array[Vector4] = []
	var add := func(at: Vector2, r: float, a: float):
		if lights.size() < MAX_LIGHTS and view.grow(r).has_point(at):
			lights.append(Vector4(at.x, at.y, r, a))
	var t := Time.get_ticks_msec() / 1000.0
	for q in get_tree().get_nodes_in_group("players"):
		add.call(q.global_position + Vector2(0, -18), 130.0, 0.85)
	add.call(Cave.PTS[0] + Vector2(0, 30), 240.0, 0.9)
	var w: Node2D = cave.wizard
	if w.hp > 0:
		add.call(w.global_position + Vector2(0, -50), 150.0 if w.cast > 0.0 else 105.0, 0.75)
	for m in cave.minions:
		if is_instance_valid(m) and m.hp > 0:
			add.call(m.global_position + Vector2(0, -60), 95.0, 0.55)
	for q in cave.marks:
		if q["kind"] == "beam":
			add.call((q["from"] + q["to"]) / 2.0, 300.0, 0.55)
		else:
			add.call(q["at"], q["r"] + 40.0, 0.55)
	for b in cave.bolts:
		add.call(b["at"], b["r"] + 80.0 if b["kind"] == "nova" else 220.0, minf(1.0, b["life"] / b["l0"] + 0.3))
	for q in _torches:
		var at: Vector2 = q[0]
		add.call(at + Vector2(q[1] * 6.0, -34), 165.0 + sin(t * 9.0 + at.x) * 6.0 + sin(t * 23.0 + at.y) * 4.0, 0.95)
	_mat.set_shader_parameter("count", lights.size())
	while lights.size() < MAX_LIGHTS:
		lights.append(Vector4.ZERO)
	_mat.set_shader_parameter("lights", lights)
	queue_redraw()

func _draw() -> void:
	draw_rect(_view().grow(200), Color.WHITE)

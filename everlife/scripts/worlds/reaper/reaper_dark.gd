class_name ReaperDark
extends Node2D
## It is always night in Reaper's Gate (web drawReaperDark): darkness with holes of light around the
## players, the black fires, the dead and their spells, plus a purple glow added over the fires.
## Anything else that shines joins group "reaper_lights" and answers reaper_lights(add).

const MAX_LIGHTS := 64
const CODE := "
shader_type canvas_item;
uniform vec4 lights[64];
uniform int count = 0;
varying vec2 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	float a = 0.76;
	for (int i = 0; i < count; i++) {
		float d = distance(at, lights[i].xy) / lights[i].z;
		if (d < 1.0) {
			float h = d < 0.5 ? mix(1.0, 0.7, d * 2.0) : mix(0.7, 0.0, (d - 0.5) * 2.0);
			a *= 1.0 - h * lights[i].w;
		}
	}
	COLOR = vec4(5.0 / 255.0, 4.0 / 255.0, 12.0 / 255.0, a);
}"

var area: Node   # the Reaper area
var _mat := ShaderMaterial.new()
var _glow := Node2D.new()
var _tex := GradientTexture2D.new()

func _ready() -> void:
	z_index = 2000
	var sh := Shader.new()
	sh.code = CODE
	_mat.shader = sh
	material = _mat
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	_tex.gradient = g
	_tex.fill = GradientTexture2D.FILL_RADIAL
	_tex.fill_from = Vector2(0.5, 0.5)
	_tex.fill_to = Vector2(1.0, 0.5)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = add
	_glow.z_index = 1
	_glow.draw.connect(_draw_glow)
	add_child(_glow)
	visible = false

func _view() -> Rect2:
	var p := get_tree().get_first_node_in_group("players") as Node2D
	var cam: Camera2D = p.get_node("Camera2D")
	var size := get_viewport().get_visible_rect().size / cam.zoom
	return Rect2(cam.get_screen_center_position() - size / 2.0, size).grow(40)

func _process(_dt: float) -> void:
	var p := get_tree().get_first_node_in_group("players") as Node2D
	visible = p != null and Reaper.inside(p.global_position)
	if not visible:
		return
	var view := _view()
	var lights: Array[Vector4] = []
	var add := func(at: Vector2, r: float, a: float):
		if lights.size() < MAX_LIGHTS and view.grow(r).has_point(at):
			lights.append(Vector4(at.x, at.y, r, a))
	var t := Time.get_ticks_msec() / 1000.0
	for q in get_tree().get_nodes_in_group("players"):
		add.call(q.global_position + Vector2(0, -24), 210.0, 0.9)
	for f in area.fires:
		add.call(f.global_position + Vector2(0, -16), 175.0 + sin(t * 7.0 + f.info["ph"]) * 8.0, 0.82)
	add.call(area.gate_at + Vector2(0, -120), 230.0, 0.45)
	for q in get_tree().get_nodes_in_group("campfires"):
		add.call(q.global_position + Vector2(0, -16), 190.0, 0.9)
	for q in get_tree().get_nodes_in_group("reaper_lights"):
		q.reaper_lights(add)
	_mat.set_shader_parameter("count", lights.size())
	while lights.size() < MAX_LIGHTS:
		lights.append(Vector4.ZERO)
	_mat.set_shader_parameter("lights", lights)
	queue_redraw()
	_glow.queue_redraw()

func _draw() -> void:
	draw_rect(_view().grow(200), Color.WHITE)

func _draw_glow() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for f in area.fires:
		var r: float = 130.0 + sin(t * 7.0 + f.info["ph"]) * 6.0
		_glow.draw_texture_rect(_tex, Rect2(f.global_position + Vector2(-r, -18.0 - r), Vector2(r, r) * 2.0), false, Color8(120, 70, 220, 51))

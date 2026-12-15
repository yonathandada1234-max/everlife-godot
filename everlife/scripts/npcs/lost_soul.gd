class_name LostSoul
extends Node2D
## A pale wanderer that whispers for help. Strike it and it is freed, and heals you (web SOULS).
## Only one soul speaks aloud at a time.

const TILT := 0.78
const HEAL := 25.0
const LINES := ["Help...", "Help me...", "Please... help...", "Help..."]
## recording: [length, [[second, words], ...]]
const VOICES := {
	"sv1": [7.15, [[0.3, "Help..."], [1.2, "Please... help me..."], [3.6, "I can't find the way out..."], [5.7, "Is anyone there?"]]],
	"sv2": [7.25, [[0.4, "Help... someone..."], [2.4, "Please help me..."], [4.1, "I'm so cold..."], [6.0, "Don't leave me here..."]]],
	"sv3": [7.15, [[0.3, "Help... someone..."], [2.1, "Please help me..."], [3.9, "I'm so cold..."], [5.8, "Don't leave me here..."]]],
}

static var _speaker: LostSoul
static var _quiet := 2.0     # seconds before anyone speaks again

var woman := false
var alive := true
var _home := Vector2.ZERO
var _goal := Vector2.ZERO
var _back := 0.0             # until it returns
var _a := 1.0
var _ph := 0.0
var _say := 0.0
var _line := ""
var _sc := 0.0
var _fs := 1.0
var _wait := 0.0
var _voice := ""
var _vt := 0.0
var _player := AudioStreamPlayer.new()

func _ready() -> void:
	add_to_group("souls")
	add_to_group("reaper_lights")
	_player.bus = "SFX"
	add_child(_player)
	_ph = randf() * 6.0

## A free spot somewhere in the land; `far` keeps away from players.
func _spot(far: bool) -> Vector2:
	var sz := Reaper.size()
	for k in 80:
		var at := Vector2(Reaper.X0 + 150.0 + randf() * (sz.x - 300.0), 120.0 + randf() * (sz.y - 240.0))
		if not Reaper.walk(at):
			continue
		if far and get_tree().get_nodes_in_group("players").any(func(p): return _dist(at, p.global_position) < 520.0):
			continue
		return at
	return Vector2(Reaper.X0 + sz.x / 2.0, sz.y / 2.0)

func _dist(a: Vector2, b: Vector2) -> float:
	return Vector2(a.x - b.x, (a.y - b.y) / TILT).length()

func reset() -> void:
	_hush()
	_quiet = 2.0
	global_position = _spot(false)
	_home = global_position
	_goal = global_position
	alive = true
	visible = true
	_a = 1.0
	_say = 0.0
	_wait = 0.0
	_sc = 2.0 + randf() * 6.0

func _hush() -> void:
	_player.stop()
	_voice = ""
	_say = 0.0
	if _speaker == self:
		_speaker = null

## Web soulHit: a melee swing that reaches it sets it free.
func try_hit(p: Node2D, aim: float, rg: float) -> void:
	if not alive or _a < 0.6:
		return
	var v := Vector2(global_position.x - p.global_position.x, (global_position.y - p.global_position.y) / TILT)
	if v.length() > 80.0 * rg or absf(angle_difference(v.angle(), aim)) >= 1.3:
		return
	_hush()
	alive = false
	visible = false
	_back = 45.0
	p.state.hp = minf(p.state.max_hp, p.state.hp + HEAL)
	FloatText.spawn(get_parent(), p.global_position, 74.0, "+%d" % int(HEAL), Color("9fe8a8"), 1.0)
	Snd.play("pick")
	SpellFx.burst(get_parent(), global_position + Vector2(0, -36), [Color("e8f1ff"), Color("bfe0ff"), Color("d8ffdc")], 24, 120.0, 12.0)

func _process(dt: float) -> void:
	var players := get_tree().get_nodes_in_group("players")
	if not players.any(func(p): return Reaper.inside(p.global_position)):
		if _voice != "":
			_hush()
		return
	if DialogBox.is_open:
		return
	if _speaker == null:
		_quiet -= dt / maxf(1.0, get_tree().get_nodes_in_group("souls").size())
	if not alive:
		_back -= dt
		if _back <= 0.0:
			global_position = _spot(true)
			_home = global_position
			_goal = global_position
			alive = true
			visible = true
			_a = 0.0
			_wait = 0.0
		return
	_a = minf(1.0, _a + dt * 0.5)
	_wait -= dt
	var d := Vector2(_goal.x - global_position.x, (_goal.y - global_position.y) / TILT)
	if d.length() < 10.0 or _wait <= 0.0:
		var sz := Reaper.size()
		_goal = Vector2(clampf(_home.x + (randf() - 0.5) * 700.0, Reaper.X0 + 60.0, Reaper.X0 + sz.x - 60.0),
				clampf(_home.y + (randf() - 0.5) * 500.0, 60.0, sz.y - 40.0))
		_wait = 5.0 + randf() * 5.0
	else:
		var u := d.normalized()
		global_position += Vector2(u.x, u.y * TILT) * 28.0 * dt
		if absf(d.x) > 2.0:
			_fs = 1.0 if d.x > 0 else -1.0
	var near: Node2D = players[0]
	var pd := _dist(near.global_position, global_position)
	if _voice != "":
		_talk(dt, near, pd)
	else:
		if _say > 0.0:
			_say -= dt
		if near.state.hp > 0 and pd < 300.0:
			_sc -= dt
			if _sc <= 0.0:
				if _speaker == null and _quiet <= 0.0:
					_voice = "sv1" if woman else ("sv2" if randf() < 0.5 else "sv3")
					_vt = 0.0
					_line = ""
					_speaker = self
					if Snd.values["snd"] > 0.0:
						_player.stream = load("res://assets/audio/voice/%s.mp3" % _voice)
						_player.volume_db = -80.0
						_player.play()
				else:
					_line = LINES[randi() % LINES.size()]
					_say = 2.6
					_sc = 4.0 + randf() * 5.0
	queue_redraw()

func _talk(dt: float, p: Node2D, pd: float) -> void:
	_vt += dt
	var rec: Array = VOICES[_voice]
	var end: float = rec[0]
	var fade := pow(maxf(0.0, 1.0 - pd / 760.0), 1.3)
	_player.volume_db = linear_to_db(maxf(1.1 * fade, 0.0001))
	var line := ""
	for part in rec[1]:
		if _vt >= part[0]:
			line = part[1]
	if line != "":
		_line = line
	_say = maxf(0.0, minf(1.5, end - _vt)) if line != "" else 0.0
	if _vt >= end or pd > 900.0:
		_hush()
		_quiet = 5.0 + randf() * 6.0
		_sc = 6.0 + randf() * 5.0

func reaper_lights(add: Callable) -> void:
	if alive:
		add.call(global_position + Vector2(0, -44), 80.0, 0.55 * _a)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var t := Time.get_ticks_msec() / 1000.0 + _ph
	var bob := sin(t * 1.8) * 4.0
	var f := _fs
	var al := _a * (0.55 + sin(t * 2.6) * 0.08)
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 0, 12, 4), Color(0, 0, 0, al * 0.35))
	_batch.draw_set_transform(Vector2(0, -18.0 - bob))
	for r in [40.0, 28.0, 18.0]:
		_batch.draw_circle(Vector2(0, -26), r, Color(210 / 255.0, 230 / 255.0, 1.0, 0.1 * al))
	var w := func(k: float) -> float: return sin(t * 3.0 + k) * 3.0
	var body := ReaperArt.quad(Vector2(-10, -30), Vector2(-14, -12), Vector2(-6 + w.call(0.0), 8))
	body.append_array(ReaperArt.quad(Vector2(-6 + w.call(0.0), 8), Vector2(-2, 0), Vector2(1 + w.call(1.0), 12), 5).slice(1))
	body.append_array(ReaperArt.quad(Vector2(1 + w.call(1.0), 12), Vector2(4, 0), Vector2(8 + w.call(2.0), 6), 5).slice(1))
	body.append_array(ReaperArt.quad(Vector2(8 + w.call(2.0), 6), Vector2(14, -12), Vector2(10, -30)).slice(1))
	body.append_array(ReaperArt.quad(Vector2(10, -30), Vector2(10, -48), Vector2(0, -48)).slice(1))
	body.append_array(ReaperArt.quad(Vector2(0, -48), Vector2(-10, -48), Vector2(-10, -30)).slice(1, -1))
	ReaperArt.shape(_batch, body, Color(Color("dfe9ff"), al), Color(20 / 255.0, 16 / 255.0, 22 / 255.0, 0.6 * al), 2.0)
	for sd in [-1.0, 1.0]:
		var up := sin(t * 1.3 + sd) * 0.5 + 0.5
		var arm := ReaperArt.quad(Vector2(sd * 8, -28), Vector2(sd * 15, -30 - up * 6), Vector2(sd * 14 + f * 4, -40 - up * 8))
		_batch.draw_polyline(arm, Color(20 / 255.0, 16 / 255.0, 22 / 255.0, 0.5 * al), 4.0)
		_batch.draw_polyline(arm, Color(Color("dfe9ff"), al), 2.2)
	var dark := Color(30 / 255.0, 26 / 255.0, 40 / 255.0, 0.85 * al)
	_batch.draw_colored_polygon(SkelArt.ell_pts(f * 1.5 - 3.2, -36, 1.8, 2.6, 8), dark)
	_batch.draw_colored_polygon(SkelArt.ell_pts(f * 1.5 + 3.2, -36, 1.8, 2.6, 8), dark)
	_batch.draw_colored_polygon(SkelArt.ell_pts(f * 1.5, -29.5, 1.6, 2.2 + sin(t * 4.0) * 0.6, 8), dark)
	_batch.draw_set_transform(Vector2.ZERO)
	if _say > 0.0 and _line != "":
		_bubble(t, bob)

func _bubble(t: float, bob: float) -> void:
	var a := minf(1.0, minf(_say * 1.5, (2.6 - _say) * 3.0)) * _a
	var font: Font = MenuStyle.FONT_TEXT
	var bx := sin(t * 7.0) * 0.6
	var by := -88.0 - bob
	var bw := font.get_string_size(_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 18.0
	var box := StyleBoxFlat.new()
	box.bg_color = Color(14 / 255.0, 16 / 255.0, 30 / 255.0, 0.72 * a)
	box.border_color = Color(191 / 255.0, 214 / 255.0, 1.0, 0.65 * a)
	box.set_border_width_all(1)
	box.set_corner_radius_all(8)
	_batch.draw_style_box(box, Rect2(bx - bw / 2.0, by - 11.0, bw, 22.0))
	_batch.draw_colored_polygon(PackedVector2Array([Vector2(bx + 5, by + 10), Vector2(bx, by + 18), Vector2(bx - 4, by + 10)]), box.bg_color)
	_batch.draw_string(font, Vector2(bx - bw / 2.0, by + (font.get_ascent(13) - font.get_descent(13)) / 2.0), _line,
			HORIZONTAL_ALIGNMENT_CENTER, bw, 13, Color(Color("e6eeff"), a * 0.92))

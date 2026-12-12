class_name AimOverlay
extends Node2D
## The sight shown while an ability button is dragged (web drawDAim).

const TILT := 0.78

var caster: AbilityCaster

func _ready() -> void:
	z_index = 60
	top_level = true

func _process(_dt: float) -> void:
	var on: bool = caster.aim["on"]
	if on and not caster.player.is_alive():
		caster.aim["on"] = false
		on = false
	if on:
		caster.aim_update()
	queue_redraw()

func _ring(at: Vector2, r: float, col: Color, w: float, fill := Color.TRANSPARENT) -> void:
	draw_set_transform(at, 0, Vector2(1, TILT))
	if fill.a > 0.0:
		draw_circle(Vector2.ZERO, r, fill)
	draw_arc(Vector2.ZERO, r, 0, TAU, 48, col, w)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var a := caster.aim
	if not a["on"]:
		return
	var id: String = a["id"]
	var me := caster.player.global_position
	var R := caster.aim_range(id)
	var kind: String = GameData.of("abilities")["aim"][id]["k"]
	var ts := Time.get_ticks_msec() / 1000.0
	_ring(me, R, Color(214 / 255.0, 245 / 255.0, 160 / 255.0, 0.45), 2.0)
	var tg: Node = a["target"]
	var at: Vector2 = tg.global_position if tg else a["pos"]
	var ok := tg != null or kind == "pt"
	var line := Color(214 / 255.0, 245 / 255.0, 160 / 255.0, 0.75) if ok else Color(240 / 255.0, 200 / 255.0, 160 / 255.0, 0.6)
	var from := me + Vector2(0, -20)
	var mid := Vector2((me.x + at.x) / 2.0, minf(me.y, at.y) - 60.0)
	var to := at - Vector2(0, 20.0 if tg else 0.0)
	var pts := PackedVector2Array()
	for i in 25:
		var k := i / 24.0
		pts.append(from.lerp(mid, k).lerp(mid.lerp(to, k), k))
	for i in range(0, 24, 2):
		draw_line(pts[i], pts[i + 1], line, 2.4, true)
	var rr := 28.0 + sin(ts * 6.0) * 3.0
	if kind == "pt":
		var dp := caster.druid
		rr = 80.0 * (1.0 + 0.15 * dp.rk("d_spore", "wide")) if id == "d_spore" else 130.0 * (1.0 + 0.15 * dp.rk("d_bloom", "rad"))
	elif tg is EnemyBase and tg.is_big():
		rr = 40.0 + sin(ts * 6.0) * 3.0
	var fill := Color(166 / 255.0, 227 / 255.0, 106 / 255.0, 0.18) if ok else Color(240 / 255.0, 180 / 255.0, 140 / 255.0, 0.15)
	_ring(at, rr, Color("d7f5b0") if ok else Color("f0c8a0"), 3.0, fill)
	for k in 4:
		var d := Vector2.RIGHT.rotated(ts * 1.5 + k * PI / 2.0)
		draw_line(at + Vector2(d.x, d.y * TILT) * (rr - 7.0), at + Vector2(d.x, d.y * TILT) * (rr + 7.0), Color("d7f5b0") if ok else Color("f0c8a0"), 3.0, true)

class_name AimOverlay
extends Node2D
## The sight shown while an ability button is dragged (web drawDAim).

const TILT := 0.78

var caster: AbilityCaster

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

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
	_batch.draw_set_transform(at, 0, Vector2(1, TILT))
	if fill.a > 0.0:
		_batch.draw_circle(Vector2.ZERO, r, fill)
	_batch.draw_arc(Vector2.ZERO, r, 0, TAU, 48, col, w)
	_batch.draw_set_transform(Vector2.ZERO)

func _paint() -> void:
	var a := caster.aim
	if not a["on"]:
		return
	var id: String = a["id"]
	var me := caster.player.global_position
	var R := caster.aim_range(id)
	var kind: String = GameData.of("abilities")["aim"][id]["k"]
	var ts := Time.get_ticks_msec() / 1000.0
	if kind == "hold":
		return
	var feid_aim := id.begins_with("f_")   # web fwDrawAim: the purple sight
	var main := Color("d8ccff") if feid_aim else Color("d7f5b0")
	var soft := Color(190 / 255.0, 175 / 255.0, 1.0) if feid_aim else Color(214 / 255.0, 245 / 255.0, 160 / 255.0)
	if id == "frostc":
		var fa: float = a["dir"].angle()
		var at0 := me + Vector2(0, -14)
		YetiArt.wedge(_batch, at0, fa, 1.1, R, Color(175 / 255.0, 228 / 255.0, 248 / 255.0, 0.2 + sin(ts * 6.0) * 0.05), Color(215 / 255.0, 244 / 255.0, 253 / 255.0, 0.9), 2.4)
		return
	_ring(me, R, Color(soft, 0.45), 2.0)
	if kind == "dir":
		var ang: float = a["dir"].angle()
		var hw := FeidPowers.num("push", "arc")
		var cone := PackedVector2Array([Vector2.ZERO])
		for i in 17:
			var an := ang - hw + i / 16.0 * hw * 2.0
			cone.append(Vector2(cos(an), sin(an)) * R)
		_batch.draw_set_transform(me, 0, Vector2(1, TILT))
		_batch.draw_colored_polygon(cone, Color(155 / 255.0, 124 / 255.0, 240 / 255.0, 0.18))
		cone.append(Vector2.ZERO)
		_batch.draw_polyline(cone, Color(main, 0.8), 2.5, true)
		_batch.draw_set_transform(Vector2.ZERO)
		return
	var tg: Node = a["target"] if is_instance_valid(a["target"]) else null
	var at: Vector2 = tg.global_position if tg else a["pos"]
	var ok := tg != null or kind == "pt"
	var line := Color(soft, 0.8) if ok else Color(240 / 255.0, 200 / 255.0, 160 / 255.0, 0.6)
	var from := me + Vector2(0, -20)
	var mid := Vector2((me.x + at.x) / 2.0, minf(me.y, at.y) - 60.0)
	var to := at - Vector2(0, 20.0 if tg else 0.0)
	var pts := PackedVector2Array()
	for i in 25:
		var k := i / 24.0
		pts.append(from.lerp(mid, k).lerp(mid.lerp(to, k), k))
	for i in range(0, 24, 2):
		_batch.draw_line(pts[i], pts[i + 1], line, 2.4, true)
	var rr := 28.0 + sin(ts * 6.0) * 3.0
	if kind == "pt":
		var dp := caster.druid
		rr = 80.0 * (1.0 + 0.15 * dp.rk("d_spore", "wide")) if id == "d_spore" else 130.0 * (1.0 + 0.15 * dp.rk("d_bloom", "rad"))
		if id == "f_hole":
			rr = FeidPowers.num("hole", "R") * (1.0 + (FeidPowers.num("hole", "RR") if caster.feid.rk("f_hole", "grav") >= 1 else 0.0))
	elif tg is PushStone or tg is DropItem:
		rr = 22.0 + sin(ts * 6.0) * 3.0
	elif tg is EnemyBase and tg.is_big():
		rr = 40.0 + sin(ts * 6.0) * 3.0
	var fill := Color(soft, 0.2) if ok else Color(240 / 255.0, 180 / 255.0, 140 / 255.0, 0.15)
	_ring(at, rr, main if ok else Color("f0c8a0"), 3.0, fill)
	for k in 4:
		var d := Vector2.RIGHT.rotated(ts * 1.5 + k * PI / 2.0)
		_batch.draw_line(at + Vector2(d.x, d.y * TILT) * (rr - 7.0), at + Vector2(d.x, d.y * TILT) * (rr + 7.0), main if ok else Color("f0c8a0"), 3.0, true)

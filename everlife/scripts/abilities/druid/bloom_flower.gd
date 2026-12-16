class_name BloomFlower
extends Node2D
## A healing flower that pulses (web updBlooms, drawBloomF).

const TILT := 0.78
const INK := Color("2e2418")

var powers: DruidPowers
var R := 130.0
var left := 4
var st := {}           # DruidStats.bloom at the cast
var next := 0.7
var size := 1.0
var _age := 0.0
var _fade := 0.0
var _xp := 0

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	_age += dt
	queue_redraw()
	if left <= 0:
		_fade += dt
		if _fade > 0.8:
			powers.blooms.erase(self)
			queue_free()
		return
	next -= dt
	if next > 0.0:
		return
	next = st["every"]
	left -= 1
	_pulse()

## Heals the player and the creatures inside; then whatever the specialization adds.
func _pulse() -> void:
	Snd.play("pick")
	SpellFx.ring(powers.caster.world(), global_position, R, 0.7, Color("f6e27a"), true)
	var player := powers.player
	var h: float = st["heal"]
	var over := 0.0   # healing nobody needed (Life Overflow)
	if player.is_alive() and AbilityWorld.dist(player.global_position, global_position) < R:
		var got := powers.heal(h)
		over += h - got
		if got > 0.0 and _xp < 10:
			var g := mini(10 - _xp, int(ceilf(got / 5.0)))
			_xp += g
			powers.caster.ability_xp(g)
		if st["cleanse"]:
			Afflictions.of(player).clear()
		if st["buff_dmg"] > 0.0:
			powers.auras.war(st["buff_dmg"], st["buff_aspd"], float(st["every"]) + 0.2)
	var plant_h := h * DruidPowers.num("bloom", "plant_mult") * powers.auras.summon_healing()
	for a in powers.alive_list(powers.creatures):
		if a.hp > 0 and AbilityWorld.dist(a.global_position, global_position) < R:
			var hh := minf(a.max_hp - a.hp, plant_h)
			over += plant_h - maxf(0.0, hh)
			if hh > 0.0:
				a.hp += hh
				powers.text(a.global_position, 110.0 if a.kind == "tree" else 50.0, "+%d" % int(roundf(hh)), "8fe07a")
			if st["buff_dmg"] > 0.0:
				a.war_t = float(st["every"]) + 0.2
				a.war_dmg = st["buff_dmg"]
				a.war_aspd = st["buff_aspd"]
	if st["over_pct"] > 0.0 and over > 0.0:   # one cap for the whole pulse
		var dm := minf(st["over_cap"], over * float(st["over_pct"]))
		var hit := false
		for o in powers.foes():
			if AbilityWorld.dist(o.global_position, global_position) < st["over_r"]:
				powers.hit(o, dm, AbilityWorld.toward(global_position, o.global_position), 0.0)
				hit = true
		if hit:
			SpellFx.ring(powers.caster.world(), global_position, st["over_r"], 0.4, Color("f7b8cb"))

func _oval(p: Vector2, rx: float, ry: float, col: Color, ink := 2.0) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var a := TAU * i / 16.0
		pts.append(p + Vector2(cos(a) * rx, sin(a) * ry))
	_batch.draw_colored_polygon(pts, col)
	_batch.draw_polyline(pts, INK, ink, true)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ts := Time.get_ticks_msec() / 1000.0
	var grow := minf(1.0, _age / 0.5)
	modulate.a = maxf(0.0, 1.0 - _fade / 0.8)
	var s := size * grow
	if s <= 0.01:
		return
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
	_batch.draw_circle(Vector2.ZERO, R * grow, Color(Color("f6e27a"), 0.12 + 0.1 * sin(ts * 3.0)))
	_batch.draw_arc(Vector2.ZERO, R * grow, 0, TAU, 48, Color(Color("f6e27a"), 0.45), 2.0)
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(s, s * 0.28))
	_batch.draw_circle(Vector2.ZERO, 22.0, Color(30 / 255.0, 20 / 255.0, 12 / 255.0, 0.28))
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(s, s))
	var stem := PackedVector2Array()
	for i in 9:
		var k := i / 8.0
		stem.append(Vector2.ZERO.lerp(Vector2(-6, -24), k).lerp(Vector2(-6, -24).lerp(Vector2(2, -48), k), k))
	_batch.draw_polyline(stem, INK, 6.0, true)
	_batch.draw_polyline(stem, Color("6f9a42"), 3.4, true)
	for sx in [-1.0, 1.0]:
		_batch.draw_set_transform(Vector2(sx * 2.0, -16.0 - (8.0 if sx > 0 else 0.0)) * s, sx * 0.7, Vector2(s, s))
		_batch.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(sx * 10, -6), Vector2(sx * 22, 0), Vector2(sx * 10, 5)]), Color("7fae4c"))
		_batch.draw_polyline(PackedVector2Array([Vector2.ZERO, Vector2(sx * 10, -6), Vector2(sx * 22, 0), Vector2(sx * 10, 5), Vector2.ZERO]), INK, 1.6, true)
	var head := Vector2(2, -52) * s
	var op := 0.85 + 0.15 * sin(ts * 2.2)
	for k in 8:
		var rot := k / 8.0 * TAU + ts * 0.15
		_batch.draw_set_transform(head, rot, Vector2(s * op, s * op))
		_oval(Vector2(0, -15), 7.5, 14.0, Color("f7b8cb") if k % 2 else Color("fde3ea"))
	_batch.draw_set_transform(head, 0, Vector2(s, s))
	_oval(Vector2.ZERO, 8.0, 8.0, Color("f6c94c"))
	_batch.draw_circle(Vector2(-2, -2), 2.6, Color("fff3b8"))
	var pulse := maxf(0.0, 1.0 - next / 1.5) if left > 0 else 0.0
	if pulse > 0.8:
		_batch.draw_circle(Vector2.ZERO, 16.0, Color(1, 246 / 255.0, 190 / 255.0, 0.8 * (pulse - 0.8) * 5.0))

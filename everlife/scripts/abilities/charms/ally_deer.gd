class_name AllyDeer
extends Node2D
## A deer answering the Hart Charm (web callDeer / updAllies / drawAlly). Foes hunt it too (Allies).

const TILT := 0.78

var owner_player: Player
var side := 1.0
var life := 14.0
var hp := 20.0
var age := 0.0
var cd := 0.4
var hop := 0.0
var walk := 0.0
var fs := 1.0
var moving := false

func _ready() -> void:
	add_to_group("ally_deer")
	add_to_group("allies")

func _w(from: Vector2, to: Vector2) -> Vector2:
	return Vector2(to.x - from.x, (to.y - from.y) / TILT)

func _physics_process(dt: float) -> void:
	age += dt
	life -= dt
	cd -= dt
	hop -= dt
	var p := owner_player
	if life <= 0.0 or hp <= 0.0 or not is_instance_valid(p) or not p.is_alive():
		SpellFx.burst(get_parent(), global_position, SpellFx.LEAVES, 12)
		queue_free()
		return
	var target: Node2D = null
	var bd := 1e9
	for o in AbilityWorld.foes(get_tree()):
		if o.is_in_group("bosses") and not o.bar_on():
			continue
		if _w(p.global_position, o.global_position).length() > 520.0:
			continue
		var d := _w(global_position, o.global_position).length()
		if d < bd:
			bd = d
			target = o
	var goal := target.global_position if target else p.global_position + Vector2(side * 54.0, 18.0)
	var v := _w(global_position, goal)
	var dist := maxf(v.length(), 0.001)
	moving = false
	if dist > (34.0 if target else 14.0):
		var k := 1.0 if target else minf(2.2, 1.0 + dist / 260.0)
		var step := Vector2(v.x, v.y * TILT) / dist * (235.0 if target else 170.0) * k * dt
		for s in [step, Vector2(step.x, 0), Vector2(0, step.y)]:
			if not AbilityWorld.blocked(self, global_position + s):
				global_position += s
				moving = true
				break
	if absf(v.x) > 2.0:
		fs = 1.0 if v.x > 0.0 else -1.0
	if moving:
		walk += dt * 13.0
	if not target and _w(global_position, p.global_position).length() > 650.0:
		global_position = p.global_position + Vector2(side * 50.0, 20.0)
		SpellFx.burst(get_parent(), global_position, SpellFx.LEAVES, 8)
	if target and dist <= 44.0 and cd <= 0.0:
		cd = 0.8
		hop = 0.2
		var n := maxi(1, int(roundf(float(ItemData.gear("sword")["dmg"]) * 0.5 * (1.0 + Stats.av(p.state, "mag") * 0.02))))
		target.magic_hit(n, v / dist, 300.0, p)

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	var t := Time.get_ticks_msec()
	modulate.a = clampf(minf(age * 3.0, life * 1.5), 0.0, 1.0)
	var rx := 30.0 + sin(t / 260.0 + side) * 2.0
	var ring := SkelArt.ell_pts(0, 0, rx, 11.0)
	draw_colored_polygon(ring, Color(206 / 255.0, 232 / 255.0, 150 / 255.0, 0.32))
	ring.append(ring[0])
	draw_polyline(ring, Color(246 / 255.0, 214 / 255.0, 92 / 255.0, 0.7), 1.8)
	var up := Vector2(0, -sin(hop / 0.2 * PI) * 10.0 if hop > 0.0 else 0.0)
	AnimalArt.deer(self, up, true, false, moving, false, walk, fs)
	if hp < 20.0:   # web: a health bar once hurt
		draw_rect(Rect2(-15, -62, 30, 8), Color("2e2418"))
		draw_rect(Rect2(-13, -60, 26, 4), Color("6b3a3a"))
		draw_rect(Rect2(-13, -60, 26.0 * maxf(0.0, hp) / 20.0, 4), Color("cf4b3a"))

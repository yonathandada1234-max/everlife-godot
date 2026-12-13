class_name PushStone
extends StaticBody2D
## Pushable stone. Port of pushDefs()/resetPush()/pushRock()/drawPushQ()/rockHits().
## Small stones need Strength 2, the big boulder at the cave needs Strength 4 (or Agility 4 to squeeze past).
## Pushing = interact button next to it. It rolls up to 100 px (big: 140 px) and hurts enemies it hits.

const TILT := 0.78
const RHW := 55.0
const LR := 150.0
const INK := Color("2e2418")

var big := false
var r := 17.0
var req := 2
var ang := 0.0
var t := 1.0          # web q.t: 1 = at rest, <1 = rolling
var fx := 0.0
var fy := 0.0
var tx := 0.0
var ty := 0.0
var a0 := 0.0
var da := 0.0
var shake := 0.0
var _was_moving := false
var ux := 0.0
var uy := 0.0
var hit_set := {}
var pusher: Node = null   # who gets the XP for enemies the stone kills
var hit_dmg := 6      # web rockHits(): big ? 15+round(str*1.5) : 6+round(str)
var seed_x := 0.0     # the web uses the stone's start x to vary its outline
var world: Node       # forest_world.gd
var prio := 10
var button_kind := "push"

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	add_to_group("interactables")
	collision_layer = 1
	add_child(Shapes.ellipse(r, r * TILT, 20))
	seed_x = position.x
	fx = position.x
	fy = position.y

## Telekinesis lifts a small stone off the ground (web moves it far away) and puts it back.
func take() -> void:
	position = Vector2(-99999, -99999)
	fx = position.x
	fy = position.y
	tx = position.x
	ty = position.y

func put(at: Vector2) -> void:
	position = at
	fx = at.x
	fy = at.y
	tx = at.x
	ty = at.y

# ---- interact button ----
func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - position.x, (p.global_position.y - position.y) / TILT).length() - r

func can_interact(p: Node) -> bool:
	return t >= 1.0 and interact_dist(p) < 50.0

func button_anchor() -> Vector2:
	return Vector2(position.x, position.y - (20.0 + r * 1.6))

func button_ok_for(p: Node) -> bool:
	return p.state.attr["str"] >= req or (big and _cave_blk() and p.state.attr["agi"] >= 4)

func _cave_blk() -> bool:
	var cv: Vector2 = world.cv
	return Vector2(position.x - cv.x, (position.y - (cv.y + 20.0)) / TILT).length() < r + 30.0

func _toast(s: String) -> void:
	var h := get_tree().get_first_node_in_group("hud")
	if h:
		h.toast(s)

func interact(p: Node) -> void:
	Snd.play("rock", position, big)
	if p.state.attr["str"] < req:
		if big and _cave_blk() and p.state.attr["agi"] >= 4:
			Snd.play("dash")
			_toast("You squeeze through the gap beside the boulder.")
			get_tree().call_group("caves", "enter", p)
			return
		shake = 0.4
		_toast("It won’t budge. (Strength %d · or Agility 4 to squeeze past)" % req if (big and _cave_blk()) else "It won’t budge. (Strength %d)" % req)
		return
	var dx: float = position.x - p.global_position.x
	var dy: float = (position.y - p.global_position.y) / TILT
	var l := maxf(sqrt(dx * dx + dy * dy), 0.0001)
	dx /= l
	dy /= l
	var D := 140.0 if big else 100.0
	var rr := r * 0.8
	var best := 0.0
	var d := 10.0
	while d <= D:
		var cx := position.x + dx * d
		var cy := position.y + dy * d * TILT
		var bad: bool = world.stone_spot_bad(cx, cy, self)
		var k := 0
		while k < 6 and not bad:
			var a := k / 6.0 * 6.283
			var px := cx + cos(a) * rr
			var py := cy + sin(a) * rr * TILT
			if world.tree_at(px, py) or absf(px - world.river_x(py)) < RHW + 4.0 or Vector2(px - world.lake.x, (py - world.lake.y) / TILT).length() < LR + 4.0 or world.hit_push(px, py, self):
				bad = true
			k += 1
		if bad:
			break
		best = d
		d += 10.0
	if best < 20.0:
		shake = 0.4
		return
	ux = dx
	uy = dy
	hit_set = {}
	var av_str := Stats.av(p.state, "str")   # web rockHits(): AV(str)
	hit_dmg = (15 + int(roundf(av_str * 1.5))) if big else (6 + int(roundf(av_str)))
	pusher = p
	fx = position.x
	fy = position.y
	tx = position.x + dx * best
	ty = position.y + dy * best * TILT
	t = 0.0
	a0 = ang
	da = (1.0 if dx >= 0 else -1.0) * best / r * 0.9
	if big and not world.rock_moved:
		world.rock_moved = true
		_toast("The boulder rolls aside.")

func _physics_process(dt: float) -> void:
	if t < 1.0:
		t = minf(1.0, t + dt * (1.1 if big else 1.8))
		var e := 1.0 - pow(1.0 - t, 3.0)
		position = Vector2(fx + (tx - fx) * e, fy + (ty - fy) * e)
		ang = a0 + da * e
		_rock_hits()
	if shake > 0.0:
		shake -= dt
		queue_redraw()
	elif _was_moving or t < 1.0:
		queue_redraw()
	_was_moving = t < 1.0 or shake > 0.0

func _rock_hits() -> void:
	for o in get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("animals"):
		if o.hp <= 0 or hit_set.has(o):
			continue
		var rad := r + 16.0
		if Vector2(o.global_position.x - position.x, (o.global_position.y - position.y) / TILT).length() > rad:
			continue
		hit_set[o] = true
		o.last_hit_by = pusher
		o.hit_by_rock(hit_dmg, Vector2(ux, uy), big)

func _paint() -> void:
	var sc := 1.36 if big else 0.44
	var off := Vector2(sin(Time.get_ticks_msec() / 25.0) * 2.5 if shake > 0.0 else 0.0, 0)
	_batch.draw_set_transform(off, 0, Vector2(1, 0.38))
	_batch.draw_circle(Vector2.ZERO, 50.0 if big else 18.0, Color(INK, 0.22))
	_batch.draw_set_transform(off + Vector2(0, -34.0 * sc), ang, Vector2(sc, sc))
	var pts := PackedVector2Array()
	for i in 11:
		var a := i / 11.0 * 6.283
		var rr := 38.0 + sin(i * 2.1 + (0.0 if big else seed_x)) * 4.0
		pts.append(Vector2(cos(a) * rr, sin(a) * rr * 0.92))
	_batch.draw_colored_polygon(pts, Color("8f8a7c") if big else Color("9a9584"))
	var cl := pts.duplicate()
	cl.append(pts[0])
	_batch.draw_polyline(cl, INK, 2.4)
	var gh := PackedVector2Array()
	for v in cl:
		gh.append(v + Vector2(1.3, 0.9))
	_batch.draw_polyline(gh, Color(INK, 0.4), 1.1)
	var hl := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		hl.append(Vector2(-10, -14) + Vector2(cos(a) * 16.0, sin(a) * 10.0).rotated(-0.4))
	_batch.draw_colored_polygon(hl, Color("a09b8d") if big else Color("aaa596"))
	var lw := 1.8 if big else 1.8 / 0.7
	var cc := Color(INK, 0.45)
	_batch.draw_polyline(PackedVector2Array([Vector2(-6, 14), Vector2(6, 4), Vector2(2, -6)]), cc, lw)
	if big:
		_batch.draw_line(Vector2(14, -16), Vector2(24, -10), cc, lw)
		var moss := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			moss.append(Vector2(8 + cos(a) * 12.0, -32 + sin(a) * 5.0))
		_batch.draw_colored_polygon(moss, Color("6f8c45"))
	if Frostmore.inside(global_position):   # web rnSnow: a cap of snow that stays on top while it rolls
		_batch.draw_set_transform(off + Vector2(0, -34.0 * sc), 0.0, Vector2(sc, sc))
		_batch.draw_colored_polygon(Transform2D(-0.15, Vector2(-6, -24)) * SkelArt.ell_pts(0, 0, 27, 12, 16), Color("f3f7fb"))
		_batch.draw_colored_polygon(Transform2D(-0.1, Vector2(4, -20)) * SkelArt.ell_pts(0, 0, 16, 6, 14), Color("dfe8f1"))
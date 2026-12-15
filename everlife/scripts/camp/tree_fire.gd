class_name TreeFire
extends Node2D
## A tree on fire (web burnTree / drawBurn / drawChar): after one game hour only a charred stump is
## left, with 2-3 pieces of charcoal. Child of its ForestObject.

const INK := Color("2e2418")

var burn_at := 0.0
var charred := false
var _story: StoryState
var _flames := []   # [x, y, size, phase, delay]

## Sets a pine or round tree alight (not Tom's, not one a Druid has woken).
static func burn(o: ForestObject, story: StoryState, at_clock := -1.0, quiet := false) -> TreeFire:
	if o.kind not in ["pine", "round"] or o.awake or o.has_meta("fire") or o.position.distance_to(Tom.FOOT) < 4.0:
		return null
	var f := TreeFire.new()
	f._story = story
	f.burn_at = story.clock if at_clock < 0.0 else at_clock
	var pts := [[-9, -28], [10, -36], [0, -56], [-6, -74], [7, -50], [1, -90]] if o.kind == "pine" else [[-20, -50], [14, -58], [-2, -80], [24, -44], [-26, -66], [6, -72]]
	for i in pts.size():
		f._flames.append([pts[i][0] + randf_range(-3, 3), pts[i][1] + randf_range(-3, 3), 7.0 + randf() * 5.0, randf() * TAU, i * 0.08])
	o.set_meta("fire", f)
	o.add_child(f)
	o.add_to_group("burnt_trees")
	var glow := FireGlow.new()
	f.add_child(glow)
	if not quiet:
		Snd.play("ignite", o.position)
	return f

## A save says it already burnt down.
func char_now(drop_coal: bool) -> void:
	charred = true
	var o: ForestObject = get_parent()
	o.body.visible = false
	o.set_charred()
	for c in get_children():
		c.queue_free()
	if drop_coal:
		var n := 2 + (1 if randf() < 0.5 else 0)
		for j in n:
			DropItem.spawn(o.get_parent(), o.position + Vector2((j - (n - 1) / 2.0) * 18.0 + randf_range(-3, 3), 8.0 + randf_range(-4, 4)), "coal")
		SpellFx.burst(o.get_parent(), o.position, [Color("2a221c"), Color("4a423a"), Color("f08a35")], 18, 90.0, 40.0)
	queue_redraw()

func _physics_process(_dt: float) -> void:
	if not charred and _story.clock - burn_at >= 60.0:
		char_now(true)

func _process(_dt: float) -> void:
	if ViewUtil.near_view(self, global_position + Vector2(0, -60), 160.0):
		queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ts := float(Time.get_ticks_msec())
	if charred:
		_draw_stump(ts, _story.clock - burn_at - 60.0)
		return
	var p := clampf((_story.clock - burn_at) / 60.0, 0.0, 1.0)
	var strength := minf(1.0, 0.4 + p * 4.0) * (1.0 - (p - 0.85) * 3.0 if p > 0.85 else 1.0)
	var soot := Color(28 / 255.0, 20 / 255.0, 16 / 255.0, p * 0.45)
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, -54, 24, 30), soot)   # the crown darkens
	for i in 3:
		var ph := fmod(ts / 2200.0 + i / 3.0 + global_position.x * 0.001, 1.0)
		_batch.draw_circle(Vector2(sin(ph * 5.0 + i) * 8.0 + ph * 12.0, -96.0 - ph * 70.0), 6.0 + ph * 14.0, Color(Color("6b6560"), (1.0 - ph) * 0.32 * minf(1.0, p * 6.0 + 0.3)))
	for f in _flames:
		if p < f[4]:
			continue
		var k: float = strength * (1.0 + 0.22 * sin(ts / 85.0 + f[3]))
		FireArt.draw(_batch, f[0], f[1], f[2] * 0.7 * k, f[2] * 1.5 * k)

func _draw_stump(ts: float, age: float) -> void:
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 0, 28, 10), Color(40 / 255.0, 33 / 255.0, 28 / 255.0, 0.55))
	for s in [[-16, 2, 4.0], [13, -2, 3.5], [-4, 4, 3.0], [19, 3, 2.5], [-22, -2, 2.5]]:
		_batch.draw_colored_polygon(SkelArt.ell_pts(s[0], s[1], s[2], s[2] * 0.5), Color(120 / 255.0, 112 / 255.0, 102 / 255.0, 0.5))
	SkelArt.poly(_batch, [[-8, 1], [-7, -11], [-3, -17], [0, -12], [3, -16], [6, -9], [8, 1]], Color("2a221c"))
	for s in [[-15, -2, 5.0, 3.0], [12, 0, 6.0, 3.2], [2, 4, 4.0, 2.4]]:
		SkelArt.oval(_batch, s[0], s[1], s[2], s[3], Color("1e1915"))
	if age < 20.0:   # embers still glow for a while
		var a := 1.0 - age / 20.0
		for s in [[-14, -3, 0.0], [11, -1, 2.0], [1, 3, 4.0], [-4, -9, 1.0]]:
			_batch.draw_circle(Vector2(s[0], s[1]), 1.6, Color(Color("f08a35"), a * (0.5 + 0.5 * sin(ts / 160.0 + s[2]))))

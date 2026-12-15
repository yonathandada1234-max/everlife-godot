class_name FrostPine
extends ForestObject
## A snowy pine of Frostmore. Some bear frostplums: strike the tree and they drop; they grow back in time.
## Burns and can be woken like any pine (it is a ForestObject).

var sz := 1.0
var ph := 0.0
var fruit := 0
var regrow_clock := 0.0
var story: StoryState

class Body extends ForestBody:
	var tree: FrostPine
	var shown: Mesh

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0, Vector2(tree.sz, tree.sz))
		draw_mesh(shown, null)
		for k in tree.fruit:
			var q: Vector2 = [Vector2(-15, -24), Vector2(13, -30), Vector2(-6, -52), Vector2(8, -58)][k]
			draw_line(q + Vector2(0, -5), q + Vector2(1, -9), ForestBody.INK, 1.6)
			draw_circle(q, 4.6, Color("5f8fc9"))
			draw_arc(q, 4.6, 0, TAU, 16, ForestBody.INK, 1.8)
			draw_circle(q + Vector2(-1.5, -1.6), 1.4, Color("cfe3f7"))

func _ready() -> void:
	add_to_group("trees")
	sz = data["sz"]
	ph = data["ph"]
	fruit = 2 if data["fruit"] else 0
	var shadow := MeshBrush.new()
	FrostArt.pine_shadow(shadow, sz)
	add_child(MeshBrush.sheet(shadow.mesh()))
	var brush := MeshBrush.new()
	FrostArt.pine(brush, data["L"], ph)
	var b := Body.new()
	b.tree = self
	b.shown = brush.mesh()
	body = b
	add_child(body)

func _draw() -> void:
	pass

## A blow to the trunk: the tree shivers and lets its frostplums fall (web fruitHit).
func hit_shake() -> void:
	if kind == "char":
		return
	sh = 0.5
	Snd.play("rustle", global_position)
	if fruit <= 0:
		return
	for k in fruit:
		var at := position
		for t in 12:
			var a := randf() * TAU
			var r := 26.0 + randf() * 26.0
			at = position + Vector2(cos(a) * r, 12.0 + absf(sin(a)) * r * .6 * 0.78)
			if Frostmore.walk(at):
				break
		var drop := DropItem.spawn(get_parent(), at, "frostfruit")
		drop.fall_h = 55.0 + k * 12.0
		drop.fall_t = -k * 0.09
	fruit = 0
	regrow_clock = story.clock + float(FrostLayout.data()["fruit_regrow"])
	body.queue_redraw()

func sway(ws: float, ts: float, dt: float) -> void:
	sh = maxf(0.0, sh - dt)
	body.rotation = sin(ts / 1000.0 * .7 + ph) * .012 + ws * .015 + (sin(sh * 45.0) * sh * .12 if sh > 0.0 else 0.0)
	if fruit == 0 and data["fruit"] and regrow_clock > 0.0 and story.clock >= regrow_clock and kind != "char":
		fruit = 2
		regrow_clock = 0.0
		body.queue_redraw()

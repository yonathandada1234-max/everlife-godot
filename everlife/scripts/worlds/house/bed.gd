class_name Bed
extends Node2D
## The crafted bed, placed inside the house (web HOMEF.bed, drawBed, bedDlg, bedSleep).

const TILT := 0.78
var story: StoryState
var prio := 2
var button_kind := "sleep"

func _ready() -> void:
	add_to_group("interactables")
	add_to_group("beds")
	var body := StaticBody2D.new()   # web bedHit(x, y, 12)
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(98, 75)
	cs.shape = shape
	cs.position = Vector2(0, -26.5)
	body.add_child(cs)
	add_child(body)

func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - position.x, (p.global_position.y - (position.y - 26.0)) / TILT).length()

func can_interact(p: Node) -> bool:
	return interact_dist(p) < 95.0

func button_anchor() -> Vector2:
	return position + Vector2(0, -105)

func interact(p: Node) -> void:
	var d: DialogBox = get_tree().get_first_node_in_group("dialog")
	d.show_dialog("Bed", "Soft yeti fur over a sturdy frame.",
		[["Sleep", _sleep.bind(p)], ["Pick up", _pick_up.bind(p)], ["Not now", d.close]])

func _pick_up(p: Node) -> void:
	story.bed = []
	p.state.bag.counts["bed"] = p.state.bag.count("bed") + 1
	p.state.bag.fresh["bed"] = true
	get_tree().get_first_node_in_group("dialog").close()
	ItemActions.toast(p, "You picked up the Bed.")
	SaveManager.request(get_tree())
	queue_free()

## Sleeping in a bed goes to morning (or two hours by day), heals and leaves you rested for an hour.
func _sleep(p: Node) -> void:
	var to_morning := fposmod(6.0 * 60.0 - fmod(story.clock, 1440.0), 1440.0)
	var time := maxf(30.0, to_morning if DayNight.night > 0.3 else 120.0)
	story.clock += time
	DayNight.night = DayNight.night_at(story.clock)
	p.state.hp = p.state.max_hp
	p.state.rested_until = story.clock + 60.0
	get_tree().get_first_node_in_group("dialog").close()
	var hours := maxi(1, int(roundf(time / 60.0)))
	var hud := get_tree().get_first_node_in_group("hud")
	if hud:
		hud.fade()
		hud.toast("You slept for %d%s and woke up rested." % [hours, " hour" if hours == 1 else " hours"])
	for w in get_tree().get_nodes_in_group("worlds"):
		w.life.skip(time / 2.0)
	SaveManager.request(get_tree())

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_batch.soft = true   # drawn once and kept
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 2, 50, 10), Color(30 / 255.0, 20 / 255.0, 12 / 255.0, 0.3))
	SkelArt.poly(_batch, [[-44, -62], [44, -62], [44, -46], [-44, -46]], Color("6b4a2c"))
	SkelArt.poly(_batch, [[-44, -78], [44, -78], [44, -62], [-44, -62]], Color("7a5636"))
	for x in [-14.0, 14.0]:
		_batch.draw_line(Vector2(x, -78), Vector2(x, -62), Color(40 / 255.0, 26 / 255.0, 16 / 255.0, 0.5), 1.3)
	SkelArt.poly(_batch, [[-40, -48], [40, -48], [40, -4], [-40, -4]], Color("5e4128"))
	SkelArt.poly(_batch, [[-34, -52], [34, -52], [32, -38], [-32, -38]], Color("f2ecdf"))
	for x in [-10.0, 10.0]:
		_batch.draw_line(Vector2(x, -50), Vector2(x, -40), Color(120 / 255.0, 110 / 255.0, 95 / 255.0, 0.5), 1.2)
	var fur := [[-42, -38], [42, -38]]
	for k in range(18, -1, -1):
		fur.append([-42.0 + k * 84.0 / 18.0, -4.0 + (4.0 if k % 2 else 0.0)])
	SkelArt.poly(_batch, fur, Color("ece6dc"))
	for k in 9:
		var x := -34.0 + k * 8.5
		_batch.draw_line(Vector2(x, -32 + (k % 3) * 4), Vector2(x + 2, -24 + (k % 3) * 4), Color(150 / 255.0, 140 / 255.0, 125 / 255.0, 0.6), 1.2)
	_batch.draw_colored_polygon(SkelArt.ell_pts(14, -20, 16, 7), Color(190 / 255.0, 180 / 255.0, 165 / 255.0, 0.5))

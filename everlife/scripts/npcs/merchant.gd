class_name Merchant
extends Node2D
## The night merchant of Frostmore (world expansion): each night he picks another place in the snow, gallops
## down out of the sky to it when someone comes near, sells from a small changing stock, and gallops off again
## before morning. Times, places and wares: data/merchant.json.

const TILT := 0.78

var world: ForestWorld
var prio := 30
var button_kind := "talk"
var st := "away"   # away, flying, here, leaving
var t := 0.0
var dir := 1.0     # which way he gallops
var _asker: Node
var _t := 0.0

func _ready() -> void:
	add_to_group("interactables")
	add_to_group("merchants")
	NpcGuard.add(self, 118.0, func(): return st == "here")
	visible = false

func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - position.x, (p.global_position.y - position.y) / TILT).length()

func can_interact(p: Node) -> bool:
	return st == "here" and interact_dist(p) < 100.0

func button_anchor() -> Vector2:
	return position + Vector2(0, -140)

## A random open place in the snow, away from the yetis and the giant.
static func pick_spot() -> Vector2:
	var d := MerchantData.db()
	var a: Array = d["area"]
	var map := FrostLayout.data()
	var at := Frostmore.arrival()
	for k in 300:
		var q := Vector2(randf_range(a[0], a[2]), randf_range(a[1], a[3]))
		var p := Vector2(Frostmore.x0(), 0) + q
		if not (Frostmore.walk(p) and Frostmore.walk(p + Vector2(-70, 0)) and Frostmore.walk(p + Vector2(70, 0)) and Frostmore.walk(p + Vector2(0, 50))):
			continue
		if q.distance_to(Vector2(map["giant"][0], map["giant"][1])) < float(d["clear_of_giant"]):
			continue
		if map["yetis"].any(func(y): return q.distance_to(Vector2(y[0], y[1])) < float(d["clear_of_yetis"])):
			continue
		return p
	return at

## How far he still is from his landing place (0,0 once down). Along a slanting path, never straight down.
func _off() -> Vector2:
	var d := MerchantData.db()
	var from := Vector2(-dir * float(d["fly_from"][0]), -float(d["fly_from"][1]))
	if st == "flying":
		var k := clampf(t / float(d["fly_time"]), 0.0, 1.0)
		var left := pow(1.0 - k, 1.5)
		return Vector2(from.x * (1.0 - k), from.y * left)
	if st == "leaving":
		var k := clampf(t / float(d["leave_time"]), 0.0, 1.0)
		return Vector2(-from.x * k, from.y * pow(k, 1.5))
	return Vector2.ZERO

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	var visit := MerchantData.visit_at(world.story.clock)
	match st:
		"away":
			if visit >= 0:
				_come(visit)
		"flying":
			t += dt
			if t >= float(MerchantData.db()["fly_time"]):
				st = "here"
				Snd.play("rock", position)
				ScreenFx.shake(3.0)
				SpellFx.burst(world.actors, position, [Color.WHITE, Color("dff3fa"), Color("bfe6f4")], 24, 150.0, 8.0)
		"here":
			if visit < 0:
				st = "leaving"
				t = 0.0
				Snd.play("ward", position)
		"leaving":
			t += dt
			if t >= float(MerchantData.db()["leave_time"]):
				st = "away"
				visible = false

func _come(visit: int) -> void:
	var near := get_tree().get_nodes_in_group("players").filter(func(p): return p.is_alive() and Frostmore.inside(p.global_position))
	if near.is_empty():
		return
	var story := world.story
	MerchantData.stock_for(story, visit, get_tree().get_nodes_in_group("players"))
	var m: Dictionary = story.merchant
	if not m.has("x"):   # tonight's place, kept through reloads
		var at := pick_spot()
		m["x"] = at.x
		m["y"] = at.y
		m["dir"] = 1.0 if randf() < 0.5 else -1.0
		SaveManager.request(get_tree())
	position = Vector2(m["x"], m["y"])
	dir = float(m["dir"])
	t = 0.0
	if not m.get("down", false):
		if not near.any(func(p): return interact_dist(p) < float(MerchantData.db()["sight"])):
			return   # he has not been seen coming yet
		m["down"] = true
		st = "flying"
		Snd.play("ward", position)
		SaveManager.request(get_tree())
	else:
		st = "here"
	visible = true

# ---- talk ----
func _dlg() -> DialogBox:
	return get_tree().get_first_node_in_group("dialog")

func interact(p: Node) -> void:
	_asker = p
	var lines: Array = MerchantData.db()["greeting"]
	_dlg().show_dialog(MerchantData.speaker(), lines[0], [["…", func():
		_dlg().show_dialog(MerchantData.speaker(), lines[1], [["Show me.", _open_shop], ["Not now.", func(): _dlg().close()]])]])

func _open_shop() -> void:
	_dlg().close()
	var shop := get_tree().get_first_node_in_group("shop")
	if shop:
		shop.open(_asker, world.story, MerchantData)

# ---- look ----
func _process(dt: float) -> void:
	if not visible:
		return
	_t += dt
	if (st != "here" or Engine.get_process_frames() % 3 == 0) and ViewUtil.near_view(self, position + _off() + Vector2(0, -60), 140.0):
		queue_redraw()

func _draw() -> void:
	var b := DrawBatch.new(self)
	b.round_caps = true
	var off := _off()
	var air := clampf(-off.y / 90.0, 0.0, 1.0)
	b.draw_set_transform(Vector2(off.x, 0), 0, Vector2(1, 0.36))
	b.draw_circle(Vector2.ZERO, 40.0 * (1.0 - 0.6 * clampf(-off.y / 430.0, 0.0, 1.0)), Color(0.18, 0.14, 0.09, 0.22))
	# nose down coming in, up going off, rocking with the gallop
	var tilt := 0.0 if st == "here" else ((0.22 if st == "flying" else -0.22) * air + sin(t * 13.0) * 0.07 * air) * dir
	b.draw_set_transform(off, tilt, Vector2(dir, 1))
	MerchantArt.draw(b, air, _t)
	b.flush()

class_name Merchant
extends Node2D
## The night merchant of Frostmore (world expansion): comes down from the sky once a night, sells from a small
## changing stock, and rises again before morning. Times and wares: data/merchant.json.

const TILT := 0.78
const HIGH := 620.0

var world: ForestWorld
var prio := 30
var button_kind := "talk"
var st := "away"   # away, falling, here, rising
var t := 0.0
var _asker: Node
var _t := 0.0

func _ready() -> void:
	var d := MerchantData.db()
	var base := Frostmore.arrival() + Vector2(d["spot"][0], d["spot"][1])
	var at := base
	for k in 60:
		if Frostmore.walk(at) and Frostmore.walk(at + Vector2(0, 40)):
			break
		at = base + Vector2(randf_range(-200, 200), randf_range(-150, 150))
	position = at
	add_to_group("interactables")
	add_to_group("merchants")
	visible = false

func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - position.x, (p.global_position.y - position.y) / TILT).length()

func can_interact(p: Node) -> bool:
	return st == "here" and interact_dist(p) < 100.0

func button_anchor() -> Vector2:
	return position + Vector2(0, -140)

func _height() -> float:
	var d := MerchantData.db()
	if st == "falling":
		var k := clampf(t / float(d["fall_time"]), 0.0, 1.0)
		return HIGH * (1.0 - k) * (1.0 - k)
	if st == "rising":
		var k := clampf(t / float(d["rise_time"]), 0.0, 1.0)
		return HIGH * k * k
	return 0.0

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	var visit := MerchantData.visit_at(world.story.clock)
	match st:
		"away":
			if visit >= 0 and _someone_here():
				var new_visit := int(world.story.merchant.get("visit", -999)) != visit
				MerchantData.stock_for(world.story, visit, get_tree().get_nodes_in_group("players"))
				st = "falling" if new_visit else "here"
				t = 0.0
				visible = true
				if new_visit:
					Snd.play("ward", position)
					SaveManager.request(get_tree())
		"falling":
			t += dt
			if t >= float(MerchantData.db()["fall_time"]):
				st = "here"
				Snd.play("rock", position)
				ScreenFx.shake(3.0)
				SpellFx.burst(world.actors, position, [Color.WHITE, Color("dff3fa"), Color("bfe6f4")], 24, 150.0, 8.0)
		"here":
			if visit < 0:
				st = "rising"
				t = 0.0
				Snd.play("ward", position)
		"rising":
			t += dt
			if t >= float(MerchantData.db()["rise_time"]):
				st = "away"
				visible = false

func _someone_here() -> bool:
	return get_tree().get_nodes_in_group("players").any(func(p): return p.is_alive() and Frostmore.inside(p.global_position))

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
	if (st != "here" or Engine.get_process_frames() % 3 == 0) and ViewUtil.near_view(self, position + Vector2(0, -60.0 - _height()), 120.0):
		queue_redraw()

func _draw() -> void:
	var b := DrawBatch.new(self)
	b.round_caps = true
	var h := _height()
	b.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.36))
	b.draw_circle(Vector2.ZERO, 40.0 * (1.0 - 0.6 * h / HIGH), Color(0.18, 0.14, 0.09, 0.22))
	b.draw_set_transform(Vector2(0, -h))
	MerchantArt.draw(b, clampf(h / 90.0, 0.0, 1.0), _t)
	b.flush()

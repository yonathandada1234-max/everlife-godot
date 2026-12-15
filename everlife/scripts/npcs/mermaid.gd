class_name Mermaid
extends Node2D
## The Lake Mermaid (web MM, lakeHit / mermaidRise / mermaidTalk / drawMermaid). Strike the lake reeds
## four times and she rises; she gives the Tide Charm if you promise to stop.

const TILT := 0.78
const INK := Color("2e2418")
const SKIN := Color("f1cfae")
const HAIR := Color("2f8f9a")
const HAIR2 := Color("47b3b8")

var story: StoryState
var lake := Vector2(2000, 960)   # web AR, radius LR
var lake_r := 150.0

var st := 0            # web MM.st: 0 hidden, 1 rising, 2 talking, 3 leaving, 4 gone
var t := 0.0
var _hits := 0
var _last := -100000
var _for: Node         # who woke her

func _ready() -> void:
	add_to_group("mermaid")
	if story.mermaid_done:
		st = 4

## A blow landed on the lake reeds.
func reed_hit(who: Node) -> void:
	if st != 0:
		return
	var now := Time.get_ticks_msec()
	if now - _last < 350:
		return
	if now - _last > 6000:
		_hits = 0
	_last = now
	_hits += 1
	if _hits >= 4:
		_rise(who)

func _rise(who: Node) -> void:
	st = 1
	t = 0.0
	_for = who
	Snd.play("splash", lake)
	var v := Vector2(who.global_position.x - lake.x, (who.global_position.y - lake.y) / TILT).normalized()
	position = lake + Vector2(v.x * (lake_r - 50.0), v.y * (lake_r - 50.0) * TILT)

func _say(text: String, options: Array) -> void:
	var d: DialogBox = get_tree().get_first_node_in_group("dialog")
	if d:
		d.show_dialog("Mermaid", text, options)

func _talk() -> void:
	_say("Who dares trample my reeds?! ...Wait. You’re a human? A living human? I thought your kind was gone.",
		[["Sorry! I didn’t know anyone lived here.", _plea], ["A human, yes. Who are you?", _plea]])

func _plea() -> void:
	_say("I keep this lake. Please, human, leave my reeds alone. They are the only quiet thing left in this world. Stop, and I’ll give you something in return.",
		[["I’ll stop.", _gift]])

func _gift() -> void:
	_say("Take this charm of the tide. The water will shield you, but it drinks a little of your blood in return. It always does.",
		[["Thank you.", _given]])

func _given() -> void:
	ItemActions.receive(_for, "tide")
	st = 3
	t = 0.0
	story.mermaid_done = true
	get_tree().get_first_node_in_group("dialog").close()
	SaveManager.request(get_tree())

func _process(dt: float) -> void:
	if st == 0 or st >= 4:
		visible = false
		return
	visible = true
	if st != 2:
		t += dt
		if st == 1 and t > 1.5 and is_instance_valid(_for) and _for.is_alive():
			st = 2
			t = 0.0
			_talk()
		elif st == 3 and t > 1.6:
			st = 4
	elif not DialogBox.is_open:   # the talk was cut off (you fell): she comes back up to finish it
		st = 1
		t = 1.3
	queue_redraw()

## Only the part above the water line is drawn (web clips at y 0).
func _clipped(pts: Array, lift: float, col: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1] + lift))
	var water := PackedVector2Array([Vector2(-70, -140), Vector2(70, -140), Vector2(70, 0), Vector2(-70, 0)])
	for piece in Geometry2D.intersect_polygons(p, water):
		_batch.draw_colored_polygon(piece, col)
		piece.append(piece[0])
		_batch.draw_polyline(piece, INK, 1.8)

func _oval(x: float, y: float, rx: float, ry: float, lift: float, col: Color) -> void:
	_clipped(Array(SkelArt.ell_pts(x, y, rx, ry)).map(func(v): return [v.x, v.y]), lift, col)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ts := Time.get_ticks_msec() / 1000.0
	var k := 1.0
	if st == 1:
		k = 1.0 - pow(1.0 - minf(1.0, t / 1.3), 3.0)
	elif st == 3:
		k = maxf(0.0, 1.0 - t / 0.8)
	for i in 3:   # ripples
		var p := fmod(ts * 0.6 + i / 3.0, 1.0)
		var r := 16.0 + p * 34.0
		var ring := SkelArt.ell_pts(0, 0, r, r * TILT, 28)
		ring.append(ring[0])
		_batch.draw_polyline(ring, Color(Color("e8f6f3"), (1.0 - p) * 0.7), 2.0)
	var lift := (1.0 - k) * 66.0 + sin(ts * 1.8) * 1.2
	_clipped([[-13, -52], [-17, -30], [-19, -6], [-9, 8], [0, 10], [9, 8], [19, -6], [17, -30], [13, -52], [0, -58]], lift, HAIR)
	_clipped([[-10, 4], [-9, -24], [-5, -33], [5, -33], [9, -24], [10, 4]], lift, SKIN)
	for s in [-1.0, 1.0]:
		_oval(s * 4.6, -23, 5, 3.4, lift, Color("e58fa3"))
		var hand := Vector2(s * (20.0 if st == 1 else 16.0), (-40.0 if st == 1 else -14.0) + lift)
		if lift - 29.0 < 0.0:
			var from := Vector2(s * 8, -29 + lift)
			hand.y = minf(hand.y, 0.0)
			_batch.draw_line(from, hand, INK, 6.0)
			_batch.draw_line(from, hand, SKIN, 3.6)
	_oval(0, -44, 10, 11, lift, SKIN)
	for s in [-1.0, 1.0]:
		_clipped([[s * 9, -46], [s * 18, -52], [s * 16, -42]], lift, HAIR2)
	_clipped([[-11, -46], [-10, -55], [0, -58], [10, -55], [11, -46], [5, -51], [-1, -49], [-6, -52]], lift, HAIR)
	if lift - 43.0 < 0.0:
		var open := st < 3
		for s in [-1.0, 1.0]:
			_batch.draw_circle(Vector2(s * 4, -43 + lift), 2.2 if open else 1.6, INK)
			_batch.draw_circle(Vector2(s * 4 - 0.6, -43.7 + lift), 0.8, Color.WHITE)
		var talk := DialogBox.talk_amount(["Mermaid"])
		var mouth := 0.6 + talk * 2.0 if talk > 0.0 else (2.5 if open else 1.2)
		_batch.draw_colored_polygon(SkelArt.ell_pts(0, -37 + lift, 2.0, mouth), INK)
	if st == 3 and t > 0.6:   # a flick of her tail as she dives
		var u := minf(1.0, (t - 0.6) / 0.9)
		var h := sin(u * PI) * 38.0
		_batch.draw_set_transform(Vector2.ZERO, sin(u * 9.0) * 0.12, Vector2.ONE)
		_clipped([[-3, 0], [-3, -14], [-16, -34], [-5, -28], [0, -38], [5, -28], [16, -34], [3, -14], [3, 0]], 38.0 - h, HAIR2)
		_batch.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

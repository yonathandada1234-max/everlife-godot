class_name DropItem
extends Node2D
## A thing lying on the ground; any player who walks over it picks it up (web DROPS, drawDropItem, drawBranch).

const TILT := 0.78
const INK := Color("2e2418")

var id := ""
var by: Node = null    # who just dropped it: they must step away before picking it up again
var natural := false   # a branch that grew by itself (counted by ForestLife)
var fall_h := 0.0      # fruit shaken from a tree: the height it still falls from (web q.fh)
var fall_t := 0.0
var _t := 0.0
var _rot := (randf() - 0.5) * 1.4

static func spawn(parent: Node, at: Vector2, item: String, dropper: Node = null) -> DropItem:
	var d := DropItem.new()
	d.id = item
	d.by = dropper
	d.position = at
	parent.add_child(d)
	return d

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	add_to_group("drops")

func _physics_process(dt: float) -> void:
	_t += dt
	if fall_h > 0.0:   # not to be picked up in mid air
		fall_t += dt
		if fall_t >= 0.42:
			fall_h = 0.0
		return
	var luz := id == "luz"
	for p in get_tree().get_nodes_in_group("players"):
		var pd := Vector2(p.global_position.x - position.x, (p.global_position.y - position.y) / TILT).length()
		if p == by:
			if pd > 46.0 or not p.is_alive():
				by = null
			continue
		if p.is_alive() and (not luz or _t > 0.6) and pd < (34.0 if luz else 28.0):
			ItemActions.receive(p, id)
			Snd.play("pick_luz" if luz else "pick")
			queue_free()
			return

func _process(_dt: float) -> void:
	if ViewUtil.near_view(self, global_position, 60.0):
		queue_redraw()

func _paint() -> void:
	if id == "branch":
		_batch.draw_set_transform(Vector2(0, 1), 0, Vector2(1, 4.0 / 15.0))
		_batch.draw_circle(Vector2.ZERO, 15.0, Color(INK, 0.2))
		_batch.draw_set_transform(Vector2.ZERO, _rot)
		for s in [[-15, 0, 15, -1, 3.4], [3, -1, 9, -8, 2.2], [-6, 0, -11, -5, 1.8]]:
			_batch.draw_line(Vector2(s[0], s[1]), Vector2(s[2], s[3]), INK, s[4] + 2.6, true)
			_batch.draw_line(Vector2(s[0], s[1]), Vector2(s[2], s[3]), Color("8a6a44"), s[4], true)
		_batch.draw_circle(Vector2(11, -10), 3.0, Color("7fa856"))
		return
	var luz := id == "luz"
	var sz := 22.0 if luz or id == "coal" else 26.0
	var now := Time.get_ticks_msec()
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	_batch.draw_circle(Vector2.ZERO, 7.0 if luz else 9.0, Color(INK, 0.22))
	var fall := 0.0
	if fall_h > 0.0:
		var k := minf(1.0, fall_t / 0.42)
		fall = (1.0 - k * k) * fall_h
	_batch.draw_set_transform(Vector2(0, -fall))
	if luz:
		var t := fmod(now / 1000.0 + position.x * 0.017, 2.6)
		if t < 0.3:
			var rr := 3.0 + 6.0 * (t / 0.3)
			var col := Color(1.0, 0.97, 0.86, 1.0 - t / 0.3)
			_batch.draw_line(Vector2(-rr, -30), Vector2(rr, -30), col, 2.0)
			_batch.draw_line(Vector2(0, -30 - rr), Vector2(0, -30 + rr), col, 2.0)
	_batch.draw_texture_rect(CrystalUI.icon(id), Rect2(-sz / 2, -sz - 4 + sin(now / 300.0 + position.x) * 2.0, sz, sz), false)

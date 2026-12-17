class_name Passage
extends Node2D
## The way between life and death (web deathWarp, afterlifeBossDown, reviveWarp): a player who falls wakes
## in Reaper's Gate; when its boss falls, a golden circle carries everyone there back to where they died.
## Also draws the circles and the fades around it.

const TILT := 0.78
const REVIVE_TIME := 3.6

var world: ForestWorld
var reaper: Reaper
var _pending := 0.0      # the boss is down, the circle is about to appear
var _rev := {}           # player -> seconds inside the golden circle
var _black := {}         # player -> fade-in after arriving
var _gold := {}          # player -> fade-out after returning
var _arrive := {}        # player -> the purple ring on arrival
var _screen := Control.new()

func _ready() -> void:
	add_to_group("passages")
	z_index = -1            # the circles lie on the ground, around the feet
	var layer := ScreenLayer.make(self, 20)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.draw.connect(_draw_screen)
	layer.add_child(_screen)

## A player's death animation has ended.
func die(p: Node) -> void:
	if not Reaper.inside(p.global_position):   # web: dying there again keeps the first place
		p.state.death_at = [p.global_position.x, p.global_position.y]
	if world.story.reaper_dead:   # he escaped back to life and fell again: the Reaper returns
		world.story.reaper_dead = false
		world.story.reaper_twice = true
	p._respawn()
	p.inv = 1.0
	reaper.enter(p, 0.7)
	_black[p] = 1.6
	_arrive[p] = 1.8
	SaveManager.request(get_tree())

## A short fade from black, for arriving somewhere.
func fade_in(p: Node, seconds: float) -> void:
	_black[p] = seconds

func boss_down() -> void:
	_pending = 1.4

func reviving(p: Node) -> bool:
	return _rev.has(p)

func _revive(p: Node) -> void:
	var at: Array = p.state.death_at
	var to := Vector2(at[0], at[1]) if at.size() == 2 else Vector2(260, 1390.0 + sin(260.0 / 260.0) * 90.0)
	get_tree().call_group("arrows", "queue_free")
	get_tree().call_group("reaper_flames", "queue_free")
	get_tree().call_group("frost_reset", "reset")   # web: the snow foes start over
	p.state.hp = p.state.max_hp
	p.state.mana = Stats.max_mana(p.state)
	Afflictions.of(p).clear()
	p.scripted = false
	p.inv = 2.5
	p.facing = Vector2.DOWN
	p.global_position = to
	p.state.death_at = []
	world.camera_for(p)
	if not House.inside(to):
		get_tree().call_group("area_titles", "show_title", "frost" if Frostmore.inside(to) else "forest", 0.0)
	_gold[p] = 1.3
	SpellFx.burst(world.actors, to, [Color("ffe27a"), Color("fff3c4"), Color("f2c94c")], 30, 120.0, 20.0)
	SaveManager.request(get_tree())

func _physics_process(dt: float) -> void:
	for d in [_black, _gold, _arrive]:
		for p in d.keys():
			d[p] -= dt
			if d[p] <= 0.0 or not is_instance_valid(p):
				d.erase(p)
	if _pending > 0.0:
		_pending -= dt
		if _pending <= 0.0:
			for p in get_tree().get_nodes_in_group("players"):
				if p.state.hp > 0 and Reaper.inside(p.global_position):
					_rev[p] = 0.0
					p.scripted = true
					p.dash = 0.0
					p.atk = 0.0
					Snd.play("ward", p.global_position)
					Snd.play("lvl")
	for p in _rev.keys():
		_rev[p] += dt
		p.inv = maxf(p.inv, 1.0)
		p.request_move(Vector2.ZERO)
		if _rev[p] > 0.9 and randf() < dt * 45.0:
			SpellFx.burst(world.actors, p.global_position + Vector2((randf() - 0.5) * 64.0, (randf() - 0.5) * 24.0), [Color("ffe27a"), Color("fff3c4"), Color("f2c94c")], 1, 10.0, 6.0)
		if _rev[p] >= REVIVE_TIME:
			_rev.erase(p)
			_revive(p)

var _was := false

## Painted only while a ring or a fade is showing.
func _process(_dt: float) -> void:
	var on := not (_arrive.is_empty() and _rev.is_empty() and _gold.is_empty() and _black.is_empty())
	if not on:
		for p in get_tree().get_nodes_in_group("players"):
			if p.state.hp <= 0:
				on = true
	if on or _was:
		queue_redraw()
		_screen.queue_redraw()
	_was = on

func _ring(at: Vector2, r: float, col: Color, w: float, segs := 48) -> void:
	_batch.draw_set_transform(at, 0, Vector2(1, TILT * 0.62))
	_batch.draw_arc(Vector2.ZERO, r, 0, TAU, segs, col, w)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var tt := Time.get_ticks_msec() / 1000.0
	for p in get_tree().get_nodes_in_group("players"):
		var at: Vector2 = p.global_position
		if p.state.hp <= 0 and p.dead_t >= 1.0:   # web drawDeathRing
			var k := minf(1.0, (p.dead_t - 1.0) / 0.55)
			var e := k * k * (3.0 - 2.0 * k)
			var r := 40.0 * e
			_batch.draw_set_transform(at, 0, Vector2(1, TILT * 0.62))
			_batch.draw_circle(Vector2.ZERO, r + 16.0, Color(150 / 255.0, 90 / 255.0, 240 / 255.0, 0.16 * e))
			_ring(at, r, Color(30 / 255.0, 14 / 255.0, 48 / 255.0, 0.8 * e), 6.0)
			_ring(at, r, Color(196 / 255.0, 150 / 255.0, 1.0, 0.95 * e), 2.6)
			_ring(at, r * 0.7, Color(196 / 255.0, 150 / 255.0, 1.0, 0.95 * e), 1.6)
			_batch.draw_set_transform(at, 0, Vector2(1, TILT * 0.62))
			for i in 6:
				_batch.draw_circle(Vector2.from_angle(i / 6.0 * 6.283 - tt * 0.5) * r, 2.4, Color(226 / 255.0, 200 / 255.0, 1.0, 0.9 * e))
		if _arrive.has(p):
			var k: float = _arrive[p] / 1.8
			_ring(at, 40.0 * (0.6 + k * 0.4), Color(196 / 255.0, 150 / 255.0, 1.0, 0.9 * k), 2.6)
			_ring(at, 28.0 * (0.6 + k * 0.4), Color(196 / 255.0, 150 / 255.0, 1.0, 0.9 * k), 1.4)
		if _rev.has(p):   # web drawReviveRing
			var t: float = _rev[p]
			var k := minf(1.0, t / 0.8)
			var e := k * k * (3.0 - 2.0 * k)
			var r := 46.0 * e + maxf(0.0, t - 2.4) * 20.0
			var beam := clampf((t - 1.0) / 1.4, 0.0, 1.0)
			_batch.draw_set_transform(Vector2.ZERO)
			if r > 2.0:
				_batch.draw_polygon(PackedVector2Array([at + Vector2(-r * 0.75, -170), at + Vector2(r * 0.75, -170), at + Vector2(r * 0.75, 0), at + Vector2(-r * 0.75, 0)]),
					PackedColorArray([Color(1.0, 0.9, 0.55, 0), Color(1.0, 0.9, 0.55, 0), Color(1.0, 0.86, 0.47, 0.35 * beam), Color(1.0, 0.86, 0.47, 0.35 * beam)]))
			_batch.draw_set_transform(at, 0, Vector2(1, TILT * 0.62))
			_batch.draw_circle(Vector2.ZERO, r + 20.0, Color(1.0, 214 / 255.0, 90 / 255.0, 0.2 * e))
			_ring(at, r, Color(60 / 255.0, 40 / 255.0, 8 / 255.0, 0.8 * e), 6.0)
			_ring(at, r, Color(1.0, 226 / 255.0, 122 / 255.0, 0.95 * e), 2.6)
			_ring(at, r * 0.7, Color(1.0, 226 / 255.0, 122 / 255.0, 0.95 * e), 1.6)
			_batch.draw_set_transform(at, 0, Vector2(1, TILT * 0.62))
			for i in 6:
				var a := i / 6.0 * 6.283 + tt * 0.4
				_batch.draw_line(Vector2.from_angle(a) * r * 0.7, Vector2.from_angle(a + 2.094) * r * 0.7, Color(1.0, 236 / 255.0, 160 / 255.0, 0.75 * e), 1.4)
			for i in 8:
				_batch.draw_circle(Vector2.from_angle(i / 8.0 * 6.283 + tt * 0.6) * r, 2.6, Color(1.0, 246 / 255.0, 200 / 255.0, 0.95 * e))
	_batch.draw_set_transform(Vector2.ZERO)

## Web drawDeathFade, for this device's player.
func _draw_screen() -> void:
	var p := get_tree().get_first_node_in_group("players")
	if p == null:
		return
	var full := Rect2(Vector2.ZERO, _screen.size)
	if _rev.has(p) and _rev[p] > 2.6:
		_screen.draw_rect(full, Color(1.0, 246 / 255.0, 214 / 255.0, minf(1.0, (_rev[p] - 2.6) / 0.9)))
	if _gold.has(p):
		_screen.draw_rect(full, Color(1.0, 246 / 255.0, 214 / 255.0, minf(1.0, _gold[p] / 1.3)))
	if _black.has(p):
		_screen.draw_rect(full, Color(0, 0, 0, clampf(_black[p] / 1.2, 0.0, 1.0)))
	if p.state.hp <= 0 and p.dead_t >= 2.3:
		_screen.draw_rect(full, Color(0, 0, 0, minf(1.0, (p.dead_t - 2.3) / 1.1)))

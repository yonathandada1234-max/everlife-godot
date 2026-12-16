class_name GhostBurst
extends Node2D
## A dead ghost's last breath (web updGBurst, drawGBurst): frost chills, fire burns, support heals its kin.

const TILT := 0.78
const R := 75.0
const COLS := {"frost": Color8(159, 227, 255), "fire": Color8(255, 138, 60), "sup": Color8(168, 255, 176)}

var kind := "frost"
var _wait := 0.35
var _life := 0.0
var _done := false

func _ready() -> void:
	z_index = -3

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if not _done:
		_wait -= dt
		if _wait <= 0.0:
			_burst()
		queue_redraw()
		return
	_life -= dt
	if _life <= 0.0:
		queue_free()
	queue_redraw()

func _burst() -> void:
	_done = true
	_life = 0.45
	var col: Color = COLS[kind]
	SpellFx.burst(get_parent(), global_position + Vector2(0, -30), [col, col, Color("1a1022")], 22, 140.0, 20.0)
	ScreenFx.shake(3.0)
	if kind == "sup":
		Snd.play("ward", global_position)
		for o in get_tree().get_nodes_in_group("ghosts"):
			if o.hp > 0 and Vector2(o.global_position.x - global_position.x, (o.global_position.y - global_position.y) / TILT).length() < R + 45.0:
				o.hp = mini(o.max_hp, o.hp + 20)
				HitFx.forget(o)
		return
	Snd.play("icex" if kind == "frost" else "fimp", global_position)
	Allies.hurt_area(get_tree(), global_position, func(at): return Vector2(at.x - global_position.x, (at.y - global_position.y) / TILT).length() < R, 0.8 if kind == "frost" else 0.6)
	for p in get_tree().get_nodes_in_group("players"):
		var v := Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT)
		if p.state.hp > 0 and v.length() < R:
			var before: float = p.state.hp
			p.take_damage(v.normalized(), 26.0, 0.8 if kind == "frost" else 0.6)
			if p.state.hp < before:
				if kind == "frost":
					Afflictions.of(p).freeze_legs(2.6)
				else:
					Afflictions.of(p).ignite(3.0)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var c: Color = COLS[kind]
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
	if not _done:
		var p := 1.0 - _wait / 0.35
		_batch.draw_circle(Vector2.ZERO, R * p, Color(c, 0.12 + p * 0.25 + sin(t * 40.0) * 0.05))
		for i in 24:
			_batch.draw_arc(Vector2.ZERO, R, TAU * i / 24.0, TAU * (i + 0.55) / 24.0, 4, Color(c, 0.8), 2.0)
		return
	var p := 1.0 - _life / 0.45
	_batch.draw_circle(Vector2.ZERO, R * (0.5 + p * 0.6), Color(c, 0.35 * (1.0 - p)))
	_batch.draw_arc(Vector2.ZERO, R * (0.6 + p * 0.55), 0, TAU, 40, Color(c, 1.0 - p), 5.0 * (1.0 - p) + 1.0)

class_name SporeCloud
extends Node2D
## A poison cloud (web updClouds, drawCloud).

const TILT := 0.78

var powers: DruidPowers
var R := 80.0
var t := 6.0
var total := 6.0
var dps := 3.0
var vuln := 0.0
var vuln_summons := false
var follow := false     # Toxic Aura
var spawned := false    # left behind by a death (Pandemic)
var _xp := 0
var _seen := {}
var _ph := randf() * 6.0

func _ready() -> void:
	z_index = 1

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	t -= dt
	if t <= 0.0:
		powers.clouds.erase(self)
		queue_free()
		return
	if follow:
		if not powers.player.is_alive():
			t = 0.0
		global_position = powers.player.global_position
	for o in powers.foes():
		if AbilityWorld.dist(o.global_position, global_position) > R + (18.0 if o.is_big() else 6.0):
			continue
		var linger := DruidPowers.num("spore", "linger")
		var fresh := powers.poison(o, dps, linger)
		if not spawned:
			o.status.cloud_dps = maxf(o.status.cloud_dps, dps)
		if vuln > 0.0:   # Toxic Weakness holds inside the cloud, Parasitic Spores as long as the poison
			o.status.weaken(vuln, vuln_summons, linger if vuln_summons else 0.3)
		if fresh and not _seen.has(o) and _xp < 8:
			_seen[o] = true
			_xp += 2
			powers.caster.ability_xp(2)
	queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ts := Time.get_ticks_msec() / 1000.0
	var a := clampf(minf((total - t) / 0.4, t / 0.8), 0.0, 1.0)
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
	_batch.draw_circle(Vector2.ZERO, R, Color(120 / 255.0, 160 / 255.0, 70 / 255.0, 0.16 * a))
	for k in 24:
		var an := TAU * k / 24.0 + ts * 0.2
		_batch.draw_arc(Vector2.ZERO, R, an, an + 0.11, 4, Color(200 / 255.0, 235 / 255.0, 140 / 255.0, 0.55 * a), 2.0)
	_batch.draw_set_transform(Vector2.ZERO)
	for k in 9:
		var an := k * 0.7 + ts * (0.25 + (k % 3) * 0.07) + _ph
		var rr := R * (0.25 + 0.55 * ((k * 37) % 10) / 10.0)
		var p := Vector2(cos(an) * rr, sin(an) * rr * TILT - 14.0 - (k % 3) * 8.0 + sin(ts * 1.3 + k) * 3.0)
		var s := R * (0.22 + 0.08 * (k % 3))
		_batch.draw_set_transform(p, 0, Vector2(1, 0.68))
		var col := Color(150 / 255.0, 115 / 255.0, 190 / 255.0, 0.22 * a) if k % 3 == 2 else Color(160 / 255.0, 205 / 255.0, 95 / 255.0, 0.26 * a)
		_batch.draw_circle(Vector2.ZERO, s, col)
	_batch.draw_set_transform(Vector2.ZERO)
	for k in 10:
		var an := k * 2.4 + _ph
		var rr := R * ((k * 13) % 10) / 11.0
		var up := fmod(ts * 22.0 + k * 17, 46.0)
		_batch.draw_circle(Vector2(cos(an) * rr, sin(an) * rr * TILT - up), 1.6, Color(220 / 255.0, 250 / 255.0, 170 / 255.0, 0.85 * a))

class_name HitSplash
extends Node2D
## Small coloured splashes where a special blow lands (poison drops, ice shards), and a short tint on the foe
## (data/hit_fx.json). One node for the whole world with a fixed pool of particles: a hit only writes numbers
## into arrays made once, nothing is created or freed.

const TILT := 0.78
static var _me: HitSplash

var _pos := PackedVector2Array()
var _vel := PackedVector2Array()
var _z := PackedFloat32Array()      # height above the ground
var _vz := PackedFloat32Array()
var _life := PackedFloat32Array()   # seconds left (<= 0: free)
var _life0 := PackedFloat32Array()
var _size := PackedFloat32Array()
var _col := PackedColorArray()
var _next := 0
var _live := 0

static func data() -> Dictionary:
	return GameData.of("hit_fx")

func _ready() -> void:
	_me = self
	z_index = 45
	var n := Mobile.fewer(int(data()["max_particles"]))
	for a in [_pos, _vel]:
		a.resize(n)
	for a in [_z, _vz, _life, _life0, _size]:
		a.resize(n)
	_col.resize(n)

func _exit_tree() -> void:
	if _me == self:
		_me = null

## Central effect: a splash of `kind` on a foe (only hostile creatures; never props or friends).
static func hit(o: Node2D, kind: String) -> void:
	if _me == null or not is_instance_valid(o) or not o is EnemyBase:
		return
	var d: Dictionary = data()[kind]
	if o.has_method("tint"):
		o.tint(Color(d["tint"]), float(d["tint_time"]))
	if not ViewUtil.near_view(_me, o.global_position, 80.0):
		return
	var cols: Array = d["colors"]
	var n := _me._pos.size()
	for i in Mobile.fewer(int(d["count"])):
		var k := _me._next
		_me._next = (k + 1) % n
		var an := randf() * TAU
		var sp := float(d["speed"]) * (0.4 + randf() * 0.8)
		_me._pos[k] = o.global_position
		_me._vel[k] = Vector2(cos(an), sin(an) * TILT) * sp
		_me._z[k] = 22.0 + randf() * 10.0
		_me._vz[k] = float(d["lift"]) * (0.5 + randf() * 0.6)
		_me._life[k] = float(d["life"]) * (0.7 + randf() * 0.5)
		_me._life0[k] = _me._life[k]
		_me._size[k] = float(d["size"]) * (0.7 + randf() * 0.6)
		_me._col[k] = Color(cols[i % cols.size()])
	_me._live = n

func _process(dt: float) -> void:
	if _live <= 0:
		return
	var any := false
	for k in _pos.size():
		if _life[k] <= 0.0:
			continue
		_life[k] -= dt
		_pos[k] += _vel[k] * dt
		_vz[k] -= 600.0 * dt
		_z[k] = maxf(0.0, _z[k] + _vz[k] * dt)
		any = true
	if not any:
		_live = 0
	queue_redraw()

func _draw() -> void:
	var b := DrawBatch.new(self)
	for k in _pos.size():
		if _life[k] > 0.0:
			b.draw_circle(_pos[k] - Vector2(0, _z[k]), _size[k], Color(_col[k], clampf(_life[k] / _life0[k] * 1.6, 0.0, 1.0)))
	b.flush()

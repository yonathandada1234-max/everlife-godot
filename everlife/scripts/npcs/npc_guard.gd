class_name NpcGuard
extends Node2D
## A townsperson's part in a fight (world expansion; data/npcs.json), added as a child of the NPC. Foes may go for
## it; it flinches, is never hurt, and throws back hard blows at any foe that stays near. It never leaves its spot,
## and what it kills gives nobody loot or credit.

const TILT := 0.78
const INK := Color("2e2418")

static var all: Array[NpcGuard] = []

var present := Callable()   # is the NPC really here right now
var top := 80.0             # height of the "!" above the feet
var strikes := 0            # blows taken (never any harm)
var _angry := 0.0
var _cd := 0.0
var _flinch := 0.0
var _throw := 0.0
var _at := Vector2.ZERO     # where the thrown blow landed (local)

static func add(host: Node2D, height: float, here := Callable()) -> void:
	var g := NpcGuard.new()
	g.top = height
	g.present = here
	host.add_child(g)

static func num(key: String) -> float:
	return float(GameData.of("npcs")["guard"][key])

static func _d(a: Vector2, b: Vector2) -> float:
	return Vector2(a.x - b.x, (a.y - b.y) / TILT).length()

func _enter_tree() -> void:
	all.append(self)

func _exit_tree() -> void:
	all.erase(self)

func here() -> bool:
	return is_visible_in_tree() and (not present.is_valid() or present.call())

## The townsperson a foe at `from` would rather go for than `other` (may be null), or null.
static func pick(from: Vector2, other: Node2D) -> NpcGuard:
	var best: NpcGuard = null
	var near := num("detect")
	if other:
		near = minf(near, _d(from, other.global_position))
	for g in all:
		var d := _d(from, g.global_position)
		if d < near and g.here():
			near = d
			best = g
	return best

## A foe's blow or arrow arrives.
func struck() -> void:
	strikes += 1
	_angry = num("angry")
	_flinch = 0.35
	SpellFx.burst(get_parent().get_parent(), global_position, [Color.WHITE, Color("f6d35c")], 6, 80.0, top * 0.5)
	queue_redraw()

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if _flinch > 0.0 or _throw > 0.0:
		_flinch -= dt
		_throw -= dt
		queue_redraw()
	if _angry <= 0.0:
		return
	_angry -= dt
	_cd -= dt
	if _cd > 0.0 or not here():
		return
	var foe := _foe()
	if foe == null:
		return
	_cd = num("cooldown")
	_throw = 0.18
	_at = to_local(foe.global_position) + Vector2(0, -24)
	var dmg := int(num("damage"))
	var was_angry: float = foe.ag
	if foe.hp <= dmg:
		foe.no_loot = true
	foe.magic_hit(dmg, AbilityWorld.toward(global_position, foe.global_position), 110.0, null)
	foe.ag = was_angry   # being hit by a townsperson does not turn it on a far-off player
	queue_redraw()

## Only ordinary hostile foes: no bosses, no animals, not the bandit.
func _foe() -> EnemyBase:
	var best: EnemyBase = null
	var near := num("reach")
	for e in get_tree().get_nodes_in_group("enemies"):
		if not (e is EnemyBase) or e.hp <= 0 or e.status.under or not e.visible or e.is_boss() or e.is_in_group("bandit"):
			continue
		var d := _d(global_position, e.global_position)
		if d < near:
			near = d
			best = e
	return best

func _draw() -> void:
	if _flinch > 0.0:
		var p := Vector2(0, -top - sin(_flinch * 18.0) * 3.0)
		draw_line(p + Vector2(0, -16), p + Vector2(0, -5), INK, 7.0)
		draw_line(p + Vector2(0, -15), p + Vector2(0, -6), Color("f6d35c"), 3.5)
		draw_circle(p + Vector2(0, 2), 3.5, INK)
		draw_circle(p + Vector2(0, 2), 2.0, Color("f6d35c"))
	if _throw > 0.0:
		var from := Vector2(0, -top * 0.55)
		draw_line(from.lerp(_at, 0.35), _at, INK, 7.0)
		draw_line(from.lerp(_at, 0.35), _at, Color("ffe9a8"), 3.5)
		draw_circle(_at, 9.0, Color(1.0, 0.95, 0.75, 0.8))

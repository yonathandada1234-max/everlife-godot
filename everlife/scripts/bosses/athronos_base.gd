class_name AthronosBase
extends EnemyBase
## What the Reaper boss is made of: his numbers, state and the small helpers every move uses.
## (Split from athronos.gd; the moves are in athronos_attacks.gd, the fight in athronos.gd.)

const PURPLE := [Color("b07cff"), Color("e3cbff"), Color("7c4fd6")]

var story: StoryState
var z := 0.0              # height above the ground
var on := false           # awake and fighting
var st_t := 0.0
var bcd := 5.0            # until he may take a ghost
var fcd := 0.0            # until he may fly again
var ncd := 2.5            # until a round-two move
var aim := Vector2.ZERO   # the marked spot (web lx, ly)
var reach_len := 300.0    # thrust length
var lance := 0.0
var struck := false
var shots := 0
var last := ""
var prey: Node2D          # the ghost he is taking
var prey_at := Vector2.ZERO
var orb := Vector2.INF
var orb_from := Vector2.ZERO
var tip := Vector2.INF    # where the trident's head is (set by the drawing)
var speak := -1.0         # seconds since he began speaking
var die_t := 0.0
var from := Vector2.ZERO
var from_z := 0.0
var fx: AthronosFx
var _drawn := 0           # when the drawing was last rebuilt (msec)

static func n(key: String) -> float:
	return float(EnemyData.of("athronos")[key])

static func ruin() -> Vector2:
	var r: Dictionary = ReaperLayout.data()["ruin"]
	return Vector2(Reaper.X0 + r["x"], r["y"])

static func ledge() -> float:
	return ReaperLayout.data()["ruin"]["ht"]

func seat() -> Vector2:
	return ruin() - Vector2(0, ReaperLayout.data()["ruin"]["d"] / 2.0)

func twice() -> bool:
	return story.reaper_twice

## Damage of every blow of his grows by 15% the second time.
func might() -> float:
	return n("twice_mult") if twice() else 1.0

# ---- helpers ----
func _fly(v: Vector2) -> void:
	if Reaper.walk(global_position + Vector2(v.x, 0), true):
		global_position.x += v.x
	if Reaper.walk(global_position + Vector2(0, v.y), true):
		global_position.y += v.y

func _go(state: String, seconds: float) -> void:
	st = state
	st_t = seconds

func purple(at: Vector2, count: int, lift: float) -> void:
	SpellFx.burst(get_parent(), at + Vector2(0, -lift), PURPLE, count, 90.0, 8.0)

func _say(name: String) -> void:
	Snd.cue("athronos", 1 if name == "rk02" else 0)

## A blow that lands on every player for whom `inside` answers true (web allT).
func _blow(inside: Callable, knock: float, mult: float, burn: float, fixed_dir := Vector2.ZERO) -> bool:
	var landed := false
	for p in get_tree().get_nodes_in_group("players"):
		var v := Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT)
		if p.state.hp <= 0 or not inside.call(v):
			continue
		landed = true
		var before: float = p.state.hp
		p.take_damage(fixed_dir if fixed_dir != Vector2.ZERO else v.normalized(), knock, mult * might())
		if p.state.hp < before and burn > 0.0:
			var a := Afflictions.of(p)
			a.burn_hit = n("twice_burn") if twice() else 6.0
			a.ignite(burn)
	Allies.hurt_area(get_tree(), global_position, func(at): return inside.call(Vector2(at.x - global_position.x, (at.y - global_position.y) / TILT)), mult * might() * 0.9)
	return landed


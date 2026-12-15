class_name YetiWarlordBase
extends EnemyBase
## What the Yeti Warlord is made of: his state and the small helpers his moves use.
## (Split from yeti_warlord.gd; the moves are in yeti_warlord_attacks.gd, the fight in yeti_warlord.gd.)

const HOME_LINE := "Because of you, I missed my chance to find that key!"

var world: ForestWorld
var on := false
var say_t := 0.0
var z := 0.0
var vz := 0.0
var k := 0
var h := false       # this swing has landed
var h_out := false   # the hammer has struck going out / coming back
var h_back := false
var last := ""
var length := 0.0    # how far the hammer has flown
var land := Vector2.ZERO
var from := Vector2.ZERO
var stand := false   # the giant is already gone: he waits instead of dropping
var _fell := false   # the death has been dealt with

static func stats() -> Dictionary:
	return EnemyData.of("yeti_warlord")

func _snow(n: int, speed: float) -> void:
	SpellFx.burst(get_parent(), global_position, Stranger.SNOW, n, speed, 20.0)


func _move(u: Vector2, speed: float, dt: float) -> void:
	slide(Vector2(u.x, u.y * TILT) * speed * dt)

## Which blow next.
func _players() -> Array:
	return get_tree().get_nodes_in_group("players").filter(func(p): return p.is_alive())

func _to(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(a.x - b.x, (a.y - b.y) / TILT)

func _around(r: float, knock: float, mult: float) -> void:
	for p in _players():
		var v := _to(p.global_position, global_position)
		if v.length() < r:
			p.take_damage(v.normalized(), knock, mult)
	Allies.hurt_area(get_tree(), global_position, func(at): return _to(at, global_position).length() < r, mult * 0.9)


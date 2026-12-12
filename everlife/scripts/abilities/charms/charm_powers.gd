class_name CharmPowers
extends Node
## The charms that are items, worn in an active slot (web ABX, useAbility): Tide Charm and Hart Charm.

const TILT := 0.78
## cost in health, running time, cooldown. hold_cd: the cooldown waits until the effect is over.
const CHARMS := {
	"tide": {"cost": 15, "dur": 3.5, "cd": 14.0, "hold_cd": false, "col": Color(196 / 255.0, 232 / 255.0, 242 / 255.0, 0.95), "ring": Color("4aa9d0")},
	"hart": {"cost": 0, "dur": 14.0, "cd": 30.0, "hold_cd": true, "col": Color(238 / 255.0, 214 / 255.0, 170 / 255.0, 0.95), "ring": Color("d9954a")},
	"frostc": {"cost": 0, "dur": 0.0, "cd": 30.0, "hold_cd": false, "col": Color(196 / 255.0, 232 / 255.0, 242 / 255.0, 0.95), "ring": Color("4aa9d0")},
}

var caster: AbilityCaster

static func is_charm(id: String) -> bool:
	return CHARMS.has(id)

func cast(id: String, target: Dictionary = {}) -> bool:
	var c: Dictionary = CHARMS[id]
	var s: Dictionary = caster.info(id)
	var p := caster.player
	if s["cd"] > 0.0 or s["t"] > 0.0:
		return false
	var cost: int = c["cost"]
	if cost > 0 and p.state.hp <= cost + 1:
		s["nope"] = 0.35
		return false
	if cost > 0:
		p.state.hp -= cost
		FloatText.spawn(p.get_parent(), p.global_position, 64.0, "-%d" % cost, Color("8fd3e8"), 1.0)
	caster.start_timer(id, c["dur"])
	s["cd"] = c["cd"]
	if id == "frostc":
		FrostCast.cast(p, target.get("dir", p.facing))
	elif id == "tide":
		_tide(p, c["dur"])
	else:
		_hart(p, c["dur"])
	return true

## Web: a water shield nothing can pierce, a splash around you and a puddle.
func _tide(p: Player, dur: float) -> void:
	Snd.play("splash", p.global_position)
	p.inv = maxf(p.inv, dur)
	var shield := Aegis.new()
	shield.dur = dur
	shield.left = dur
	p.add_child(shield)
	var w := caster.world()
	SpellFx.burst(w, p.global_position, [Color("bfe9f6"), Color("7fc8e6"), Color("e8f8fb")], 18, 140.0, 30.0)
	SpellFx.ring(w, p.global_position, 115.0, 0.45, Color("7fc8e6"))
	Puddle.make(w, p.global_position, 115.0)
	var dmg := int(roundf(8.0 * (1.0 + Stats.av(p.state, "mag") * 0.02)))
	for o in AbilityWorld.foes(get_tree()) + get_tree().get_nodes_in_group("animals"):
		var boss: bool = o.is_in_group("bosses")
		if boss and not o.bar_on():
			continue
		var v := Vector2(o.global_position.x - p.global_position.x, (o.global_position.y - p.global_position.y) / TILT)
		if v.length() < 115.0 + (25.0 if boss else 0.0):
			o.magic_hit(dmg, v.normalized(), 380.0, p)

## Web callDeer(): two deer for 14 seconds.
func _hart(p: Player, dur: float) -> void:
	Snd.play("rustle", p.global_position)
	for n in get_tree().get_nodes_in_group("ally_deer"):
		if n.owner_player == p:
			n.queue_free()
	for k in 2:
		var deer := AllyDeer.new()
		deer.owner_player = p
		deer.side = -1.0 if k else 1.0
		deer.life = dur
		var at := p.global_position + Vector2(deer.side * 110.0, 40.0 + (-10.0 if k else 0.0))
		if AbilityWorld.blocked(p, at):
			at = p.global_position + Vector2(deer.side * 44.0, 20.0)
		deer.position = at
		deer.fs = -deer.side
		caster.world().add_child(deer)
		SpellFx.burst(caster.world(), at, SpellFx.LEAVES, 14)

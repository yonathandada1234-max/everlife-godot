class_name WarlordWatch
extends Node
## Brings the Yeti Warlord once the giant has dropped his key (web ybTick), and gives back his loot after
## a load if it was left behind.

var world: ForestWorld
var giant: Giant
var _wait := 0.0
var _boss: YetiWarlord

func _ready() -> void:
	add_to_group("frost_reset")

func reset() -> void:
	_wait = 0.0
	_boss = null
	_restore.call_deferred()

func _restore() -> void:
	if not world.story.yeti_boss_dead:
		return
	var at := Frostmore.place("giant")
	for q in [["yhammer", Vector2(10, 90)], ["frostc", Vector2(46, 96)]]:
		var id: String = q[0]
		var have := get_tree().get_nodes_in_group("players").any(func(p): return p.state.bag.has(id) or id in p.state.bag.gear.values())
		if not have and not get_tree().get_nodes_in_group("drops").any(func(d): return d.id == id):
			DropItem.spawn(world.actors, at + q[1], id)

func _physics_process(dt: float) -> void:
	if world.story.yeti_boss_dead or is_instance_valid(_boss) or not (giant.key_out() or world.story.giant_gone):
		return
	if not get_tree().get_nodes_in_group("players").any(func(p): return p.is_alive() and Frostmore.inside(p.global_position)):
		return
	_wait += dt
	var walking := giant.st == "walk" and not world.story.giant_gone
	if _wait < (0.9 if walking else 0.2):
		return
	_wait = 0.0
	var at := Frostmore.place("giant") + Vector2(0 if walking else 10, 110 if walking else 80)
	for i in 50:
		if Frostmore.walk(at):
			break
		at = Frostmore.place("giant") + Vector2(randf_range(-150, 150), randf_range(60, 200))
	_boss = YetiWarlord.new()
	_boss.world = world
	_boss.stand = not walking
	_boss.position = at
	world.actors.add_child(_boss)

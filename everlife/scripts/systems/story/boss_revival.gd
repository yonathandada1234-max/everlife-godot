class_name BossRevival
extends Node
## Editor Mode only (web bossrev.js): every boss comes back to life 6 game hours after it dies, once no player
## is near its place. Nothing of this is saved. NEW BOSSES: add one entry to _bosses().

const DELAY := 360.0     # game minutes
const AWAY := 900.0
const TILT := 0.78

var world: ForestWorld
var _died := {}          # name -> world clock when it was first seen dead

static func land(p: Vector2) -> String:
	if Cave.inside(p):
		return "cave"
	if House.inside(p):
		return "house"
	if Tomb.inside(p):
		return "tomb"
	return WorldRenewal.area(p)

## [name, land, home or null, dead?, bring back]
func _bosses() -> Array:
	var s := world.story
	return [
		["Bone King", "forest", BoneKing.HOME, s.bone_done, _king],
		["Bandit", "forest", world.bandit.home, world.bandit.hp <= 0, _bandit],
		["Wizard", "cave", null, s.wizard_done, _wizard],
		["Yeti Warlord", "frost", Frostmore.place("giant"), s.yeti_boss_dead, _warlord],
		["Athronos", "reaper", _athronos().seat() if _athronos() else null, s.reaper_dead, _reaper],
	]

func _physics_process(_dt: float) -> void:
	if not GameFlow.editor:
		return
	for b in _bosses():
		var name: String = b[0]
		if not b[3]:
			_died.erase(name)
			continue
		if not _died.has(name):
			_died[name] = world.story.clock
			continue
		if world.story.clock - _died[name] < DELAY or not _away(b[1], b[2]):
			continue
		_died.erase(name)
		b[4].call()
		var hud := get_tree().get_first_node_in_group("hud")
		if hud:
			hud.toast("Editor: %s has risen again." % name)

func _away(where: String, home: Variant) -> bool:
	return get_tree().get_nodes_in_group("players").all(func(p):
		if land(p.global_position) != where:
			return true
		return home != null and Vector2(p.global_position.x - home.x, (p.global_position.y - home.y) / TILT).length() > AWAY)

func _athronos() -> Athronos:
	var r := get_tree().get_first_node_in_group("reapers")
	return r.boss if r else null

func _king() -> void:
	world.story.bone_done = false
	var k := world.king
	k.hp = k.max_hp
	k.on = false
	k.on_player_respawn()

func _bandit() -> void:
	var b := world.bandit as Bandit
	b.hp = b.max_hp
	b.global_position = b.home
	b.sit = 1.0
	b.st = "idle"
	b.cd = 1.0
	b.fl = 0.0
	b.kx = 0.0
	b.ky = 0.0
	b.hostile = false
	b.talked = false

func _wizard() -> void:
	world.story.wizard_done = false
	get_tree().call_group("caves", "reset")

func _warlord() -> void:
	world.story.yeti_boss_dead = false
	for y in get_tree().get_nodes_in_group("bosses"):
		if y is YetiWarlord:
			y.queue_free()
	for w in get_tree().get_nodes_in_group("frost_reset"):
		if w is WarlordWatch:
			w.reset()

func _reaper() -> void:
	world.story.reaper_dead = false
	_athronos().reset()

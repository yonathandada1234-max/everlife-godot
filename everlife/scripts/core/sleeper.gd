class_name Sleeper
extends Node
## Performance: whatever is far from every player stops running until someone comes near again. Only things
## with nothing to count while unseen are put to sleep (a hurt or dead creature, a rolling stone or a growing
## plant keeps going). Only processing is switched off, so bodies stay solid where they are.

const FAR := 1400.0
const PER_FRAME := 40

var _list: Array[Node2D] = []
var _asleep := {}   # node -> what it was doing: 1 = process, 2 = physics process
var _at := 0

func _ready() -> void:
	get_tree().node_added.connect(_note)
	_scan(get_tree().root)

func _scan(n: Node) -> void:
	_note(n)
	for c in n.get_children():
		_scan(c)

func _note(n: Node) -> void:
	if n is ReaperProp or n is CaveProp or n is TombProp or n is Furniture or n is PushStone or n is Plant or n is Animal or n is DropItem or n is LostSoul or n is EnemyBase:
		_list.append(n)

func _idle(n: Node2D) -> bool:
	if n is EnemyBase:
		return n.hp >= n.max_hp and n.ag <= 0.0 and not n.is_boss() and not n.is_in_group("bandit") and not n is Shade
	if n is Animal:
		return n.hp > 0
	if n is PushStone:
		return n.t >= 1.0 and n.shake <= 0.0
	if n is Plant:
		return n.ripe
	if n is LostSoul:
		return n.alive
	return true

func _process(_dt: float) -> void:
	var players := get_tree().get_nodes_in_group("players")
	for i in mini(PER_FRAME, _list.size()):
		if _list.is_empty():
			return
		_at = (_at + 1) % _list.size()
		var n := _list[_at]
		if not is_instance_valid(n):
			_list.remove_at(_at)
			continue
		if not n.is_node_ready():
			continue
		var near := players.is_empty()
		for p in players:
			if n.global_position.distance_squared_to(p.global_position) < FAR * FAR:
				near = true
		if near or not _idle(n):
			_wake(n)
		elif not _asleep.has(n):
			_asleep[n] = int(n.is_processing()) + 2 * int(n.is_physics_processing())
			n.set_process(false)
			n.set_physics_process(false)

func _wake(n: Node2D) -> void:
	if not _asleep.has(n):
		return
	var was: int = _asleep[n]
	_asleep.erase(n)
	n.set_process(was & 1 != 0)
	n.set_physics_process(was & 2 != 0)

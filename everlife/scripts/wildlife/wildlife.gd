class_name Wildlife
extends Node
## Keeps animals in the forest (web initLife: 6 rabbits, 4 deer; AQ: a new one a while after one dies).

var world: ForestWorld
var _queue: Array = []   # [deer, clock time to return]
var _frames := 0

func _physics_process(_dt: float) -> void:
	_frames += 1
	if _frames < 3:   # the physics space has to know the trees first
		return
	if _frames == 3:
		for i in 6:
			_spawn(false, 380.0)
		for i in 4:
			_spawn(true, 380.0)
	for i in range(_queue.size() - 1, -1, -1):
		if world.story.clock >= _queue[i][1]:
			if _spawn(_queue[i][0], 700.0):
				_queue.remove_at(i)
			else:
				_queue[i][1] = world.story.clock + 15.0

func gone(deer: bool) -> void:
	_queue.append([deer, world.story.clock + 120.0 + randf() * 120.0])

func _spawn(deer: bool, min_player: float) -> bool:
	var at: Variant = world.life.free_spot(min_player)
	if at == null:
		return false
	var a := Animal.new()
	a.deer = deer
	a.buck = deer and randf() < 0.5
	a.world = world
	a.wildlife = self
	a.position = at
	world.actors.add_child(a)
	return true

class_name SaveManager
extends Node
## Loads the game when the world opens and saves it: every 4 seconds, when the app is hidden or closed,
## and at the moments the web game saves (web save(), setInterval(save, 4000), visibilitychange).
## A world opened directly from the editor (no menu) neither loads nor saves.

const EVERY := 4.0

var world: ForestWorld
var active := false
var _t := 0.0

## Ask for a save from anywhere (bag closed, something picked up, a door used ...).
static func request(tree: SceneTree) -> void:
	if tree:
		for s in tree.get_nodes_in_group("savers"):
			s.save.call_deferred()

func _ready() -> void:
	add_to_group("savers")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_begin.call_deferred()

func _begin() -> void:
	if not world.is_built:   # the far regions come first (see ForestWorld._build_later)
		await world.built
	var mode := GameFlow.start_mode
	if mode == "":
		_ready_to_play()
		return
	var editor := GameFlow.editor
	if mode == "continue":
		var d := SaveStore.read(editor)
		if d.is_empty() and editor:   # web Editor · Continue: the editor save, else a copy of the real one
			d = SaveStore.read(false)
		if not d.is_empty():
			_load(d)
	else:
		SaveStore.clear(editor)
	active = true
	GameFlow.start_mode = "continue"   # a reload of the world from here on continues
	save()
	_ready_to_play()

func _ready_to_play() -> void:
	world.build_progress = 1.0
	world.loaded = true
	get_tree().paused = false

func _load(d: Dictionary) -> void:
	var players := get_tree().get_nodes_in_group("players")
	for i in mini(players.size(), d["players"].size()):
		PlayerSave.apply(d["players"][i], players[i])
		players[i].inv = 1.0
		players[i].get_node("Camera2D").reset_smoothing.call_deferred()
	WorldSave.apply(d["world"], world)
	for p in players:
		world.camera_for(p)
	get_tree().call_group("frost_reset", "reset")
	get_tree().call_group("reapers", "reset")   # the boss as the loaded story says (dead or waiting)

func save() -> void:
	if not active or not is_inside_tree():
		return
	var players := get_tree().get_nodes_in_group("players")
	if players.is_empty():
		return
	SaveStore.write({"v": 1, "players": players.map(func(p): return PlayerSave.write(p)), "world": WorldSave.write(world)}, GameFlow.editor)

func _process(dt: float) -> void:
	_t += dt
	if _t >= EVERY:
		_t = 0.0
		save()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_GO_BACK_REQUEST]:
		save()

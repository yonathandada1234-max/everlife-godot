class_name House
extends Node2D
## The house: its door in the forest, the key that opens it, and the room inside (web checkHouse, enterHome,
## leaveHome, hWalk, updHome, homeCam). The room stands far to the east of the map, like in the web game.

const TILT := 0.78
const X0 := 90000.0
const W := 640.0
const H := 470.0
const DOOR := Vector2(X0 + 320.0, H)
const TABLE := Vector2(X0 + 455.0, 250.0)
const BOOK := Vector2(X0 + 205.0, 330.0)
const HEARTH := Vector2(X0 + 320.0, 100.0)
const CHEST := Vector2(X0 + 118.0, 150.0)
const ENCHANT := Vector2(X0 + 540.0, 388.0)

var world: ForestWorld
var door_at := Vector2.ZERO        # web HSE
var _locked_out := {}              # player -> true until they step away from the door (web HSE.cd)
var _book: Furniture

func _ready() -> void:
	add_to_group("houses")
	door_at = Vector2(world.d["HSE"]["x"], world.d["HSE"]["y"])
	var cabin := Cabin.new()
	cabin.position = door_at
	world.actors.add_child(cabin)
	# web inHS(x, y, 12): the cabin blocks walking, and (value 8) stops arrows
	_wall(Rect2(door_at.x - 102, door_at.y - 74, 204, 90), 9)
	var ward := Ward.new()
	ward.door_at = door_at
	add_child(ward)
	_build_room()

func _build_room() -> void:
	var shell := RoomShell.new()
	shell.z_index = -30
	add_child(shell)
	var front := RoomShell.new()
	front.front = true
	front.z_index = 5
	add_child(front)
	for piece in [["hearth", HEARTH], ["table", TABLE], ["chest", CHEST], ["enchant", ENCHANT], ["book", BOOK]]:
		var f := Furniture.new()
		f.kind = piece[0]
		f.position = piece[1]
		world.actors.add_child(f)
		if f.kind == "book":
			_book = f
	var table := EnchantSpot.new()
	table.position = ENCHANT
	add_child(table)
	var chest := ChestSpot.new()
	chest.position = CHEST
	add_child(chest)
	var furnishing := HomeFurnishing.new()
	furnishing.world = world
	add_child(furnishing)
	var crystal := CrystalSpot.new()
	crystal.position = TABLE
	add_child(crystal)
	# web hWalk(): the walls, the furniture, and the gap of the doorway
	var r := 12.0
	_wall(Rect2(X0 - 100, -200, 100 + 44 + r, H + 400))
	_wall(Rect2(X0 + W - 44 - r, -200, 44 + r + 100, H + 400))
	_wall(Rect2(X0, -200, W, 200 + 104))
	_wall(Rect2(X0, H - 30, DOOR.x - 30 - X0, 100))
	_wall(Rect2(DOOR.x + 30, H - 30, X0 + W - DOOR.x - 30, 100))
	_wall(Rect2(DOOR.x - 30, H - 12, 60, 100))
	_wall(Rect2(HEARTH.x - 98, 80, 196, HEARTH.y + 28 - 80))
	_wall(Rect2(TABLE.x - 73, TABLE.y - 48, 146, 61))
	_wall(Rect2(CHEST.x - 47, CHEST.y - 34, 94, 47))
	_wall(Rect2(ENCHANT.x - 61, ENCHANT.y - 38, 122, 51))

func _wall(rect: Rect2, layer := 1) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = layer
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	cs.shape = shape
	cs.position = rect.get_center()
	body.add_child(cs)
	add_child(body)

static func inside(p: Vector2) -> bool:
	return p.x > X0 - 500.0

func _physics_process(_dt: float) -> void:
	_book.visible = get_tree().get_nodes_in_group("players").any(func(p): return not p.state.bag.books.has("hearth"))
	for p in get_tree().get_nodes_in_group("players"):
		if not p.is_alive():
			continue
		var at: Vector2 = p.global_position
		if inside(at):
			if at.y > H - 38.0 and absf(at.x - DOOR.x) < 32.0:
				_leave(p)
			elif not p.state.bag.books.has("hearth") and Vector2(at.x - BOOK.x, (at.y - BOOK.y) / TILT).length() < 32.0:
				p.state.bag.books["hearth"] = true
				Snd.play("pick")
				ItemActions.toast(p, "You found a book: Hearthcraft")
			continue
		var d := Vector2(at.x - door_at.x, (at.y - (door_at.y + 16.0)) / TILT).length()
		if _locked_out.has(p):
			if d > 62.0:
				_locked_out.erase(p)
		elif d < 24.0:
			_locked_out[p] = true
			if p.state.bag.has("hkey"):
				_enter(p)
			else:
				ItemActions.toast(p, "The door is locked.")
				Snd.play("crk", p.global_position)

func _enter(p: Node) -> void:
	if not world.story.cabin_opened:
		world.story.cabin_opened = true
		SaveManager.request(get_tree())
	_move(p, Vector2(DOOR.x, H - 62.0), Vector2.UP)
	world.camera_room(p)

func _leave(p: Node) -> void:
	_locked_out[p] = true
	_move(p, door_at + Vector2(0, 52), Vector2.DOWN)
	world.camera_outside(p)

func _move(p: Node, to: Vector2, facing: Vector2) -> void:
	p.global_position = to
	p.facing = facing
	p.dash = 0.0
	p.atk = 0.0
	for a in get_tree().get_nodes_in_group("arrows"):
		a.queue_free()
	var cam: Camera2D = p.get_node("Camera2D")
	cam.reset_smoothing.call_deferred()
	SaveManager.request(get_tree())
	for h in get_tree().get_nodes_in_group("hud"):
		if h.player == p:
			h.fade()

## Web homeCam(): the room is centred when the view is wider or taller than it.
static func camera_limits(view: Vector2) -> Rect2:
	var r := Rect2(X0 - 10.0, -90.0, W + 20.0, H + 130.0)
	if r.size.x < view.x:
		r = r.grow_individual((view.x - r.size.x) / 2.0, 0, (view.x - r.size.x) / 2.0, 0)
	if r.size.y < view.y:
		r = r.grow_individual(0, (view.y - r.size.y) / 2.0, 0, (view.y - r.size.y) / 2.0)
	return r

class_name ForestWorldBase
extends Node2D
## What the first world is made of: its constants, state and the few helpers the build needs.
## (Split from forest_world.gd; the staged build is in forest_world_builder.gd, the rules in forest_world.gd.)

const TILT := 0.78
const RHW := 55.0   # river half width
const BW := 36.0    # bridge half length
const SKELETON := preload("res://scenes/skeleton.tscn")
const ARCHER := preload("res://scenes/archer.tscn")
const BANDIT := preload("res://scenes/bandit.tscn")

var d: Dictionary
var RXC: float
var BY: float
var WW: float
var WH: float
var gate_x: float
var cv := Vector2(330, 520)       # web CV (the cave)
var lake := Vector2.ZERO          # web AR
var wind := Wind.new()
var ws: float:                    # web WS: wind strength
	get:
		return wind.strength
var bandit: Node              # web BN
var story := StoryState.new()
var king: BoneKing
var life: ForestLife
var rock_moved := false           # web ROCK.moved
var stones: Array = []

@onready var actors: Node2D = $Actors

## Web mTick: the forest has its theme; inside the house it is quiet.
func river_x(y: float) -> float:
	return RXC + sin(y / 170.0) * 28.0

## The far regions are built on the following frames, while the game waits paused behind the loading
## screen (one long frozen frame becomes several short ones). The save is loaded once they all exist.
signal built
var is_built := false
var loaded := false            # set by SaveManager once the save is in: the game can start
var build_progress := 0.0      # 0..1, for the loading screen
var build_status := "Building Lostgreen..."
var _pending: Array = []       # [node, child index it would have had, status text]
## One pushable stone, from its entry in forest_world.json ("push").
func add_stone(s: Dictionary) -> PushStone:
	var q := PushStone.new()
	q.position = Vector2(s["x"], s["y"])
	q.big = s["big"]
	q.r = s["r"]
	q.req = s["req"]
	q.ang = s["ang"]
	q.world = self
	actors.add_child(q)
	stones.append(q)
	return q
var _trees: Array = []

class_name ForestObject
extends Node2D
## A tree / bush from the first world: a swaying ForestBody child (which also carries the shadow).
## Sway = port of drawObj0(): rotate((sin(ts/650 + x*.013)*(.008+.03*WS) + WS*.02) * (bush ? .6 : 1)),
## plus the hit-shake (o.sh) when the player punches it: rotate(sin(ts/35)*.07*sh), sh falls by .03 per frame.

const INK := Color("2e2418")
var kind := "pine"
var data: Dictionary = {}
var sh := 0.0
var body: ForestBody
var collider: CollisionShape2D   # null for bushes (they do not block)
var awake := false               # woken by a Druid: the creature has it
var regrow_at := 0.0
var _grown := ""              # what it was before it burnt

func _ready() -> void:
	add_to_group("trees")
	body = ForestBody.new()
	body.kind = kind
	body.data = data
	body.shadow = true
	add_child(body)

func set_awake(on: bool) -> void:
	awake = on
	visible = not on
	if collider:
		collider.set_deferred("disabled", on)

## Burnt down: no more trunk in the way, no crown.
func set_charred() -> void:
	_grown = kind
	kind = "char"
	if collider:
		collider.set_deferred("disabled", true)
	queue_redraw()

## A burnt stump grows back into the tree it was.
func regrow() -> void:
	if kind != "char":
		return
	kind = _grown
	body.visible = true
	if collider:
		collider.set_deferred("disabled", false)
	var fire: Node = get_meta("fire")
	remove_meta("fire")
	remove_from_group("burnt_trees")
	fire.queue_free()
	queue_redraw()

func hit_shake() -> void:
	sh = 1.0

## Called by the world once per frame for trees near the screen only.
func sway(ws: float, ts: float, dt: float) -> void:
	var r := (sin(ts / 650.0 + position.x * 0.013) * (0.008 + 0.03 * ws) + ws * 0.02) * (0.6 if kind == "bush" else 1.0)
	if sh > 0.0:
		r += sin(ts / 35.0) * 0.07 * sh
		sh = maxf(0.0, sh - 0.03 * dt * 60.0)
	body.rotation = r

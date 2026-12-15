class_name WaterRules
extends RefCounted
## How water stops a player (web player update): the lake pushes you straight back out to LR+12,
## the river pushes you back to the bank you came from (riverPush), except on the bridge.

const TILT := 0.78
const RHW := 55.0   # river half width
const BW := 36.0    # bridge half length

var w: ForestWorld

func _init(world: ForestWorld) -> void:
	w = world

## p needs global_position and river_side (web o.rs: which bank it was last on).
func apply(p: Node2D) -> void:
	var pos := p.global_position
	# river
	var c := w.river_x(pos.y)
	var d := pos.x - c
	var lim := RHW + 14.0
	if absf(d) < lim:
		if absf(pos.y - w.BY) < BW - 4.0:
			pos.y = clampf(pos.y, w.BY - BW + 10.0, w.BY + BW - 10.0)
		else:
			pos.x = c + p.river_side * lim
	else:
		p.river_side = 1.0 if d > 0.0 else -1.0
	# lake
	var lr: float = w.d["LR"]
	var dx := pos.x - w.lake.x
	var dy := (pos.y - w.lake.y) / TILT
	var l := sqrt(dx * dx + dy * dy)
	if l < lr + 12.0 and l > 0.0:
		pos = Vector2(w.lake.x + dx / l * (lr + 12.0), w.lake.y + dy / l * (lr + 12.0) * TILT)
	p.global_position = pos

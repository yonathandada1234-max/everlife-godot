class_name HomeFurnishing
extends Node
## What the players put in the house: keeps the Bed node in step with the saved state, and places it
## from the bag (web placeBed, hWalk).

const X0 := House.X0

var world: ForestWorld
var _bed: Bed

func _ready() -> void:
	add_to_group("furnishing")

func _physics_process(_dt: float) -> void:
	var at: Array = world.story.bed
	if at.size() == 2 and not is_instance_valid(_bed):
		_bed = Bed.new()
		_bed.story = world.story
		_bed.position = Vector2(at[0], at[1])
		world.actors.add_child(_bed)

## Open floor of the room (the web hWalk with no margin).
static func _walk(p: Vector2) -> bool:
	if p.x < X0 + 44 or p.x > X0 + House.W - 44 or p.y < 104 or p.y > House.H - 30:
		return false
	for r in [Rect2(House.HEARTH.x - 93, 80, 186, House.HEARTH.y + 23 - 80),
			Rect2(House.TABLE.x - 68, House.TABLE.y - 44, 136, 52),
			Rect2(House.CHEST.x - 42, House.CHEST.y - 30, 84, 38),
			Rect2(House.ENCHANT.x - 56, House.ENCHANT.y - 34, 112, 42)]:
		if r.has_point(p):
			return false
	return true

## Puts the bed down near the player. Returns false (with a message) if it can't go there.
func place_bed(p: Node) -> bool:
	if not House.inside(p.global_position) or Tomb.inside(p.global_position) or Cave.inside(p.global_position):
		ItemActions.toast(p, "This belongs inside a home.")
		return false
	if world.story.bed.size() == 2:
		ItemActions.toast(p, "There is already a bed here.")
		return false
	var me: Vector2 = p.global_position
	var f: Vector2 = p.facing
	for o in [Vector2(f.x * 80, f.y * 70 + 30), Vector2(90, 30), Vector2(-90, 30), Vector2(0, -50), Vector2(0, 110), Vector2(120, -20), Vector2(-120, -20)]:
		var at: Vector2 = me + o
		var ok := true
		for s in [[-44, -60], [44, -60], [-44, 6], [44, 6], [0, -27], [-44, -27], [44, -27], [0, 6], [0, -60]]:
			if not _walk(at + Vector2(s[0], s[1])):
				ok = false
				break
		if not ok or (absf(at.x - House.DOOR.x) < 80.0 and at.y > House.H - 120.0):
			continue
		if absf(me.x - at.x) < 58.0 and me.y > at.y - 74.0 and me.y < at.y + 20.0:
			continue
		world.story.bed = [roundf(at.x), roundf(at.y)]
		Snd.play("rock", at)
		return true
	ItemActions.toast(p, "There is no room for it here.")
	return false

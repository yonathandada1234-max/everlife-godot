class_name StoryState
extends Resource
## The forest's story flags (web Q, FS.tom ...). Shared by everyone in the world; saved with it.

@export var quest := 0          # web Q.state: 0 none, 1 Tom asked for help, 2 thanked
@export var tom_met := false    # web Q.met
@export var tom_stone := false  # web FS.tom: Mewen's Stone was handed over (the stone itself arrives with the Feid Stones)
@export var bone_done := false  # web B.done: the Bone King is dead
@export var crown_taken := false

const KEYS := ["quest", "tom_met", "tom_stone", "bone_done", "crown_taken"]

func to_dict() -> Dictionary:
	var d := {}
	for k in KEYS:
		d[k] = get(k)
	return d

func from_dict(d: Dictionary) -> void:
	for k in KEYS:
		if d.has(k):
			set(k, int(d[k]) if get(k) is int else d[k])

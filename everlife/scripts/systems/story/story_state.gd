class_name StoryState
extends Resource
## The forest's story flags (web Q, FS.tom ...). Shared by everyone in the world; saved with it.

@export var quest := 0          # web Q.state: 0 none, 1 Tom asked for help, 2 thanked
@export var tom_met := false    # web Q.met
@export var tom_stone := false  # web FS.tom: Mewen's Stone was handed over (the stone itself arrives with the Feid Stones)
@export var bone_done := false  # web B.done: the Bone King is dead
@export var crown_taken := false
@export var clock := 480.0          # web WT: game minutes
@export var renew_period := -1      # web RNW.p: the half day the land was last renewed
@export var deer_state := 0         # web DQ.st: 0 not asked, 1 looking, 2 told the truth, 3 lied
@export var deer_seen := false      # web DQ.seen: you have seen the body
@export var deer_sit := 0.0         # grieving until this clock time
@export var deer_sorry := false     # web DQ.back
@export var deer_asked_again := false
@export var deer_compass := false   # web DQ.cmp: the compass was offered
@export var shop_day := 0
@export var shop_berry := 3
@export var shop_rope := 3
@export var map_got := false        # web MAPQ
@export var map_seen := false
@export var mermaid_done := false   # web MM.st >= 3
@export var bed: Array = []   # [x, y] of the bed in the house (web HOMEF.bed)
@export var gate_fire := true    # web GATE.fire, GATE.open, TOMB.done
@export var gate_open := false
@export var tomb_done := false
@export var wizard_done := false   # web WZ.done
@export var stranger_met := false  # web ST.met: the hooded stranger of Frostmore
@export var giant_gone := false    # web GI.gone
@export var yeti_boss_dead := false  # web YB.dead
@export var granny_st := 0      # web GR.st: 0 not asked, 1 looking, 2 Mitzi home, 3 gone
@export var life_found := false # web FS.life
@export var reaper_dead := false   # web RKDEAD
@export var reaper_twice := false  # web RK2: beaten once, and the player died again
# world expansion (not in the web game)
@export var journal: Array = []     # see Journal
@export var cabin_opened := false
@export var frost_hint := false     # the bear sent you to Frostmore
@export var hat_given := false
@export var weather: Dictionary = {}    # see Weather
@export var well_full := false
@export var merchant: Dictionary = {}   # the night merchant's visit and what is left of it (see MerchantData)

const KEYS := ["quest", "tom_met", "tom_stone", "bone_done", "crown_taken",
	"clock", "deer_state", "deer_seen", "deer_sit", "deer_sorry", "deer_asked_again", "deer_compass",
	"shop_day", "shop_berry", "shop_rope", "map_got", "map_seen", "mermaid_done", "bed", "gate_fire", "gate_open", "tomb_done", "wizard_done", "reaper_dead", "reaper_twice", "stranger_met", "giant_gone", "yeti_boss_dead", "granny_st", "life_found", "renew_period", "journal", "cabin_opened", "frost_hint", "hat_given", "merchant", "weather", "well_full"]

func to_dict() -> Dictionary:
	var d := {}
	for k in KEYS:
		d[k] = get(k)
	return d

func from_dict(d: Dictionary) -> void:
	for k in KEYS:
		if d.has(k):
			set(k, int(d[k]) if get(k) is int else d[k])

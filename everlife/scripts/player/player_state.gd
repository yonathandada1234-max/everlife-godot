class_name PlayerState
extends Resource
## Game state for ONE player (kept out of scene nodes so it can sync over the network later).
## Values copied from reference_web: P={... hp:140 ...}, ATTR, LV, XP, PTS, CLS.

@export var back_at: Array = []    # web FPOS: where this player stood before travelling to Frostmore
@export var death_at: Array = []   # web DLOC: where this player fell (Reaper's Gate sends them back)
@export var hp: float = 140.0
@export var max_hp: float = 140.0
@export var attr: Dictionary = {"str": 0, "dex": 0, "hp": 0, "agi": 0, "cun": 0, "int": 0, "mag": 0}  # web ATTR
@export var level: int = 1    # web LV ("Feid Level")
@export var xp: int = 0       # web XP
@export var points: int = 0   # web PTS (attribute points)
@export var classes: ClassState = ClassState.new()
@export var mana: float = 100.0
var steal_acc := 0.0   # web FS.acc: lifesteal waiting to add up to a point
@export var stones := {}   # Feid Stones: id -> {"r": rank, "w": weapon or ""} (see FeidStones)
@export var rested_until: float = 0.0   # world clock (web RESTED): food heals 10% more until then
@export var bag: Inventory = Inventory.new()   # items, equipment, Luz (web OWN, GEAR, CONS ...)

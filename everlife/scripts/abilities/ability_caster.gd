class_name AbilityCaster
extends Node
## Abilities of ONE player: mana, casting rules, running timers, ability XP, aiming (web clsCast, clsUpd, energy.js).
## The effects of each path live in their own node (DruidPowers, FeidPowers).

const FLASH := 0.7

var player: Player
var druid := DruidPowers.new()
var feid := FeidPowers.new()
var charms := CharmPowers.new()   # item charms (Tide, Hart)
var run: Dictionary = {}      # ability id -> {t, dur, nope}
var flash := 0.0              # mana bar blink when there is not enough
var xp_pool := 60.0
var aim := {"on": false, "slot": 0, "id": "", "dir": Vector2.RIGHT, "len": 0.0, "moved": false, "pos": Vector2.ZERO, "target": null}
var _path_msg_ms := 0

func _ready() -> void:
	player = get_parent() as Player
	druid.caster = self
	add_child(druid)
	feid.caster = self
	add_child(feid)
	charms.caster = self
	add_child(charms)
	xp_pool = float(GameData.of("classes")["ability_xp_pool"])
	player.state.mana = Stats.max_mana(player.state)

func state() -> PlayerState:
	return player.state

## Where effects are added: next to the player, so everything is y-sorted together.
func world() -> Node2D:
	return player.get_parent() as Node2D

func info(id: String) -> Dictionary:
	if not run.has(id):
		run[id] = {"t": 0.0, "dur": 0.0, "nope": 0.0, "cd": 0.0}
	return run[id]

func slot_ability(slot: int) -> String:
	var key := "active2" if slot == 1 else "active"
	var id: String = state().classes.slots[key]
	if id == "":   # an item charm may sit in the same slot
		var item: Variant = state().bag.gear.get(key)
		if item != null and CharmPowers.is_charm(item):
			id = item
	return id

# ---- mana ----
func cost(id: String) -> int:
	return AbilityText.mana_cost(state(), id)

func has_mana(n: float) -> bool:
	return state().mana >= n - 0.000001

func spend(n: float) -> void:
	state().mana = maxf(0.0, state().mana - n)

func gain(n: float) -> void:
	state().mana = minf(Stats.max_mana(state()), state().mana + n)

func fail() -> void:
	flash = FLASH

## Web abXP(): class XP from using abilities, limited by a pool that refills slowly.
func ability_xp(n: float) -> void:
	var c := state().classes.current
	var g := minf(n, xp_pool)
	if c == "" or g < 1.0:
		return
	xp_pool -= g
	ClassRules.class_xp(player, c, g)

# ---- casting ----
func toast(s: String) -> void:
	var h := get_tree().get_first_node_in_group("hud")
	if h:
		h.toast(s)

func can_use() -> bool:
	return player.is_alive() and not DialogBox.is_open

## Web pathMsg(): the ability belongs to a path the player is not walking.
func _wrong_path(id: String) -> bool:
	var c: String = ClassRules.ability(id)["cls"]
	if state().classes.current == c:
		return false
	info(id)["nope"] = 0.35
	if Time.get_ticks_msec() - _path_msg_ms > 1500:
		_path_msg_ms = Time.get_ticks_msec()
		toast("Walk the %s path to use this" % ClassRules.class_def(c)["n"])
	return true

## True if a press may start: not running, right path, learned, enough mana.
func ready_check(id: String) -> bool:
	var s := info(id)
	if CharmPowers.is_charm(id):
		if s["cd"] > 0.0:
			s["nope"] = 0.35
		return s["cd"] <= 0.0 and not Afflictions.is_frozen(player)
	if s["cd"] > 0.0 or s["t"] > 0.0 or _wrong_path(id):
		return false
	if not ClassRules.learned(state().classes, id):
		s["nope"] = 0.35
		return false
	if id != "f_tk" and not has_mana(cost(id)):
		s["nope"] = 0.35
		fail()
		return false
	return true

## Central action: cast the ability in a slot. target: {} (plain press), {"pos":..}, {"node":..} or {"dir":..}.
func request_cast(slot: int, target: Dictionary = {}) -> bool:
	var id := slot_ability(slot)
	if id == "" or not can_use():
		return false
	return cast(id, target)

func cast(id: String, target: Dictionary = {}) -> bool:
	if CharmPowers.is_charm(id):
		return charms.cast(id, target)
	if not ready_check(id):
		return false
	var ok := druid.cast(id, target) if id.begins_with("d_") else feid.cast(id, target)
	if not ok:
		info(id)["nope"] = 0.35
		var msg: String = GameData.of("abilities")["no_target"].get(id, "")
		if msg != "":
			toast(msg)
		return false
	if id != "f_tk" and id != "f_shield":
		spend(cost(id))
	if id != "f_tk":   # Telekinesis counts when it really lifts or throws
		feid.passives.on_cast()
	player.atk = 0.0
	return true

func start_timer(id: String, secs: float) -> void:
	var s := info(id)
	s["t"] = secs
	s["dur"] = secs

# ---- aiming: hold the button, drag to move the sight, release to cast ----
func aim_range(id: String) -> float:
	if id == "f_tk":
		return feid.reach()
	if id == "f_push":
		return feid.push_range()
	var r := float(GameData.of("abilities")["aim"][id]["R"])
	if id == "d_root":
		r *= 1.0 + AbilityTree.bonus(state().classes, id, "range")
	return r

func aim_start(slot: int) -> void:
	var id := slot_ability(slot)
	if id == "" or not can_use():
		return
	if not GameData.of("abilities")["aim"].has(id):
		cast(id)
		return
	if not ready_check(id):
		return
	aim.merge({"on": true, "slot": slot, "id": id, "dir": player.facing, "len": 0.0, "moved": false, "target": null}, true)
	aim_update()
	if GameData.of("abilities")["aim"][id]["k"] == "hold":   # the shield goes up at once
		if not cast(id):
			aim["on"] = false

func aim_drag(drag: Vector2) -> void:
	if not aim["on"]:
		return
	if drag.length() > 14.0:
		aim["moved"] = true
		aim["dir"] = drag.normalized()
		aim["len"] = drag.length()
	else:
		aim["len"] = 0.0
	aim_update()

func aim_update() -> void:
	var id: String = aim["id"]
	var R := aim_range(id)
	var d: float = R * minf(1.0, aim["len"] / 70.0)
	var dir: Vector2 = aim["dir"]
	aim["pos"] = player.global_position + Vector2(dir.x * d, dir.y * d * AbilityWorld.TILT)
	var kind: String = GameData.of("abilities")["aim"][id]["k"]
	aim["target"] = feid.pick(aim["pos"], R) if kind == "tk" else druid.aim_target(kind, aim["pos"], R)

func aim_end() -> void:
	if not aim["on"]:
		return
	aim["on"] = false
	var id: String = aim["id"]
	if GameData.of("abilities")["aim"][id]["k"] == "hold":
		feid.shield.lower()
		return
	if not can_use():
		return
	if not aim["moved"]:
		cast(id)
		return
	aim_update()
	var kind: String = GameData.of("abilities")["aim"][id]["k"]
	if kind == "pt":
		if id == "d_bloom" and AbilityWorld.blocked(player, aim["pos"], true):
			info(id)["nope"] = 0.35
			return
		cast(id, {"pos": aim["pos"]})
	elif kind == "dir":
		cast(id, {"dir": aim["dir"]})
	elif aim["target"] == null:
		info(id)["nope"] = 0.35
	else:
		cast(id, {"node": aim["target"]})

# ---- hooks ----
## Web hurt(): the Feid Shield first, then the Druid's clsHurt. true = the blow is fully taken by someone else,
## otherwise the share that gets through.
func on_hurt(dir: Vector2, n: float) -> Variant:
	var through := feid.shield.block(dir, maxf(1.0, n * 20.0 - state().bag.armor()))
	if through <= 0.0:
		player.inv = maxf(player.inv, 0.25)
		return true
	through *= feid.passives.ward_take(maxf(1.0, n * through * 20.0 - state().bag.armor()))   # Soul Protection
	if through <= 0.0:
		player.inv = maxf(player.inv, 0.25)
		return true
	through *= 1.0 - feid.hole_guard()   # Moving Void's ring
	var share: Variant = druid.on_hurt(n * through)
	if share is bool:
		return true
	return through * float(share)

func on_kill(enemy: Node, by_player: bool) -> void:
	druid.on_kill(enemy)
	FeidKills.on_kill(feid, enemy, by_player)

## One weapon attack that struck something (once per attack, not per enemy).
func on_weapon_attack(first: Node, dmg: float) -> void:
	feid.passives.on_weapon_hit(first, dmg)

func _physics_process(dt: float) -> void:
	var C := GameData.of("classes")
	xp_pool = minf(float(C["ability_xp_pool"]), xp_pool + float(C["ability_xp_regen"]) * dt)
	var mx := float(Stats.max_mana(state()))
	if player.is_alive():
		state().mana = minf(mx, state().mana + Stats.mana_regen(state()) * dt)
	state().mana = minf(state().mana, mx)
	flash -= dt
	for id in run:
		var s: Dictionary = run[id]
		s["nope"] -= dt
		if not (CharmPowers.is_charm(id) and CharmPowers.CHARMS[id]["hold_cd"] and s["t"] > 0.0):
			s["cd"] -= dt
		if s["t"] > 0.0:
			s["t"] -= dt
			if s["t"] <= 0.0:
				s["t"] = 0.0
				if id == "d_thorn":
					druid.thorn_end()

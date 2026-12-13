class_name Stats
extends RefCounted
## Numbers derived from a PlayerState. Web: AV, HPMAX, MSPD, ASPD, wDmg, need, feMax, feRegen.

## AV(k) = ATTR[k] * 99 / AMAX
static func av(s: PlayerState, key: String) -> float:
	var d := GameData.of("progression")
	var v := float(s.attr.get(key, 0)) * float(d["av_scale"]) / float(d["attr_max"])
	return v * FeidStones.str_mult(s) if key == "str" else v   # Mewen's Stone

static func max_hp(s: PlayerState) -> float:
	return 140.0 + av(s, "hp") * 12.0

static func move_mult(s: PlayerState) -> float:
	return 1.0 + av(s, "agi") * 0.004

static func attack_speed_mult(s: PlayerState) -> float:
	return 1.0 + av(s, "agi") * 0.005

## Melee damage: round(weapon damage + AV(str)*2)
static func melee_damage(s: PlayerState, weapon_dmg: float) -> int:
	return int(roundf(weapon_dmg + av(s, "str") * 2.0))

## Web wDmg(): the equipped weapon plus twice Strength (Magic weapons: twice Magic).
static func weapon_damage(s: PlayerState) -> float:
	var w := ItemData.weapon(s.bag.weapon_id())
	return float(w["dmg"]) + av(s, "mag" if String(w.get("tag", "")).begins_with("Magic") else "str") * 2.0

## Web need(L): XP needed to go from level L to L+1.
static func level_need(level: int) -> int:
	var n: Dictionary = GameData.of("progression")["level_need"]
	return int(roundf(float(n["base"]) * pow(float(n["growth"]), level - 1) / 10.0) * 10)

## Big numbers made short for the screen: 9500, 12.3K, 4.5M, 1.2B, 264T.
static func short_number(n: float) -> String:
	if n < 10000.0:
		return str(int(n))
	var units := ["K", "M", "B", "T"]
	var i := 0
	n /= 1000.0
	while n >= 999.95 and i < units.size() - 1:
		n /= 1000.0
		i += 1
	return ("%.1f" % n).trim_suffix(".0") + units[i] if n < 100.0 else str(int(n)) + units[i]

static func max_mana(s: PlayerState) -> int:
	return int(roundf(100.0 + av(s, "mag") * 2.0202))

static func mana_regen(s: PlayerState) -> float:
	return 3.0 + av(s, "mag") * 0.040404

class_name Progression
extends RefCounted
## Central actions for level-ups and attribute points (web gainXP, setAttr, the "+" buttons, enemy kill rewards).

## Web gainXP(): XP is multiplied by 1.4; each level gives 1 attribute point.
static func gain_xp(player: Node, amount: float) -> void:
	var s: PlayerState = player.state
	var n := int(roundf(amount * float(GameData.of("progression")["xp_mult"])))
	s.xp += n
	FloatText.spawn(player.get_parent(), player.global_position, 84.0, "+%d XP" % n, Color("f2c94c"), 1.3)
	var up := false
	while s.xp >= Stats.level_need(s.level):
		s.xp -= Stats.level_need(s.level)
		s.level += 1
		s.points += 1
		up = true
	if up:
		_toast(player, "Feid Level up! Feid Level %d" % s.level)

## The "+" button on the attribute screen. Returns true if a point was spent.
static func spend_point(player: Node, key: String) -> bool:
	var s: PlayerState = player.state
	if s.points <= 0 or int(s.attr[key]) >= int(GameData.of("progression")["attr_max"]):
		return false
	s.points -= 1
	var hp0 := Stats.max_hp(s)
	s.attr[key] = int(s.attr[key]) + 1
	s.max_hp = Stats.max_hp(s)
	if key == "hp":   # web: P.hp = clamp(P.hp + new max - old max, 1, max)
		s.hp = clampf(s.hp + s.max_hp - hp0, 1.0, s.max_hp)
	return true

## An enemy was killed by this player: Feid XP (o.xp, else bandit 60, else 10) and class XP.
static func on_kill(player: Node, enemy: Node) -> void:
	var xp: float = enemy.xp_value()
	ClassRules.kill_xp(player, xp)
	gain_xp(player, xp)

static func _toast(player: Node, s: String) -> void:
	var h := player.get_tree().get_first_node_in_group("hud")
	if h:
		h.toast(s)

class_name UpgradeTree
extends RefCounted
## The three tiers of upgrades of one ability (web .abtree).

static func build(s: ClassScreen) -> VBoxContainer:
	var U := s.u()
	var id := s.ability_id
	var A := ClassRules.ability(id)
	var tier_need: Array = GameData.of("classes")["tier_need"]
	var out := CrystalUI.column(int(U * 1.6))
	for t in [1, 2, 3]:
		var nodes: Array = AbilityTree.nodes(id).filter(func(q): return int(q["t"]) == t)
		if nodes.is_empty():
			continue
		var row := CrystalUI.row(int(U * 1.6))
		out.add_child(row)
		var tl := CrystalUI.column(2)
		tl.custom_minimum_size.x = U * 14
		tl.add_child(CrystalUI.centered(CrystalUI.label(["", "I", "II", "III"][t], U * 4.2)))
		var need := int(tier_need[t - 1])
		var note := "%d points in this ability" % need if need > 0 else "First upgrades"
		tl.add_child(CrystalUI.centered(CrystalUI.label(note, U * 2.5, Color(CrystalUI.TEXT, 0.7), false, true)))
		row.add_child(tl)
		var grid := GridContainer.new()
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", int(U * 1.4))
		grid.add_theme_constant_override("v_separation", int(U * 1.4))
		row.add_child(grid)
		for q in nodes:
			grid.add_child(_node(s, id, q))
	return out

static func _node(s: ClassScreen, id: String, q: Dictionary) -> PanelContainer:
	var U := s.u()
	var cs: ClassState = s.state().classes
	var st := ClassRules.node_state(cs, id, q)
	var panel := PanelContainer.new()
	var bg := Color(70 / 255.0, 110 / 255.0, 55 / 255.0, 0.7) if st == "own" else Color(40 / 255.0, 32 / 255.0, 66 / 255.0, 0.8)
	panel.add_theme_stylebox_override("panel", CrystalUI.box(bg, CrystalUI.GREEN if st in ["own", "part"] else Color(CrystalUI.GOLD, 0.45), 2, 12, 3))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if st in ["lock", "nolearn"]:
		panel.modulate.a = 0.55
	var v := CrystalUI.column(2)
	panel.add_child(v)
	var head := CrystalUI.row()
	head.add_child(CrystalUI.label(q["n"], U * 3.6, CrystalUI.TEXT, false, true))
	head.add_child(CrystalUI.pips(ClassRules.rank(cs, id, q["id"]), int(q["max"]), U))
	v.add_child(head)
	v.add_child(CrystalUI.label(q["d"], U * 3.0, Color(CrystalUI.TEXT, 0.9), false, true))
	if q.has("ex"):
		v.add_child(CrystalUI.label("Choose one path", U * 2.5, CrystalUI.LILAC))
	if q.has("req"):
		var names: Array = q["req"].map(func(x): return AbilityTree.nodes(id).filter(func(z): return z["id"] == x)[0]["n"])
		v.add_child(CrystalUI.label("Needs " + " or ".join(names), U * 2.5, CrystalUI.LILAC, false, true))
	var status: String = {"own": "Mastered", "ex": "Other path chosen", "nolearn": "Learn the ability first", "lock": "Locked"}.get(st, "")
	if status != "":
		v.add_child(CrystalUI.label(status, U * 2.8, Color(CrystalUI.TEXT, 0.7)))
	else:
		v.add_child(CrystalUI.button("Upgrade · 1 point", U * 3.4, func() -> void:
			if ClassRules.buy(s.player, id, q["id"]):
				Snd.play("pick")
				s.render(), false, not ClassRules.can_buy(cs, id, q)))
	return panel

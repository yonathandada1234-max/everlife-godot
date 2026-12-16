class_name UpgradeTree
extends RefCounted
## The tiers of upgrades of one ability (web .abtree): foundation, enhancement, and with a specialization tree
## the three specializations (pick one) and the chosen one's mastery.

static func build(s: ClassScreen) -> VBoxContainer:
	var U := s.u()
	var id := s.ability_id
	var A := ClassRules.ability(id)
	var tier_need: Array = GameData.of("classes")["tier_need"]
	var out := CrystalUI.column(int(U * 1.6))
	for t in [1, 2, 3, 4]:
		var nodes: Array = AbilityTree.nodes(id).filter(func(q): return int(q["t"]) == t)
		if nodes.is_empty():
			continue
		var specialized: bool = nodes[0].get("ex", "") == "spec" or nodes[0].has("spec")
		if t == 4:   # only the chosen specialization's mastery is shown
			nodes = nodes.filter(func(q): return ClassRules.rank(s.state().classes, id, q["spec"]) > 0)
		var row := CrystalUI.row(int(U * 1.6))
		out.add_child(row)
		var tl := CrystalUI.column(2)
		tl.custom_minimum_size.x = U * 14
		tl.add_child(CrystalUI.centered(CrystalUI.label(["", "I", "II", "III", "IV"][t], U * 4.2)))
		var need := int(tier_need[t - 1])
		var note := "%d points in this ability" % need if need > 0 else "First upgrades"
		if t == 3 and specialized:
			note = "Specialization · choose one\n" + note
		elif t == 4:
			note = "Mastery"
		tl.add_child(CrystalUI.centered(CrystalUI.label(note, U * 2.5, Color(CrystalUI.TEXT, 0.7), false, true)))
		row.add_child(tl)
		var grid := GridContainer.new()
		grid.columns = 1 if t == 4 else 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", int(U * 1.4))
		grid.add_theme_constant_override("v_separation", int(U * 1.4))
		row.add_child(grid)
		for q in nodes:
			grid.add_child(_node(s, id, q))
		if t == 4 and nodes.is_empty():
			grid.add_child(CrystalUI.label("Choose a specialization to open its mastery.", U * 3.0, Color(CrystalUI.TEXT, 0.7), false, true))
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
	if q.get("ex", "") == "spec":
		head.add_child(CrystalUI.image("spec_%s_%s" % [id, q["id"]], U * 7))
	head.add_child(CrystalUI.label(q["n"], U * 3.6, CrystalUI.TEXT, false, true))
	head.add_child(CrystalUI.pips(ClassRules.rank(cs, id, q["id"]), int(q["max"]), U))
	v.add_child(head)
	if q.has("ranks"):
		var have := ClassRules.rank(cs, id, q["id"])
		for i in q["ranks"].size():
			var line := "%s  %s%s" % [["I", "II", "III"][i], q["ranks"][i], "  ✓" if i < have else ""]
			v.add_child(CrystalUI.label(line, U * 3.0, CrystalUI.GREEN if i < have else Color(CrystalUI.TEXT, 0.9 if i == have else 0.55), false, true))
	else:
		v.add_child(CrystalUI.label(q["d"], U * 3.0, Color(CrystalUI.TEXT, 0.9), false, true))
	if q.has("ex") and q["ex"] != "spec":
		v.add_child(CrystalUI.label("Choose one path", U * 2.5, CrystalUI.LILAC))
	if q.has("req") and not q.has("spec"):
		var names: Array = q["req"].map(func(x): return AbilityTree.nodes(id).filter(func(z): return z["id"] == x)[0]["n"])
		v.add_child(CrystalUI.label("Needs " + " or ".join(names), U * 2.5, CrystalUI.LILAC, false, true))
	var status: String = {"own": "Mastered", "ex": "Other path chosen", "nolearn": "Learn the ability first", "lock": "Locked"}.get(st, "")
	if status != "":
		v.add_child(CrystalUI.label(status, U * 2.8, Color(CrystalUI.TEXT, 0.7)))
	else:
		if AbilityTree.file_of(id).size() > 0:
			v.add_child(CrystalUI.label("After: " + AbilityText.after(s.state(), id, q["id"]), U * 2.6, CrystalUI.LILAC, false, true))
		v.add_child(CrystalUI.button("Choose · 1 point" if q.get("ex", "") == "spec" else "Upgrade · 1 point", U * 3.4, func() -> void:
			if ClassRules.buy(s.player, id, q["id"]):
				Snd.play("pick")
				s.render(), false, not ClassRules.can_buy(cs, id, q)))
	return panel

class_name ClassView
extends RefCounted
## One class: level, XP, points, "Walk this path", editor tools, and its active / passive abilities (web 'cls').

static func build(s: ClassScreen, body: VBoxContainer) -> void:
	var U := s.u()
	var split := CrystalUI.row(int(U * 3))
	body.add_child(split)
	var left := _card(s)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.9
	split.add_child(left)
	var right := CrystalUI.column(int(U))
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 2.4
	split.add_child(right)
	var all: Dictionary = GameData.of("abilities")["abilities"]
	for ty in ["active", "passive"]:
		right.add_child(CrystalUI.label("Active Abilities" if ty == "active" else "Passive Abilities", U * 6, Color("f6e7b8"), true))
		var grid := GridContainer.new()
		grid.columns = 5
		grid.add_theme_constant_override("h_separation", int(U * 1.6))
		grid.add_theme_constant_override("v_separation", int(U * 1.6))
		right.add_child(grid)
		for id in all:
			if all[id]["cls"] == s.class_id and all[id]["ty"] == ty:
				grid.add_child(_tile(s, id))
	right.add_child(CrystalUI.label("Tap an ability to learn it and spend points on its upgrades. You can equip 2 active and 2 passive abilities.", U * 3.0, Color(CrystalUI.TEXT, 0.65), false, true))

static func _card(s: ClassScreen) -> PanelContainer:
	var U := s.u()
	var cs: ClassState = s.state().classes
	var c := ClassRules.class_def(s.class_id)
	var d := cs.of_class(s.class_id)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", CrystalUI.box(Color(0.08, 0.06, 0.14, 0.45), Color(CrystalUI.GOLD, 0.4), 2, 16, 4))
	var l := CrystalUI.column(int(U))
	panel.add_child(l)
	l.add_child(_emblem(s, d["lv"]))
	l.add_child(CrystalUI.centered(CrystalUI.label(c["n"].to_upper(), U * (6.0 if c["n"].length() > 7 else 8.0), Color("d7f5b0"), true)))
	l.add_child(CrystalUI.centered(CrystalUI.label(c["sub"], U * 3.2, Color(CrystalUI.TEXT, 0.75), false, true)))
	var max_lv: bool = d["lv"] >= int(GameData.of("classes")["level"]["max"])
	var need := ClassRules.need(d["lv"])
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.0
	bar.value = 1.0 if max_lv else minf(1.0, float(d["xp"]) / need)
	bar.custom_minimum_size = Vector2(0, U * 2)
	bar.add_theme_stylebox_override("background", CrystalUI.box(Color("2b2440"), CrystalUI.INK, 1, 8, 8, 0))
	bar.add_theme_stylebox_override("fill", CrystalUI.box(Color("8fc95a"), CrystalUI.INK, 1, 8, 8, 0))
	l.add_child(bar)
	l.add_child(CrystalUI.centered(CrystalUI.label("MAX" if max_lv else "%d / %d XP" % [d["xp"], need], U * 3.1)))
	l.add_child(CrystalUI.centered(CrystalUI.label("Upgrade points: %d" % d["pts"], U * 3.5, Color(CrystalUI.TEXT, 1.0 if d["pts"] > 0 else 0.75))))
	if cs.current == s.class_id:
		l.add_child(CrystalUI.centered(CrystalUI.label("Your path", U * 3.2, CrystalUI.GREEN)))
	else:
		l.add_child(CrystalUI.button("Walk this path", U * 3.4, func() -> void:
			ClassRules.walk_path(s.player, s.class_id)
			s.render()))
	if ClassRules.spent_points(cs, s.class_id) > 0:
		var note := CrystalUI.label("", U * 2.8, Color("ffb3a0"), false, true)
		var armed := [false]   # a second tap confirms
		var btn := CrystalUI.button("Reset points · %d Luz" % ClassRules.respec_fee(), U * 3.0, func() -> void: pass)
		btn.pressed.connect(func() -> void:
			if not armed[0]:
				armed[0] = true
				btn.text = "Tap again to reset"
				return
			var why := ClassRules.respec(s.player, s.class_id)
			if why == "":
				s.render()
			else:
				armed[0] = false
				btn.text = "Reset points · %d Luz" % ClassRules.respec_fee()
				note.text = why)
		l.add_child(btn)
		l.add_child(CrystalUI.centered(note))
	if GameFlow.editor:
		EditorClassTools.build(s, l)
	return panel

## The class emblem with the round level badge on its left (web .lvb).
static func _emblem(s: ClassScreen, lv: int) -> Control:
	var U := s.u()
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, U * 22)
	var img := CrystalUI.image("emblem_" + s.class_id, U * 22)
	holder.add_child(img)
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", CrystalUI.box(Color("6fae46"), CrystalUI.INK, 3, 100, 100, 0))
	badge.custom_minimum_size = Vector2(U * 15, U * 15)
	var v := CrystalUI.column(-int(U))
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(CrystalUI.centered(CrystalUI.label("Level", U * 2.6, CrystalUI.INK)))
	v.add_child(CrystalUI.centered(CrystalUI.label(str(lv), U * 6, CrystalUI.INK, true)))
	badge.add_child(v)
	holder.add_child(badge)
	return holder

static func _tile(s: ClassScreen, id: String) -> ClickCard:
	var U := s.u()
	var cs: ClassState = s.state().classes
	var A := ClassRules.ability(id)
	var learned := ClassRules.learned(cs, id)
	var worn := cs.slots.values().has(id)
	var avail: bool = AbilityTree.nodes(id).any(func(q): return ClassRules.can_buy(cs, id, q)) if learned else cs.of_class(s.class_id)["pts"] > 0
	var bg := Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.95) if learned else Color(120 / 255.0, 108 / 255.0, 150 / 255.0, 0.6)
	var fg := CrystalUI.INK if learned else CrystalUI.TEXT
	var card := ClickCard.new(CrystalUI.box(bg, CrystalUI.GREEN if worn else CrystalUI.INK, 3 if worn else 2, 14, 4, 4))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := CrystalUI.column(0)
	card.add_child(v)
	var mark := ("Equipped" if worn else "") + ("  +" if avail else "")
	v.add_child(CrystalUI.centered(CrystalUI.label(mark, U * 2.6, Color("3f6f2a") if learned else CrystalUI.TEXT)))
	v.add_child(CrystalUI.image(id, U * 12))
	v.add_child(CrystalUI.centered(CrystalUI.label(A["n"], U * 3.4, fg, false, true)))
	var count := "%d / %d" % [ClassRules.spent_in(cs, id), ClassRules.spent_total(id)] if learned else "Not learned"
	v.add_child(CrystalUI.centered(CrystalUI.label(count, U * 2.6, Color(fg, 0.7))))
	card.pressed.connect(func() -> void:
		s.ability_id = id
		s.go("ab"))
	return card

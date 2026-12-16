class_name AbilityView
extends RefCounted
## One ability: ability switcher, description card with Learn / Equip, and its upgrade tree (web 'ab').

## `host` is a plain box (not a scroll page): the description and the upgrade tree scroll on their own,
## and the Learn / Equip button stays pinned under the description, so it is always in reach.
static func build(s: ClassScreen, host: Control) -> void:
	var U := s.u()
	var col := CrystalUI.column(int(U))
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(col)
	_nav(s, col)
	var split := CrystalUI.row(int(U * 3))
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(split)
	var card := _info(s)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio = 1.0
	split.add_child(card)
	var tree := TouchPass.page(UpgradeTree.build(s))
	tree.size_flags_stretch_ratio = 1.9
	split.add_child(tree)

static func _nav(s: ClassScreen, body: VBoxContainer) -> void:
	var U := s.u()
	var all: Dictionary = GameData.of("abilities")["abilities"]
	var nav := HFlowContainer.new()
	body.add_child(nav)
	for ty in ["active", "passive"]:
		nav.add_child(CrystalUI.label("Active" if ty == "active" else "Passive", U * 3.0, Color(CrystalUI.TEXT, 0.7)))
		for id in all:
			if all[id]["cls"] != s.class_id or all[id]["ty"] != ty:
				continue
			var bg := CrystalUI.PARCH if ClassRules.learned(s.state().classes, id) else Color("786c96")
			var cur: bool = id == s.ability_id
			var b := ClickCard.new(CrystalUI.box(bg, CrystalUI.GREEN if cur else CrystalUI.INK, 3 if cur else 1, 10, 3, 2))
			b.tooltip_text = all[id]["n"]
			b.add_child(CrystalUI.image(id, U * 8))
			b.pressed.connect(func() -> void:
				if id != s.ability_id:
					Snd.play("pick")
					s.ability_id = id
					s.render())
			nav.add_child(b)

static func _info(s: ClassScreen) -> PanelContainer:
	var U := s.u()
	var id := s.ability_id
	var cs: ClassState = s.state().classes
	var A := ClassRules.ability(id)
	var c := ClassRules.class_def(s.class_id)
	var d := cs.of_class(s.class_id)
	var learned := ClassRules.learned(cs, id)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", CrystalUI.box(Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.95), CrystalUI.INK, 2, 16, 4))
	var outer := CrystalUI.column(int(U * 0.6))
	panel.add_child(outer)
	var v := CrystalUI.column(int(U))
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer.add_child(TouchPass.page(v))
	v.add_child(CrystalUI.image(id, U * 14))
	v.add_child(CrystalUI.label(A["n"], U * 5.4, CrystalUI.INK, true, true))
	var chips := HFlowContainer.new()
	v.add_child(chips)
	var texts: Array = ["%s · %s" % [c["n"], "Active" if A["ty"] == "active" else "Passive"]] + AbilityText.chips(s.state(), id)
	for i in texts.size():
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", CrystalUI.box(Color("f6d7a6") if i == 0 else Color("c9dbd3"), CrystalUI.INK, 1, 20, 20, 4))
		chip.add_child(CrystalUI.label(texts[i], U * 2.8, CrystalUI.INK))
		chips.add_child(chip)
	v.add_child(CrystalUI.label(A["d"], U * 3.4, CrystalUI.INK, false, true))
	if learned:
		v.add_child(CrystalUI.label("Now: " + AbilityText.now(s.state(), id), U * 3.1, Color("3f6f2a"), false, true))
	var sp := AbilityTree.spec(cs, id)
	if not sp.is_empty():
		var line := CrystalUI.row()
		line.add_child(CrystalUI.image("spec_%s_%s" % [id, sp["id"]], U * 8))
		line.add_child(CrystalUI.label("%s · Mastery %d / 3" % [sp["n"], ClassRules.rank(cs, id, sp["id"] + "_m")], U * 3.4, CrystalUI.INK, false, true))
		line.get_child(1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(line)
	v.add_child(CrystalUI.label("Upgrade points: %d" % d["pts"], U * 3.5, Color("3f6f2a") if d["pts"] > 0 else Color(CrystalUI.INK, 0.75)))
	var pinned := CrystalUI.column(int(U * 0.6))   # never scrolls away
	outer.add_child(pinned)
	if not learned:
		pinned.add_child(CrystalUI.button("Learn · 1 point", U * 4.2, func() -> void:
			if ClassRules.learn(s.player, id):
				Snd.play("lvl")
				s.render(), true, d["pts"] <= 0))
		if d["pts"] <= 0:
			pinned.add_child(CrystalUI.label("Earn points by leveling the %s: defeat enemies and use %s abilities." % [c["n"], c["n"]], U * 2.8, Color(CrystalUI.INK, 0.7), false, true))
		return panel
	_equip_part(s, pinned)
	return panel

static func _equip_part(s: ClassScreen, v: Container) -> void:
	var U := s.u()
	var id := s.ability_id
	var cs: ClassState = s.state().classes
	var worn := cs.slots.values().has(id)
	v.add_child(CrystalUI.button("Remove" if worn else "Equip", U * 4.2, func() -> void:
		ClassRules.equip(s.player, id)
		s.render(), not worn))
	var ty: String = ClassRules.ability(id)["ty"]
	var a: String = cs.slots[ty]
	var b: String = cs.slots[ty + "2"]
	var nm := func(x: String) -> String: return ClassRules.ability(x)["n"] if x != "" else "empty"
	var t := "%s slots: %s · %s" % ["Active" if ty == "active" else "Passive", nm.call(a), nm.call(b)]
	if not worn and a != "" and b != "":
		t += "\nEquipping replaces %s." % nm.call(b)
	v.add_child(CrystalUI.label(t, U * 3.2, Color(CrystalUI.INK, 0.7), false, true))

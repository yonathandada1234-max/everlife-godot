class_name ClassTab
extends HBoxContainer
## The "Class" tab of the bag (web renderClsTab): your path, its level, and the abilities you learned, with Equip / Remove.
## Learning and upgrading stay at the Crystal in the cabin. Tapping an ability shows what it does and its upgrades.

var screen: CharacterScreen
var picked := ""

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", int(BagUI.u(self) * 3))
	var cs: ClassState = screen.player.state.classes
	if cs.current == "":
		var none := BagUI.paragraph(self, "No path chosen yet. Choose one at the Crystal in your cabin.", 4.0, Color(MenuStyle.INK, 0.7))
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		add_child(none)
		return
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.8
	var lpage := TouchPass.page(left)
	lpage.size_flags_stretch_ratio = 0.8
	add_child(lpage)
	_card(left, cs)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", int(BagUI.u(self) * 1.2))
	var page := TouchPass.page(right)
	page.size_flags_stretch_ratio = 2.0
	add_child(page)
	for ty in ["active", "passive"]:
		_section(right, cs, ty)
	TouchPass.apply(self)

func _card(left: VBoxContainer, cs: ClassState) -> void:
	var u := BagUI.u(self)
	var c := ClassRules.class_def(cs.current)
	var d := cs.of_class(cs.current)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", BagUI.box(Color.TRANSPARENT, 2, int(u * 1.6), Color(MenuStyle.INK, 0.35)))
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	left.add_child(frame)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(u * 0.6))
	frame.add_child(v)
	v.add_child(CrystalUI.image("emblem_" + cs.current, u * 18))
	var name := BagUI.label(self, c["n"], 6.5, Color("3f6f2a"))
	name.add_theme_font_override("font", MenuStyle.FONT_TITLE)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name)
	var lv := BagUI.label(self, "Level %d" % d["lv"], 4.0)
	lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(lv)
	var max_lv: bool = d["lv"] >= int(GameData.of("classes")["level"]["max"])
	var need := ClassRules.need(d["lv"])
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.0
	bar.value = 1.0 if max_lv else minf(1.0, float(d["xp"]) / need)
	bar.custom_minimum_size = Vector2(0, u * 2.2)
	bar.add_theme_stylebox_override("background", BagUI.box(Color("d9cba2"), 1, 0))
	bar.add_theme_stylebox_override("fill", BagUI.box(Color("8fc95a"), 1, 0))
	v.add_child(bar)
	var xp := BagUI.label(self, "MAX" if max_lv else "%d / %d XP" % [d["xp"], need], 3.0, Color(MenuStyle.INK, 0.8))
	xp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(xp)
	var pts := BagUI.label(self, "Upgrade points: %d" % d["pts"], 3.6, Color("3f6f2a") if d["pts"] > 0 else Color(MenuStyle.INK, 0.7))
	pts.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(pts)
	v.add_child(_centered(BagUI.paragraph(self, "Learn and upgrade abilities at the Crystal in your cabin.", 3.0, Color(MenuStyle.INK, 0.65))))

func _centered(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _section(right: VBoxContainer, cs: ClassState, ty: String) -> void:
	var u := BagUI.u(self)
	var all: Dictionary = GameData.of("abilities")["abilities"]
	var worn := [cs.slots[ty], cs.slots[ty + "2"]].filter(func(x): return x != "").size()
	var head := HBoxContainer.new()
	right.add_child(head)
	var h := BagUI.label(self, "Active" if ty == "active" else "Passive", 5.4)
	h.add_theme_font_override("font", MenuStyle.FONT_TITLE)
	head.add_child(h)
	head.add_child(BagUI.label(self, "  Equipped %d / 2" % worn, 3.0, Color(MenuStyle.INK, 0.6)))
	var learned: Array = all.keys().filter(func(id): return all[id]["cls"] == cs.current and all[id]["ty"] == ty and ClassRules.learned(cs, id))
	if learned.is_empty():
		right.add_child(BagUI.label(self, "Nothing learned yet.", 3.4, Color(MenuStyle.INK, 0.6)))
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", int(u * 1.4))
	flow.add_theme_constant_override("v_separation", int(u * 1.4))
	right.add_child(flow)
	for id in learned:
		flow.add_child(_row(cs, id, u))
	if picked != "" and picked in learned and all[picked]["ty"] == ty:
		right.add_child(_info(cs, picked))

func _row(cs: ClassState, id: String, u: float) -> Control:
	var A := ClassRules.ability(id)
	var worn := cs.slots.values().has(id)
	var card := ClickCard.new(BagUI.box(Color("d7ecb8") if worn else BagUI.FILL, 3 if picked == id else 2, int(u * 1.0), Color("6a4fb0") if picked == id else MenuStyle.INK))
	card.custom_minimum_size.x = u * 50
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", int(u * 1.4))
	card.add_child(h)
	h.add_child(CrystalUI.image(id, u * 10))
	var t := VBoxContainer.new()
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_constant_override("separation", 0)
	h.add_child(t)
	var sp := AbilityTree.spec(cs, id)
	t.add_child(BagUI.label(self, A["n"], 3.6))
	if not sp.is_empty():
		t.add_child(BagUI.label(self, sp["n"], 2.8, Color("3f6f2a")))
		h.get_child(0).texture = CrystalUI.icon("spec_%s_%s" % [id, sp["id"]])
	t.add_child(BagUI.paragraph(self, AbilityText.now(screen.player.state, id), 2.5, Color(MenuStyle.INK, 0.7)))
	h.add_child(BagUI.button(self, "Remove" if worn else "Equip", 3.4, func() -> void:
		ClassRules.equip(screen.player, id)
		screen.render(), BagUI.FILL if worn else MenuStyle.GOLD))
	card.pressed.connect(func() -> void:
		picked = "" if picked == id else id
		screen.class_pick = picked
		screen.render())
	return card

func _info(cs: ClassState, id: String) -> Control:
	var A := ClassRules.ability(id)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", BagUI.box(Color("f6ecd0"), 2, 10))
	var v := VBoxContainer.new()
	frame.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	head.add_child(CrystalUI.image(id, BagUI.u(self) * 12))
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(names)
	names.add_child(BagUI.paragraph(self, A["n"], 4.6))
	var chips := HFlowContainer.new()
	names.add_child(chips)
	chips.add_child(BagUI.chip(self, "%s · %s" % [ClassRules.class_def(A["cls"])["n"], "Active" if A["ty"] == "active" else "Passive"], "m"))
	for c in AbilityText.chips(screen.player.state, id):
		chips.add_child(BagUI.chip(self, c, "d"))
	v.add_child(BagUI.paragraph(self, A["d"], 3.3))
	v.add_child(BagUI.paragraph(self, "Now: " + AbilityText.now(screen.player.state, id), 3.1, Color("3f6f2a")))
	var ups := ""
	for q in AbilityTree.nodes(id):
		var r := ClassRules.rank(cs, id, q["id"])
		if r > 0:
			var what: String = " ".join(q["ranks"].slice(0, r)) if q.has("ranks") else q["d"]
			ups += "%s  %s%s\n%s\n" % [q["n"], "●".repeat(r), "○".repeat(int(q["max"]) - r), what]
	if ups == "":
		v.add_child(BagUI.paragraph(self, "No upgrades yet. Spend points at the Crystal in your cabin.", 3.0, Color(MenuStyle.INK, 0.65)))
	else:
		v.add_child(BagUI.label(self, "Upgrades", 4.4))
		v.add_child(BagUI.paragraph(self, ups.strip_edges(), 3.0))
	return frame

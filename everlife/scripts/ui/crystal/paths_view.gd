class_name PathsView
extends RefCounted
## Crystal main view: the six paths (web crRender 'main').

static func build(s: ClassScreen, body: VBoxContainer) -> void:
	var U := s.u()
	var cs: ClassState = s.state().classes
	body.add_child(CrystalUI.centered(CrystalUI.label("Every path sleeps inside the crystal. A path wakes when its Luz Bone is brought here.", U * 3.6, Color(CrystalUI.TEXT, 0.8), false, true)))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", int(U * 2.6))
	grid.add_theme_constant_override("v_separation", int(U * 2.6))
	body.add_child(grid)
	for c in GameData.of("classes")["classes"]:
		grid.add_child(_card(s, c))
	body.add_child(CrystalUI.centered(CrystalUI.label(s.message, U * 3.4, CrystalUI.LILAC, false, true)))
	if GameFlow.editor:
		var ed := CrystalUI.row()
		ed.alignment = BoxContainer.ALIGNMENT_CENTER
		ed.add_child(CrystalUI.label("Editor", U * 3.2, Color("8fd3df")))
		var has := cs.unlocked.has("druid")
		ed.add_child(CrystalUI.button("Lock paths" if has else "Unlock paths", U * 3.4, func() -> void:
			if has:
				ClassEditor.lock_all(s.player)
			else:
				Snd.play("lvl")
				ClassRules.unlock(s.player, "druid")
				ClassRules.unlock(s.player, "feid")
			s.render()))
		body.add_child(ed)

static func _card(s: ClassScreen, c: Dictionary) -> ClickCard:
	var U := s.u()
	var cs: ClassState = s.state().classes
	var id: String = c.get("id", "")
	var woke := id != "" and cs.unlocked.has(id)
	var style := CrystalUI.box(Color(0.2, 0.3, 0.2, 0.75) if woke else Color(0.2, 0.16, 0.33, 0.7), CrystalUI.GREEN if woke else Color(CrystalUI.GOLD, 0.55), 2, 18, 5)
	var card := ClickCard.new(style)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := CrystalUI.column(2)
	card.add_child(v)
	var img := CrystalUI.image("emblem_" + (id if id != "" else c["sil"]), U * 17)
	if id != "" and not woke:
		img.modulate = Color(0, 0, 0, 0.75)
	v.add_child(img)
	v.add_child(CrystalUI.centered(CrystalUI.label(c["n"] if woke else "???", U * 6.4, CrystalUI.TEXT, true)))
	var small := "Not yet awakened"
	if woke:
		var d := cs.of_class(id)
		small = "Level %d" % d["lv"]
		if d["pts"] > 0:
			small += " · %d point%s" % [d["pts"], "s" if d["pts"] > 1 else ""]
	elif id != "":
		small = "Sleeps until a god’s bone wakes it"
	v.add_child(CrystalUI.centered(CrystalUI.label(small, U * 3.0, Color(CrystalUI.TEXT, 0.8))))
	if woke and cs.current == id:
		v.add_child(CrystalUI.centered(CrystalUI.label("Your path", U * 2.8, CrystalUI.GREEN)))
	card.pressed.connect(func() -> void:
		if woke:
			s.class_id = id
			s.go("cls")
		else:
			s.message = "This path is still asleep. Its Luz Bone has not been found."
			s.render())
	return card

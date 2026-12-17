class_name BagTab
extends HBoxContainer
## The "Bag" tab (web renderInv + invSlots): the character with Head and Weapon on the left, the bag on the right.

var screen: CharacterScreen
var selected := ""
var message := ""

var bag: Inventory:
	get:
		return screen.player.state.bag

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if selected == "":
		selected = bag.weapon_id() if bag.weapon_id() != "" else "fists"
	add_theme_constant_override("separation", int(BagUI.u(self) * 2))
	_build()

## Tap selects; a second tap within 0.42 s equips / removes / eats (web tapItem).
func tap(id: String) -> void:
	var now := Time.get_ticks_msec()
	if id != "fists" and not id.begins_with("fs:") and screen.last_tap["id"] == id and now - screen.last_tap["t"] < 420:
		screen.last_tap = {"id": "", "t": 0}
		_toggle(id)
		return
	screen.last_tap = {"id": id, "t": now}
	selected = id
	message = ""
	bag.fresh.erase(id)
	screen.render()

func _toggle(id: String) -> void:
	message = ItemActions.toggle(screen.player, id)
	selected = id
	screen.render()

func _build() -> void:
	var u := BagUI.u(self)
	var panel_w := get_viewport_rect().size.x - u * 8 - 24
	var right_w := panel_w / 2.15
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.15
	add_child(left)
	_build_character(left)
	var right := VBoxContainer.new()   # the grid scrolls on its own; the details of the selected item stay in view under it
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(right)
	right.add_child(BagUI.label(self, "In your bag", 5.0))
	var gbox := VBoxContainer.new()
	_build_grid(gbox, floorf(minf((right_w - 5 * u * 1.2 - 16) / 6.0, u * 11.5)))
	var gpage := TouchPass.page(gbox)
	gpage.size_flags_stretch_ratio = 1.0
	right.add_child(gpage)
	var dbox := VBoxContainer.new()
	_build_detail(dbox)
	var dpage := TouchPass.page(dbox)
	dpage.size_flags_stretch_ratio = 0.8
	dpage.custom_minimum_size.y = u * 24
	right.add_child(dpage)

# ---- left side ----
func _build_character(left: VBoxContainer) -> void:
	var u := BagUI.u(self)
	var abil := HBoxContainer.new()
	abil.alignment = BoxContainer.ALIGNMENT_CENTER
	abil.add_theme_constant_override("separation", int(u * 1.4))
	left.add_child(abil)
	for kind in [["Active", "active"], ["Passive", "passive"]]:
		abil.add_child(BagUI.label(self, kind[0], 3.6, Color(MenuStyle.INK, 0.75)))
		for key in [kind[1], kind[1] + "2"]:
			var id: String = bag.gear[key] if bag.gear[key] != null else screen.player.state.classes.slots[key]   # a charm item, or a class ability
			abil.add_child(BagUI.tile(u * 8, id, false, tap.bind(id) if id != "" else Callable(), id == ""))
	var wrap := HBoxContainer.new()
	wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(wrap)
	var doll := DollPreview.new()
	doll.player = screen.player
	doll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doll.size_flags_stretch_ratio = 0.8
	wrap.add_child(doll)
	var eq := VBoxContainer.new()
	eq.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	eq.custom_minimum_size.x = u * 21
	eq.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_child(eq)
	var w := bag.weapon_id()
	var worn := w if w != "" else "fists"
	if w == "bow":
		eq.add_child(_arrow_button())
	eq.add_child(_slot("Weapon", worn, ItemData.title(worn), "Attack %d" % int(roundf(_weapon_attack(w))), 5.0, selected == worn))
	var sum := HBoxContainer.new()
	sum.alignment = BoxContainer.ALIGNMENT_CENTER
	sum.add_theme_constant_override("separation", int(u * 4))
	left.add_child(sum)
	var st: PlayerState = screen.player.state
	var attack := int(roundf((Stats.weapon_damage(st) + screen.player.abilities.feid.passives.infusion()) * screen.player.abilities.feid.passives.empower()))
	for t in ["Health %d/%d" % [int(ceilf(maxf(0.0, st.hp))), int(st.max_hp)], "Mana %d/%d" % [int(st.mana), Stats.max_mana(st)], "Attack %d" % attack, "Armor %d" % bag.armor()]:
		sum.add_child(BagUI.label(self, t, 3.8))

## Above the bow: which arrows it looses. A tap moves to the next kind you have.
func _arrow_button() -> Control:
	var u := BagUI.u(self)
	var id := Ammo.loosed(screen.player)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var b := BagUI.tile(u * 9, "arrow" if id == "" else id, false, func() -> void:
		Ammo.next(screen.player)
		screen.render())
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	var l := BagUI.label(self, "Normal Arrows" if id == "" else ItemData.title(id), 2.7)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return v

func _slot(kind: String, id: String, title: String, sub: String, icon_u: float, sel: bool) -> Control:
	var u := BagUI.u(self)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	var bg := BagUI.SEL if sel else (BagUI.FILL if id != "" else Color(0, 0, 0, 0))
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, BagUI.box(bg, 2, 4))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	b.add_child(v)
	var parts: Array = [BagUI.label(self, kind, 2.5, Color(MenuStyle.INK, 0.7))]
	if id != "":
		var t := TextureRect.new()
		t.texture = CrystalUI.icon(id)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(u * icon_u, u * icon_u)
		parts.append(t)
		if FeidStones.in_weapon(screen.player.state, id) != "":
			_stone_mark(t, FeidStones.in_weapon(screen.player.state, id))
	parts.append(BagUI.label(self, title, 3.3))
	parts.append(BagUI.label(self, sub, 2.7, Color(MenuStyle.INK, 0.8)))
	for p in parts:
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if p is Label:
			p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(p)
	b.custom_minimum_size = Vector2(0, u * (icon_u + 14))
	if id != "":
		b.pressed.connect(tap.bind(id))
	return b

## Web wDmg(it) for an item that may not be the one in the hand.
func _weapon_attack(id: String) -> float:
	var it := ItemData.weapon(id)
	var key := "mag" if String(it.get("tag", "")).begins_with("Magic") else "str"
	return float(it["dmg"]) + Stats.av(screen.player.state, key) * 2.0 + screen.player.abilities.feid.passives.infusion()

# ---- right side ----
func _build_grid(right: VBoxContainer, px: float) -> void:
	var grid := GridContainer.new()
	grid.columns = 6
	for k in ["h_separation", "v_separation"]:
		grid.add_theme_constant_override(k, int(BagUI.u(self) * 1.2))
	right.add_child(grid)
	var ids: Array = bag.own.filter(func(id): return not bag.is_worn(id) or id == bag.gear["head"])   # no Head slot: a worn crown stays in the bag grid (double tap takes it off)
	var db := ItemData.db()
	for id in ["luz", "coal", "branch"] + db["materials"].keys() + db["food"].keys():
		if bag.count(id) > 0:
			ids.append(id)
	var stones: Dictionary = screen.player.state.stones
	for id in stones:
		if stones[id]["w"] == "":
			ids.append("fs:" + id)
	for id in ids:
		var icon_id: String = "fs_%s%d" % [id.substr(3), stones[id.substr(3)]["r"]] if id.begins_with("fs:") else id
		var b := BagUI.tile(px, icon_id, selected == id, tap.bind(id))
		if FeidStones.in_weapon(screen.player.state, id) != "":
			_stone_mark(b, FeidStones.in_weapon(screen.player.state, id))
		if bag.count(id) > 0 and not Ammo.data().has(id):   # special arrows are not counted
			BagUI.count_badge(self, b, bag.count(id), px)
		if id in bag.quick:
			BagUI.badge(self, b, "Q", Vector2(4, 0))
		if bag.fresh.has(id):
			BagUI.dot(b, Vector2(px - 15, 3))   # inside the slot: the scrolling page cuts off what sticks out
		grid.add_child(b)
	for i in range(ids.size(), maxi(18, int(ceilf(ids.size() / 6.0)) * 6)):
		grid.add_child(BagUI.tile(px, "", false, Callable(), true))

## A small mark on a weapon that holds a stone (web fsMark).
func _stone_mark(on: Control, stone: String) -> void:
	var t := TextureRect.new()
	t.texture = CrystalUI.icon("fs_mark" if stone == "mewen" else "fs_mark_" + stone)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(t)

func _build_stone_detail(right: VBoxContainer, id: String) -> void:
	var st: Dictionary = screen.player.state.stones[id]
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", BagUI.box(BagUI.FILL, 2, 10))
	right.add_child(frame)
	var v := VBoxContainer.new()
	frame.add_child(v)
	v.add_child(BagUI.paragraph(self, FeidStones.def(id)["n"], 5.0))
	var chips := HFlowContainer.new()
	v.add_child(chips)
	chips.add_child(BagUI.chip(self, "Feid Stone · Rank " + FeidStones.RANKS[int(st["r"]) - 1], "m"))
	chips.add_child(BagUI.chip(self, FeidStones.effect_text(id, st["r"]), "d"))
	v.add_child(BagUI.paragraph(self, FeidStones.def(id)["d"], 3.6))
	v.add_child(BagUI.paragraph(self, "Set it into a weapon or upgrade it at the Enchantment Table in your cabin.", 3.4, Color(MenuStyle.INK, 0.7)))

## A class ability sitting in an Active / Passive slot (web: abilities are items too).
func _build_ability_detail(right: VBoxContainer, id: String) -> void:
	var A := ClassRules.ability(id)
	var cs: ClassState = screen.player.state.classes
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", BagUI.box(BagUI.FILL, 2, 10))
	right.add_child(frame)
	var v := VBoxContainer.new()
	frame.add_child(v)
	v.add_child(BagUI.paragraph(self, A["n"], 5.0))
	var chips := HFlowContainer.new()
	v.add_child(chips)
	chips.add_child(BagUI.chip(self, "%s · %s" % [ClassRules.class_def(A["cls"])["n"], "Active" if A["ty"] == "active" else "Passive"], "m"))
	for c in A["chips"]:
		chips.add_child(BagUI.chip(self, c, "d"))
	var worn := cs.slots.values().has(id)
	var buttons := HBoxContainer.new()
	buttons.add_child(BagUI.button(self, "Remove" if worn else "Equip", 5.0, _toggle.bind(id), BagUI.FILL if worn else MenuStyle.GOLD))
	v.add_child(buttons)
	v.add_child(BagUI.paragraph(self, A["d"], 3.6))
	v.add_child(BagUI.paragraph(self, "Now: " + AbilityText.now(screen.player.state, id), 3.4, Color("3f6f2a")))

func _build_detail(right: VBoxContainer) -> void:
	var id := selected
	if id.begins_with("fs:"):
		var stone: Dictionary = screen.player.state.stones.get(id.substr(3), {})
		if not stone.is_empty() and stone["w"] == "":
			_build_stone_detail(right, id.substr(3))
		return
	if ClassRules.is_ability(id):
		_build_ability_detail(right, id)
		return
	if id == "" or (id != "fists" and not bag.has(id)):
		if message != "":
			right.add_child(BagUI.paragraph(self, message, 3.8))
		return
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", BagUI.box(BagUI.FILL, 2, 10))
	right.add_child(frame)
	var v := VBoxContainer.new()
	frame.add_child(v)
	if message != "":
		v.add_child(BagUI.paragraph(self, message, 3.8, Color("3f6b33")))
	var chips := HFlowContainer.new()
	var buttons := HBoxContainer.new()
	var known := bag.known.has(id)
	var title := BagUI.paragraph(self, ItemData.title(id, known), 5.0)
	v.add_child(title)
	v.add_child(chips)
	var chip := func(text: String, kind := "") -> void: chips.add_child(BagUI.chip(self, text, kind))
	var text := ""
	var drop := func() -> void:
		if ItemActions.drop(screen.player, id):
			if id == "bed":   # web: the bag closes so you see it
				screen.close()
				return
			if not bag.has(id):
				selected = ""
			screen.render()
	if ItemData.is_food(id):
		var f: Dictionary = ItemData.db()["food"][id]
		var sure := f.has("known") or known
		chip.call("Food", "m")
		if sure:
			var e := int(f["eff"])
			chip.call("+%d health" % e if e > 0 else ("%d health" % e if e < 0 else "No effect"), "d" if e > 0 else ("w" if e < 0 else ""))
		else:
			chip.call("Effect: ???")
		chip.call("You have %d" % bag.count(id))
		text = f["d"] if sure else "%s You don’t know what it does yet. Eat one to find out." % f["ud"]
		buttons.add_child(BagUI.button(self, "Eat", 5.0, _toggle.bind(id)))
		buttons.add_child(BagUI.button(self, "Unequip" if id in bag.quick else "Equip", 5.0, func() -> void:
			ItemActions.toggle_quick(bag, id)
			screen.render(), BagUI.FILL))
		buttons.add_child(BagUI.button(self, "Drop", 5.0, drop, BagUI.FILL))
	elif id == "fists" or ItemData.is_gear(id):
		var it := ItemData.gear(id)
		var slot: String = it["slot"]
		if slot == "weapon":
			var total := int(roundf(_weapon_attack("" if id == "fists" else id)))
			chip.call("Attack %d" % total + (" (%d +%d)" % [it["dmg"], total - int(it["dmg"])] if total > int(it["dmg"]) else ""), "w")
			var cd := float(it["cd"])
			var rate := snappedf(Stats.attack_speed_mult(screen.player.state) / cd, 0.1)
			chip.call("Speed %s · %s/s" % ["Very fast" if cd <= 0.3 else ("Fast" if cd <= 0.45 else ("Slow" if cd >= 0.75 else "Medium")), str(rate).trim_suffix(".0")], "d")
			chip.call(it["tag"], "m")
			chip.call("Range: %s" % it["rng"])
		elif slot == "active" or slot == "passive":
			for c in it.get("chips", []):
				chip.call(c["t"], c["c"])
		elif slot == "key":
			chip.call("Key item", "m")
		else:
			chip.call("Armor %d" % it["def"], "d")
			chip.call("Blocks %d damage from every hit" % it["def"])
		text = it["d"]
		var worn := bag.is_worn(id)
		if id != "fists" and slot != "key":
			buttons.add_child(BagUI.button(self, "Remove" if worn else "Equip", 5.0, _toggle.bind(id), BagUI.FILL if worn else MenuStyle.GOLD))
			if not worn:
				buttons.add_child(BagUI.button(self, "Drop", 5.0, drop, BagUI.FILL))
	else:
		var db := ItemData.db()
		var m: Dictionary = db["materials"][id] if db["materials"].has(id) else db["misc"][id]
		chip.call(m.get("tag", m.get("chip", "")), "m")
		text = m["d"]
		if Ammo.data().has(id):   # special arrows are yours for good: load them, or go back to plain ones
			var loaded := bag.ammo == id
			buttons.add_child(BagUI.button(self, "Unequip" if loaded else "Equip", 5.0, func() -> void:
				Ammo.load(screen.player, "" if loaded else id)
				screen.render(), BagUI.FILL if loaded else MenuStyle.GOLD))
		else:
			chip.call("You have %d" % bag.count(id))
			buttons.add_child(BagUI.button(self, "Drop", 5.0, drop, BagUI.FILL))
	v.add_child(buttons)   # right under the title, so Equip / Drop are always in reach
	v.add_child(BagUI.paragraph(self, text, 3.6))
	var gem := FeidStones.in_weapon(screen.player.state, id)
	if gem != "":   # web fsWeaponHTML()
		var st: Dictionary = screen.player.state.stones[gem]
		v.add_child(BagUI.paragraph(self, "%s · Rank %s\n%s: %s" % [FeidStones.def(gem)["n"], FeidStones.RANKS[int(st["r"]) - 1], FeidStones.def(gem)["effN"], FeidStones.effect_text(gem, st["r"])], 3.6, Color("8a5a14")))

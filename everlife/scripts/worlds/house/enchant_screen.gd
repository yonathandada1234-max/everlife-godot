class_name EnchantScreen
extends Control
## The Enchantment Table window (web #ench, encRender): set stones into weapons, or raise their rank.

const PARCH := Color("f3e6c4")
const GOLD_TEXT := Color("e9cf98")
const WOOD := Color("33261d")

var _player: Node
var _tab := "en"
var _weapon := ""
var _stone := ""
var _message := ""

func _ready() -> void:
	add_to_group("chest_screen")   # the same rule as the chest: one panel, the game paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _weapons() -> Array:
	return _player.state.bag.own.filter(func(id): return ItemData.gear(id)["slot"] == "weapon")

func open(player: Node) -> void:
	_player = player
	var ws := _weapons()
	var held: String = player.state.bag.weapon_id()
	_weapon = held if held in ws else (ws[0] if ws else "")
	_stone = player.state.stones.keys()[0] if player.state.stones else ""
	get_tree().paused = true
	Snd.play("ward")
	_render()

func close() -> void:
	get_tree().paused = false
	SaveManager.request(get_tree())
	get_parent().queue_free()

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()

func _text(parent: Control, text: String, size_u: float, color := PARCH, centre := false) -> Label:
	var l := BagUI.paragraph(self, text, size_u, color)
	if centre:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func _column(parent: Control, ratio: float) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.size_flags_stretch_ratio = ratio
	col.add_theme_constant_override("separation", int(BagUI.u(self) * 1.4))
	parent.add_child(col)
	return col

func _picture(parent: Control, tex: Texture2D, size_u: float) -> void:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2.ONE * BagUI.u(self) * size_u
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)

## A row of the list on the side: picture, name and a small line under it.
func _entry(parent: Control, tex: Texture2D, title: String, sub: String, selected: bool, action: Callable) -> void:
	var u := BagUI.u(self)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, u * 14)
	var bg := Color(PARCH, 0.92) if selected else Color(PARCH, 0.1)
	for s in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(s, BagUI.box(bg, 2, 6, MenuStyle.INK if selected else Color("c9a46a", 0.4)))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(u))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	_picture(row, tex, 11)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 0)
	row.add_child(words)
	var ink := MenuStyle.INK if selected else PARCH
	for pair in [[title, 3.8, ink], [sub, 3.0, Color(ink, 0.75)]]:
		var l := BagUI.label(self, pair[0], pair[1], pair[2])
		l.clip_text = true
		words.add_child(l)
	b.pressed.connect(action)
	b.mouse_filter = Control.MOUSE_FILTER_PASS   # a drag over a row still scrolls the list
	parent.add_child(b)

func _list(parent: Control, title: String, ratio: float) -> VBoxContainer:
	var col := _column(parent, ratio)
	_text(col, title, 4.4, GOLD_TEXT)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", int(BagUI.u(self)))
	scroll.add_child(list)
	return list

func _stone_list(parent: Control) -> void:
	var list := _list(parent, "Feid Stones", 1.0)
	var stones: Dictionary = _player.state.stones
	if stones.is_empty():
		_text(list, "You have no Feid Stones yet.", 3.4)
	for id in stones:
		var s: Dictionary = stones[id]
		var sub := "Rank %s" % FeidStones.RANKS[int(s["r"]) - 1]
		if s["w"] != "":
			sub += " · in " + ItemData.title(s["w"])
		_entry(list, FeidStones.icon(id, s["r"]), FeidStones.def(id)["n"], sub, _stone == id, func():
			_stone = id
			_message = ""
			_render())

func _render() -> void:
	for c in get_children():
		c.queue_free()
	var u := BagUI.u(self)
	var shade := ColorRect.new()
	shade.color = Color(12 / 255.0, 8 / 255.0, 24 / 255.0, 0.62)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", BagUI.box(WOOD, 3, int(u * 2.5), Color("c9a46a")))
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = u * 5
	panel.offset_right = -u * 5
	panel.offset_top = u * 2.5
	panel.offset_bottom = -u * 2.5
	var root := VBoxContainer.new()
	panel.add_child(root)
	var head := HBoxContainer.new()
	root.add_child(head)
	var title := BagUI.label(self, "Enchantment Table", 5.5, PARCH)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	for tab in [["en", "Enchant"], ["up", "Upgrade"]]:
		head.add_child(BagUI.button(self, tab[1], 4.2, func():
			_tab = tab[0]
			_message = ""
			_render(), BagUI.FILL if _tab == tab[0] else Color("8a7a5a")))
	head.add_child(BagUI.close_button(self, close))
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", int(u * 3))
	root.add_child(body)
	if _tab == "en":
		_render_enchant(body)
	else:
		_render_upgrade(body)

func _render_enchant(body: Control) -> void:
	var s: PlayerState = _player.state
	var list := _list(body, "Weapons", 1.0)
	var ws := _weapons()
	if ws.is_empty():
		_text(list, "You carry no weapons.", 3.4)
	for w in ws:
		var set_id := FeidStones.in_weapon(s, w)
		var sub := "Empty socket"
		if set_id != "":
			sub = "%s · %s" % [FeidStones.def(set_id)["n"], FeidStones.RANKS[int(s.stones[set_id]["r"]) - 1]]
		_entry(list, CrystalUI.icon(w), ItemData.title(w), sub, _weapon == w, func():
			_weapon = w
			_message = ""
			_render())
	var mid := _column(body, 1.25)
	var u := BagUI.u(self)
	if _weapon == "":
		_text(mid, "Choose a weapon.", 3.8, PARCH, true)
	else:
		var pair := HBoxContainer.new()
		pair.alignment = BoxContainer.ALIGNMENT_CENTER
		pair.add_theme_constant_override("separation", int(u * 3))
		mid.add_child(pair)
		_picture(pair, CrystalUI.icon(_weapon), 17)
		pair.add_child(BagUI.label(self, "✦", 5.0, GOLD_TEXT))
		if _stone != "":
			_picture(pair, FeidStones.icon(_stone, s.stones[_stone]["r"]), 17)
		else:
			pair.add_child(BagUI.label(self, "No stone", 3.6, Color(PARCH, 0.6)))
		var names := ItemData.title(_weapon)
		if _stone != "":
			names += "  ✦  %s (Rank %s)" % [FeidStones.def(_stone)["n"], FeidStones.RANKS[int(s.stones[_stone]["r"]) - 1]]
		_text(mid, names, 3.4, PARCH, true)
		if _stone != "":
			_text(mid, "%s: %s" % [FeidStones.def(_stone)["effN"], FeidStones.effect_text(_stone, s.stones[_stone]["r"])], 4.0, GOLD_TEXT, true)
			_text(mid, "While this weapon is in your hand.", 3.0, Color(PARCH, 0.75), true)
		var cur := FeidStones.in_weapon(s, _weapon)
		if _stone != "" and cur == _stone:
			_action(mid, "Remove Stone", _remove)
		elif _stone != "":
			_action(mid, "Enchant Weapon", func():
				FeidStones.set_in(_player, _weapon, _stone)
				_message = "%s is set into %s." % [FeidStones.def(_stone)["n"], ItemData.title(_weapon)]
				_render())
			var where: String = s.stones[_stone]["w"]
			if where != "" and where != _weapon:
				_text(mid, "It will be taken out of %s." % ItemData.title(where), 3.0, Color(PARCH, 0.75), true)
			if cur != "":
				_text(mid, "%s will return to your bag." % FeidStones.def(cur)["n"], 3.0, Color(PARCH, 0.75), true)
		if cur != "" and cur != _stone:
			_action(mid, "Remove " + FeidStones.def(cur)["n"], _remove)
	_text(mid, _message, 3.4, Color("c8b4ff"), true)
	_stone_list(body)

func _remove() -> void:
	var id := FeidStones.in_weapon(_player.state, _weapon)
	FeidStones.unset(_player, _weapon)
	_message = "%s returns to your bag." % (FeidStones.def(id)["n"] if id != "" else "The stone")
	Snd.play("pick")
	_render()

func _action(parent: Control, text: String, action: Callable, enabled := true) -> void:
	var b := BagUI.button(self, text, 4.4, action)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.disabled = not enabled
	parent.add_child(b)

func _render_upgrade(body: Control) -> void:
	var s: PlayerState = _player.state
	_stone_list(body)
	var mid := _column(body, 2.2)
	if _stone == "":
		_text(mid, "Choose a stone.", 3.8, PARCH, true)
		return
	var def := FeidStones.def(_stone)
	var rank := int(s.stones[_stone]["r"])
	var top := FeidStones.max_rank()
	var u := BagUI.u(self)
	var big := HBoxContainer.new()
	big.add_theme_constant_override("separation", int(u * 3))
	mid.add_child(big)
	_picture(big, FeidStones.icon(_stone, rank), 20)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	big.add_child(words)
	_text(words, def["n"], 4.8)
	var pips := HBoxContainer.new()
	words.add_child(pips)
	for i in top:
		pips.add_child(BagUI.label(self, " %s " % FeidStones.RANKS[i], 3.6, GOLD_TEXT if i < rank else Color(PARCH, 0.3)))
	_text(words, def["d"], 3.2, Color(PARCH, 0.85))
	var next: String = "—" if rank >= top else FeidStones.effect_text(_stone, rank + 1)
	var after: String = "Fully awakened" if rank >= top else "Rank " + FeidStones.RANKS[rank]
	_text(mid, "Now · Rank %s: %s   →   %s: %s" % [FeidStones.RANKS[rank - 1], FeidStones.effect_text(_stone, rank), after, next], 3.8, GOLD_TEXT, true)
	if rank < top:
		var need := int(def["cost"][rank])
		var lv := int(def["lv"][rank])
		var luz := s.bag.count("luz")
		_text(mid, "Luz bones: %d / %d" % [luz, need], 3.8, Color("a8e08a") if luz >= need else Color("f08a7a"), true)
		_text(mid, "Feid Level: %d / %d" % [s.level, lv], 3.8, Color("a8e08a") if s.level >= lv else Color("f08a7a"), true)
		_action(mid, "Upgrade Stone", func():
			if FeidStones.upgrade(_player, _stone):
				_message = "%s reaches Rank %s." % [def["n"], FeidStones.RANKS[int(s.stones[_stone]["r"]) - 1]]
				_render(), luz >= need and s.level >= lv)
		var missing := []
		if s.level < lv:
			missing.append("You need Feid Level %d." % lv)
		if luz < need:
			missing.append("You need %d more Luz bone%s." % [need - luz, "s" if need - luz > 1 else ""])
		if missing:
			_text(mid, " ".join(missing), 3.2, Color("f08a7a"), true)
	_text(mid, _message, 3.4, Color("c8b4ff"), true)

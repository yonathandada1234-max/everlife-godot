class_name AttributesTab
extends ScrollContainer
## The "Attributes" tab (web renderAttrs): Feid Level, XP bar, points, and the 5 attributes with "+".

var screen: CharacterScreen
var _list: VBoxContainer

var player: Node:
	get:
		return screen.player

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_list)
	_fill()
	TouchPass.apply(_list)

func _label(text: String, size_u: float, color := MenuStyle.INK) -> Label:
	return BagUI.label(self, text, size_u, color)

func _box(bg: Color, border := 2) -> StyleBoxFlat:
	return BagUI.box(bg, border)

func _button(text: String, size_u: float) -> Button:
	return BagUI.button(self, text, size_u)

func _bar(frac: float, color: Color, h: float) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.max_value = 1.0
	p.step = 0.0
	p.value = frac
	p.custom_minimum_size = Vector2(0, h)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(MenuStyle.INK, 0.13)
	bg.set_corner_radius_all(int(h / 2))
	var fg := StyleBoxFlat.new()
	fg.bg_color = color
	fg.set_corner_radius_all(int(h / 2))
	p.add_theme_stylebox_override("background", bg)
	p.add_theme_stylebox_override("fill", fg)
	return p

func _icon(a: Dictionary, px: float) -> Control:
	var circle := PanelContainer.new()
	var s := _box(Color(a["color"]))
	s.set_corner_radius_all(int(px))
	circle.add_theme_stylebox_override("panel", s)
	var img := Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" fill="#2e2418">%s</svg>' % a["icon"], BagUI.svg_scale(self, px, 24.0))
	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(img)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(px, px)
	circle.add_child(t)
	circle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return circle

func _fill() -> void:
	var s: PlayerState = player.state
	var u := MenuStyle.u(self)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", int(u * 4))
	_list.add_child(top)
	top.add_child(_label("Feid Level %d" % s.level, 5.0))
	var need := Stats.level_need(s.level)
	top.add_child(_bar(minf(1.0, float(s.xp) / need), Color("e7b04c"), u * 2.6))
	top.add_child(_label("%s / %s XP" % [Stats.short_number(s.xp), Stats.short_number(need)], 3.6))
	if GameFlow.editor:
		top.add_child(_label("Editor", 4.2))
		_editor_row()
	else:
		top.add_child(_label("Points: %d" % s.points, 4.2, Color(MenuStyle.INK, 1.0 if s.points > 0 else 0.6)))
	var data := GameData.of("progression")
	for a in data["attributes"]:
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _box(Color("efe1b8")))
		_list.add_child(row)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", int(u * 2))
		row.add_child(h)
		h.add_child(_icon(a, maxf(30.0, u * 7)))
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		var key: String = a["id"]
		var title := HBoxContainer.new()
		title.add_child(_label(a["name"], 4.4))
		title.add_child(_label(str(int(s.attr[key])), 3.5))
		title.add_child(_bar(float(s.attr[key]) / float(data["attr_max"]), Color(a["color"]), maxf(6.0, u * 1.6)))
		v.add_child(title)
		var d := _label(a["desc"], 2.7, Color(MenuStyle.INK, 0.72))
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(d)
		if key == "mag":
			v.add_child(_label("Max Mana %d · Regen %.1f/s" % [Stats.max_mana(s), Stats.mana_regen(s)], 2.7))
		var value := int(s.attr[key])
		var full := value >= int(data["attr_max"])
		if not GameFlow.editor:
			h.add_child(_round("+", full or s.points <= 0, func() -> bool: return Progression.spend_point(player, key)))
			continue
		for step in [1, 10, -1, -10]:
			var text: String = ("+" if step > 0 else "−") + (str(absi(step)) if absi(step) > 1 else "")
			var off: bool = full if step > 0 else value <= 0
			h.add_child(_round(text, off, _editor_step.bind(key, step)))

func _round(text: String, off: bool, action: Callable) -> Button:
	var u := MenuStyle.u(self)
	var b := _button(text, 6.0 if text.length() == 1 else 4.0)
	b.custom_minimum_size = Vector2(u * 8, u * 8)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.disabled = off
	b.pressed.connect(func() -> void:
		if action.call():
			screen.render())
	return b

func _editor_step(key: String, step: int) -> bool:
	Progression.editor_set(player, key, int(player.state.attr[key]) + step)
	return true

func _editor_row() -> void:
	var row := HBoxContainer.new()
	_list.add_child(row)
	var note := _label("Editor mode · points are free · saved apart from your game", 3.6, Color(MenuStyle.INK, 0.75))
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(note)
	var max_all := int(GameData.of("progression")["attr_max"])
	for pair in [["Max all", max_all], ["Reset all", 0]]:
		var b := _button(pair[0], 3.8)
		var v: int = pair[1]
		b.pressed.connect(func() -> void:
			for a in GameData.of("progression")["attributes"]:
				Progression.editor_set(player, a["id"], v)
			screen.render())
		row.add_child(b)

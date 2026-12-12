class_name CharacterScreen
extends Control
## The bag panel, "Attributes" tab (web renderAttrs): Feid Level, XP bar, points, and the 5 attributes with "+".
## The game is paused while it is open, like the web game. Bag and Books tabs are not built yet.

var player: Node
var _list: VBoxContainer

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open() -> void:
	visible = true
	get_tree().paused = true
	_render()

func close() -> void:
	visible = false
	get_tree().paused = false

## Web keys: Escape, I or Tab close the bag.
func _input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_ESCAPE or e.keycode == KEY_TAB or e.physical_keycode == KEY_I):
		close()
		get_viewport().set_input_as_handled()

func _label(text: String, size_u: float, color := MenuStyle.INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	l.add_theme_font_size_override("font_size", maxi(12, int(MenuStyle.u(self) * size_u)))
	l.add_theme_color_override("font_color", color)
	return l

func _box(bg: Color, border := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = MenuStyle.INK
	s.set_border_width_all(border)
	s.corner_radius_top_left = 12
	s.corner_radius_bottom_right = 12
	s.corner_radius_top_right = 4
	s.corner_radius_bottom_left = 4
	s.set_content_margin_all(6)
	return s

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

func _button(text: String, size_u: float) -> Button:
	var b := Button.new()
	b.text = text
	b.text_direction = Control.TEXT_DIRECTION_LTR   # "+10" must not flip on a Hebrew system
	b.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	b.add_theme_font_size_override("font_size", maxi(14, int(MenuStyle.u(self) * size_u)))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(c, MenuStyle.INK)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, _box(Color(MenuStyle.GOLD, 0.4 if st == "disabled" else 1.0)))
	return b

func _icon(a: Dictionary, px: float) -> Control:
	var circle := PanelContainer.new()
	var s := _box(Color(a["color"]))
	s.set_corner_radius_all(int(px))
	circle.add_theme_stylebox_override("panel", s)
	var img := Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" fill="#2e2418">%s</svg>' % a["icon"], 3.0)
	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(img)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(px, px)
	circle.add_child(t)
	circle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return circle

func _render() -> void:
	for c in get_children():
		c.queue_free()
	var u := MenuStyle.u(self)
	var shade := ColorRect.new()
	shade.color = Color(0.18, 0.14, 0.09, 0.45)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()   # web .ipanel: inset 3u 4u
	panel.add_theme_stylebox_override("panel", _box(MenuStyle.PAPER, 3))
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = u * 4
	panel.offset_right = -u * 4
	panel.offset_top = u * 3
	panel.offset_bottom = -u * 3
	var root := VBoxContainer.new()
	panel.add_child(root)
	var head := HBoxContainer.new()
	root.add_child(head)
	for tab in ["Bag", "Attributes", "Books"]:
		var b := _button(tab, 4.4)
		b.disabled = tab != "Attributes"
		head.add_child(b)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(gap)
	var x := _button("✕", 4.4)
	x.pressed.connect(close)
	head.add_child(x)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_fill()

func _fill() -> void:
	var s: PlayerState = player.state
	var u := MenuStyle.u(self)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", int(u * 4))
	_list.add_child(top)
	top.add_child(_label("Feid Level %d" % s.level, 5.0))
	var need := Stats.level_need(s.level)
	top.add_child(_bar(minf(1.0, float(s.xp) / need), Color("e7b04c"), u * 2.6))
	top.add_child(_label("%d / %d XP" % [s.xp, need], 3.6))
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
			_render())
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
			_render())
		row.add_child(b)

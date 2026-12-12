class_name BagUI
extends RefCounted
## Shared look of the bag panel (web .ipanel styles). u = 1% of the screen height.

const FILL := Color("efe1b8")
const SEL := Color("d9a441")

static func u(node: Node) -> float:
	return MenuStyle.u(node)

static func box(bg: Color, border := 2, pad := 6, line := MenuStyle.INK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = line
	s.set_border_width_all(border)
	s.corner_radius_top_left = 12
	s.corner_radius_bottom_right = 12
	s.corner_radius_top_right = 4
	s.corner_radius_bottom_left = 4
	s.set_content_margin_all(pad)
	return s

static func label(node: Node, text: String, size_u: float, color := MenuStyle.INK) -> Label:
	var l := Label.new()
	l.text = text
	l.text_direction = Control.TEXT_DIRECTION_LTR
	l.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	l.add_theme_font_size_override("font_size", maxi(12, int(u(node) * size_u)))
	l.add_theme_color_override("font_color", color)
	return l

static func paragraph(node: Node, text: String, size_u: float, color := MenuStyle.INK) -> Label:
	var l := label(node, text, size_u, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func button(node: Node, text: String, size_u: float, action := Callable(), bg := MenuStyle.GOLD) -> Button:
	var b := Button.new()
	b.text = text
	b.text_direction = Control.TEXT_DIRECTION_LTR   # "+10" must not flip on a Hebrew system
	b.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	b.add_theme_font_size_override("font_size", maxi(14, int(u(node) * size_u)))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(c, MenuStyle.INK)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, box(Color(bg, 0.4 if st == "disabled" else 1.0)))
	if action.is_valid():
		b.pressed.connect(action)
	return b

## A square slot or tile: an icon, optionally a count, a "Q" badge and a red "new" dot.
static func tile(px: float, id: String, selected: bool, action: Callable, empty := false) -> Button:
	var b := Button.new()
	b.layout_direction = Control.LAYOUT_DIRECTION_LTR   # or a Hebrew system mirrors what is inside
	b.custom_minimum_size = Vector2(px, px)
	b.focus_mode = Control.FOCUS_NONE
	var bg := Color(MenuStyle.INK, 0.05) if empty else (SEL if selected else FILL)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, box(bg, 3 if selected else 2, 0, Color(MenuStyle.INK, 0.35) if empty else MenuStyle.INK))
	b.disabled = empty
	if id != "":
		var t := TextureRect.new()
		t.texture = CrystalUI.icon(id)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.layout_direction = Control.LAYOUT_DIRECTION_LTR
		b.add_child(t)
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.offset_left = px * 0.14
		t.offset_top = px * 0.14
		t.offset_right = -px * 0.14
		t.offset_bottom = -px * 0.14
	if action.is_valid():
		b.pressed.connect(action)
	return b

static func badge(node: Node, b: Control, text: String, at: Vector2) -> void:
	var l := label(node, text, 3.6)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", MenuStyle.PAPER)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.layout_direction = Control.LAYOUT_DIRECTION_LTR
	b.add_child(l)
	l.offset_left = at.x
	l.offset_top = at.y

static func dot(b: Control, at: Vector2) -> void:
	var d := Panel.new()
	var s := box(Color("cf4b3a"), 2, 0)
	s.set_corner_radius_all(6)
	d.add_theme_stylebox_override("panel", s)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.layout_direction = Control.LAYOUT_DIRECTION_LTR
	b.add_child(d)
	d.offset_left = at.x
	d.offset_top = at.y
	d.offset_right = at.x + 12.0
	d.offset_bottom = at.y + 12.0

static func chip(node: Node, text: String, kind := "") -> Control:
	var p := PanelContainer.new()
	var s := box({"w": Color("f1c9b8"), "d": Color("c9dbd3"), "m": Color("f6d7a6")}.get(kind, MenuStyle.PAPER), 1, 2)
	s.set_corner_radius_all(20)
	s.content_margin_left = 8
	s.content_margin_right = 8
	p.add_theme_stylebox_override("panel", s)
	p.add_child(label(node, text, 3.2))
	return p

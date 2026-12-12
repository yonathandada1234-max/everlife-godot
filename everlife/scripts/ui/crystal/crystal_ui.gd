class_name CrystalUI
extends RefCounted
## Look of the web Crystal screen (cls.css): colours, boxes, labels, buttons, pips. u = screen height / 100.

const INK := Color("2e2418")
const TEXT := Color("f3e6c4")
const PARCH := Color("efe1b8")
const GOLD := Color("c9a46a")
const GREEN := Color("a6e36a")
const LILAC := Color("d9cfff")

static var _icons := {}   # kept: a texture drawn with draw_texture_rect() must stay loaded

static func icon(name: String) -> Texture2D:
	if not _icons.has(name):
		_icons[name] = load("res://assets/icons/%s.png" % name)
	return _icons[name]

static func box(bg: Color, border: Color, width := 2, big := 12, small := 4, pad := 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.corner_radius_top_left = big
	s.corner_radius_bottom_right = big
	s.corner_radius_top_right = small
	s.corner_radius_bottom_left = small
	s.set_content_margin_all(pad)
	return s

static func label(text: String, px: float, color := TEXT, title := false, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.text_direction = Control.TEXT_DIRECTION_LTR
	l.add_theme_font_override("font", MenuStyle.FONT_TITLE if title else MenuStyle.FONT_TEXT)
	l.add_theme_font_size_override("font_size", maxi(10, int(px)))
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func centered(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

## Web .cbt (primary = green button).
static func button(text: String, px: float, action: Callable, primary := false, disabled := false) -> Button:
	var b := Button.new()
	b.text = text
	b.text_direction = Control.TEXT_DIRECTION_LTR
	b.disabled = disabled
	b.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	b.add_theme_font_size_override("font_size", maxi(12, int(px)))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(c, INK)
	var bg := Color("a2d474") if primary else PARCH
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, box(Color(bg, 0.4 if st == "disabled" else 1.0), INK, 2))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(action)
	return b

## The round ‹ and ✕ buttons of the title bar.
static func round_button(text: String, px: float, action: Callable, diameter: float) -> Button:
	var b := button(text, px, action)
	var d := maxf(34.0, diameter)
	b.custom_minimum_size = Vector2(d, d)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var s := box(Color("3a2f55"), GOLD, 2, 100, 100, 0)
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, s)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, TEXT)
	return b

static func image(name: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = icon(name)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(px, px)
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func pips(rank: int, max_rank: int, u: float) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 3)
	for i in max_rank:
		var p := Panel.new()
		var s := box(GREEN if i < rank else Color("1d1830"), Color("d7f5b0") if i < rank else GOLD, 1, 20, 20, 0)
		p.add_theme_stylebox_override("panel", s)
		p.custom_minimum_size = Vector2(u * 2.4, u * 2.4)
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(p)
	return h

static func column(sep := 4) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func row(sep := 6) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

class_name MenuStyle
extends RefCounted
## Look of the web menu: fonts, colours and the paper button / card boxes. u = web "--u" = screen height / 100.

const INK := Color("2e2418")
const PAPER := Color("f3e8c6")
const GOLD := Color("d9a441")
const ICE := Color("8fd3df")
const FONT_TITLE := preload("res://assets/fonts/AmaticSC-Bold.ttf")   # web 'Amatic SC' 700
const FONT_TEXT := preload("res://assets/fonts/PatrickHand-Regular.ttf") # web 'Patrick Hand'

static func u(node: Control) -> float:
	var s := node.get_viewport_rect().size
	return minf(s.y / 100.0, s.x / 180.0)   # 1% of the height (web vh), but never so big that a squarer screen cuts the panels off

## Web .mb button box: 3px ink border, radius 16/4/16/4, hard shadow 3px 4px.
static func box(bg: Color, pad_x: float, pad_y: float, alpha := 1.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(bg, alpha)
	s.border_color = Color(INK, alpha)
	s.set_border_width_all(3)
	s.corner_radius_top_left = 16
	s.corner_radius_top_right = 4
	s.corner_radius_bottom_right = 16
	s.corner_radius_bottom_left = 4
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.shadow_color = Color(INK, alpha)
	s.shadow_size = 1
	s.shadow_offset = Vector2(3, 4)
	return s

static func button(text: String, bg: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.layout_direction = Control.LAYOUT_DIRECTION_LTR
	b.add_theme_font_override("font", FONT_TITLE)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(c, INK)
	b.set_meta("bg", bg)
	return b

## Sizes that depend on u (call again when the window is resized). big = main menu button, small = editor buttons.
static func size_button(b: Button, uu: float, font_u: float, min_w_u: float, pad_x_u: float, pad_y_u: float) -> void:
	b.add_theme_font_size_override("font_size", int(roundf(uu * font_u)))
	b.custom_minimum_size.x = uu * min_w_u
	var bg: Color = b.get_meta("bg")
	var a := 0.45 if b.disabled else 1.0
	for st in ["normal", "hover", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, box(bg, uu * pad_x_u, uu * pad_y_u, a))
	var pr := box(bg, uu * pad_x_u, uu * pad_y_u)
	pr.shadow_offset = Vector2(1, 1)   # web :active -> translate(2px,3px), shadow 1px 1px
	pr.expand_margin_left = 2
	pr.expand_margin_top = 3
	b.add_theme_stylebox_override("pressed", pr)

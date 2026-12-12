class_name AreaTitle
extends Control
## The name of the place, large across the middle, when you arrive (web showTitle, drawLoc).

const NAMES := {"forest": "Lostgreen", "frost": "Frostmore", "reaper": "Reaper’s Gate"}

var _text := ""
var _left := 0.0

func _ready() -> void:
	add_to_group("area_titles")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func show_title(area: String, delay := 0.0) -> void:
	_text = String(NAMES.get(area, area)).to_upper()
	_left = 3.5 + delay

func _process(dt: float) -> void:
	if _left > 0.0:
		_left -= dt
		queue_redraw()

func _draw() -> void:
	if _left <= 0.0:
		return
	var a := clampf(minf(_left * 1.2, (3.5 - _left) * 2.0), 0.0, 1.0)
	var font: Font = MenuStyle.FONT_TITLE
	var fs := int(roundf(size.y * 0.14))
	var at := Vector2(0, size.y * 0.45 + (font.get_ascent(fs) - font.get_descent(fs)) / 2.0)
	draw_string_outline(font, at, _text, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, 7, Color(Color("2e2418"), a))
	draw_string(font, at, _text, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, Color(Color("f3e8c6"), a))

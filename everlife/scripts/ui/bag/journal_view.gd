class_name JournalView
extends Control
## The open journal: two aged pages of first-person notes, ticked when done, split into spreads that fit.

signal laid_out(spreads: int)

const PAPER := Color("ecdcb4")
const EDGE := Color("b59a66")
const INK := Color("3a2a1c")
const TICK := Color("2f7a2f")

var entries: Array = []   # story.journal
var spread := 0
var _pages: Array = []    # each: [[text, done, height], ...]
var _fs := 14

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	resized.connect(_layout)
	_layout.call_deferred()

func _pad() -> float:
	return maxf(10.0, BagUI.u(self) * 2.0)

func _text_w() -> float:
	return maxf(40.0, size.x / 2.0 - _pad() * 2.0 - _fs * 1.6)

func _layout() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_fs = maxi(14, int(BagUI.u(self) * 4.0))
	var room := size.y - _pad() * 2.0 - _fs * 1.4   # the page number sits at the foot
	_pages = [[]]
	var used := 0.0
	for e in entries:
		var t := Journal.text(e[0])
		var h := MenuStyle.FONT_TEXT.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, _text_w(), _fs).y + _fs * 0.7
		if used + h > room and not _pages[-1].is_empty():
			_pages.append([])
			used = 0.0
		_pages[-1].append([t, e[1], h])
		used += h
	var n := int(ceilf(_pages.size() / 2.0))
	spread = clampi(spread, 0, n - 1)
	queue_redraw()
	laid_out.emit(n)

func _draw() -> void:
	var half := size.x / 2.0
	var pad := _pad()
	for side in 2:
		var r := Rect2(half * side, 0, half, size.y)
		draw_rect(r, PAPER)
		draw_rect(r.grow(-3), EDGE, false, 2.0)
		var at := spread * 2 + side
		if at >= _pages.size():
			continue
		var y := pad
		for e in _pages[at]:
			var x := r.position.x + pad
			var box := Rect2(x, y + _fs * 0.2, _fs * 0.9, _fs * 0.9)
			draw_rect(box, EDGE, false, 1.5)
			if e[1]:
				draw_polyline(PackedVector2Array([box.position + box.size * Vector2(0.1, 0.55), box.position + box.size * Vector2(0.42, 0.9), box.position + box.size * Vector2(1.15, -0.1)]), TICK, maxf(2.0, _fs * 0.16), true)
			draw_multiline_string(MenuStyle.FONT_TEXT, Vector2(x + _fs * 1.6, y + MenuStyle.FONT_TEXT.get_ascent(_fs)), e[0], HORIZONTAL_ALIGNMENT_LEFT, _text_w(), _fs, -1, INK, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND, TextServer.JUSTIFICATION_NONE, TextServer.DIRECTION_LTR)
			y += e[2]
		draw_string(MenuStyle.FONT_TEXT, Vector2(r.position.x, size.y - pad * 0.6), str(at + 1), HORIZONTAL_ALIGNMENT_CENTER, half, int(_fs * 0.8), Color(INK, 0.5))
	draw_line(Vector2(half, 0), Vector2(half, size.y), EDGE, 3.0)

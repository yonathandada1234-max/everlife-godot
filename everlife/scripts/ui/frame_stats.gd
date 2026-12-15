class_name FrameStats
extends Control
## Debug line at the top of the screen: frame time over the last 2 seconds (average, shortest, longest),
## how many frames took over 25 ms (a visible stutter), and the screen's refresh rate on the web.

const WINDOW := 2.0
const LONG_MS := 25.0

var _t := PackedFloat64Array()    # when each frame began, seconds
var _ms := PackedFloat32Array()   # how long it took
var _last := 0.0
var _hz := 0
var _line := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_dt: float) -> void:
	var now := Time.get_ticks_usec() / 1000000.0
	if _last > 0.0:
		_t.append(now)
		_ms.append((now - _last) * 1000.0)
	_last = now
	var cut := 0
	while cut < _t.size() and _t[cut] < now - WINDOW:
		cut += 1
	if cut > 0:
		_t = _t.slice(cut)
		_ms = _ms.slice(cut)
	if _hz == 0 and OS.has_feature("web") and now > 3.0:
		_hz = int(JavaScriptBridge.eval("window.everlifeHz || -1"))
	if Engine.get_process_frames() % 10 == 0:   # the text changes a few times a second, not every frame
		_line = _text()
		queue_redraw()

func _text() -> String:
	if _ms.is_empty():
		return ""
	var lo := 1e9
	var hi := 0.0
	var sum := 0.0
	var long := 0
	for m in _ms:
		lo = minf(lo, m)
		hi = maxf(hi, m)
		sum += m
		if m > LONG_MS:
			long += 1
	var s := "FPS %d   frame %.1f ms (min %.1f, max %.1f)   >25 ms: %d in 2 s" % [Engine.get_frames_per_second(), sum / _ms.size(), lo, hi, long]
	if _hz >= 30 and _hz <= 250:   # a real screen (a headless test browser reports nonsense)
		s += "   screen %d Hz" % _hz
	return s

func _draw() -> void:
	var f := ThemeDB.fallback_font
	var at := Vector2(0, 16)
	draw_string_outline(f, at, _line, HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, 3, Color(0, 0, 0, 0.6))
	draw_string(f, at, _line, HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Color(1, 1, 1, 0.9))

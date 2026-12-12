class_name IntroCutscene
extends Control
## Opening cutscene (web introPlay): black screen, intro video letterboxed ("contain"), plays once after New Game.
## Tap/click anywhere skips. "Tap to skip" fades in at the bottom-right after 1.2 s (to 55% over 1 s).
## It ends when the video ends, on error, or when playback stalls for 4.5 s -> the first world starts.

var _video: VideoStreamPlayer
var _hint: Label
var _done := false
var _t := 0.0
var _last_pos := -1.0
var _stall := 0.0

func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	if not ResourceLoader.exists(GameFlow.INTRO_VIDEO):
		push_warning("intro.ogv missing - skipping the intro (see CLAUDE.md / README for the conversion)")
		_end.call_deferred()
		return
	_video = VideoStreamPlayer.new()
	_video.stream = load(GameFlow.INTRO_VIDEO)
	_video.expand = true
	_video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video.finished.connect(_end)
	add_child(_video)
	_video.play()
	_hint = Label.new()
	_hint.text = "Tap to skip"
	_hint.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	_hint.add_theme_font_size_override("font_size", 18)
	_hint.add_theme_color_override("font_color", Color("e8dcc8"))
	_hint.modulate.a = 0.0
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint.offset_right = -18.0
	_hint.offset_bottom = -12.0
	add_child(_hint)

func _process(dt: float) -> void:
	if _done or _video == null:
		return
	_t += dt
	if _t > 1.2:   # web: setTimeout .55 opacity after 1.2 s, 1 s transition
		_hint.modulate.a = minf(0.55, (_t - 1.2) * 0.55)
	# web watchdog: no progress for 4.5 s -> end
	var pos := _video.get_stream_position()
	if pos != _last_pos:
		_last_pos = pos
		_stall = 0.0
	else:
		_stall += dt
		if _stall > 4.5:
			_end()

func _input(e: InputEvent) -> void:
	if _done:
		return
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
		get_viewport().set_input_as_handled()
		_end()

func _end() -> void:
	if _done:
		return
	_done = true
	if _video:
		_video.stop()
	GameFlow.go(get_tree(), GameFlow.WORLD)   # web: startPlay(false) = new game

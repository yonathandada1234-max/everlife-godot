class_name DialogBox
extends Control
## NPC dialog box. Style from the web game's #dlg: paper background, ink border, bottom-centre, max width 370.
## Usage: dialog.show_dialog("Bandit", "text", [["Label", Callable], ...]). Enemies pause while it is open.

static var is_open := false
static var speaker := ""
static var _since := 0
static var _length := 0.0

## Web talkAmt(): how far the speaker's mouth is open now (0 = shut). Follows the recorded voice when there is one.
static func talk_amount(names: Array) -> float:
	if not is_open or speaker not in names:
		return 0.0
	if Snd.voice.speaking():
		var l := Snd.voice.level()
		return 0.0 if l < 0.012 else minf(1.0, l * 8.0)
	if Time.get_ticks_msec() - _since > _length:
		return 0.0
	var t := Time.get_ticks_msec() / 1000.0
	return maxf(0.0, sin(t * 17.0) * 0.6 + sin(t * 7.3) * 0.5)

var _panel: PanelContainer
var _name: Label
var _text: Label
var _opts: HFlowContainer   # web #dop: flex-wrap

## Phones: the box is bigger so the words can be read (never wider than the screen).
static func k() -> float:
	return minf(Mobile.ui_k(), 1.4) if Mobile.on() else 1.0

func _ready() -> void:
	add_to_group("dialog")
	layout_direction = Control.LAYOUT_DIRECTION_LTR  # in-game text is English: never mirror (Hebrew system locale)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("f3e8c6")
	sb.border_color = Color("2e2418")
	sb.set_border_width_all(3)
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_right = 14
	sb.corner_radius_bottom_left = 4
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(0.18, 0.14, 0.09, 0.45)
	sb.shadow_offset = Vector2(3, 3)
	sb.shadow_size = 1
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.custom_minimum_size = Vector2(370 * k(), 0)
	_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_bottom = -8
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	_panel.add_child(v)
	_name = Label.new()
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_name.add_theme_font_size_override("font_size", int(12 * k()))
	_name.add_theme_color_override("font_color", Color(0.18, 0.14, 0.09, 0.7))
	v.add_child(_name)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(346 * k(), 0)
	_text.add_theme_font_size_override("font_size", int(15 * k()))
	_text.add_theme_color_override("font_color", Color("2e2418"))
	v.add_child(_text)
	_opts = HFlowContainer.new()
	_opts.add_theme_constant_override("h_separation", 6)
	_opts.add_theme_constant_override("v_separation", 6)
	_opts.custom_minimum_size.x = 346 * k()
	v.add_child(_opts)
	add_child(_panel)
	_panel.visible = false

func show_dialog(who: String, text: String, options: Array) -> void:
	Snd.say(who, text)
	is_open = true
	speaker = who
	_since = Time.get_ticks_msec()
	_length = minf(9000.0, 600.0 + text.length() * 55.0)
	_name.text = who
	_text.text = text
	for c in _opts.get_children():
		c.queue_free()
	for o in options:
		var b := Button.new()
		b.text = o[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if b.text.length() > 42:   # a long answer wraps on its own row
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size.x = 346 * k()
		b.add_theme_font_size_override("font_size", int(14 * k()))
		b.add_theme_color_override("font_color", Color("2e2418"))
		var nb := StyleBoxFlat.new()
		nb.bg_color = Color("d9a441")
		nb.border_color = Color("2e2418")
		nb.set_border_width_all(3)
		nb.corner_radius_top_left = 10
		nb.corner_radius_top_right = 3
		nb.corner_radius_bottom_right = 10
		nb.corner_radius_bottom_left = 3
		nb.content_margin_left = 8
		nb.content_margin_right = 8
		nb.content_margin_top = 4 * k()
		nb.content_margin_bottom = 4 * k()
		for s in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(s, nb)
		var cb: Callable = o[1]
		b.pressed.connect(cb)
		_opts.add_child(b)
		if _opts.get_child_count() == 1:
			b.grab_focus.call_deferred()
	_panel.visible = true

## The speaker was attacked mid-sentence: the talk ends at once (its answers and next lines never come).
static func interrupt(tree: SceneTree, who: String) -> void:
	if is_open and speaker == who:
		var d := tree.get_first_node_in_group("dialog") as DialogBox
		if d:
			d.close()

func close() -> void:
	Snd.voice.stop()
	is_open = false
	_panel.visible = false

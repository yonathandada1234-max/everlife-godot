class_name PauseMenu
extends Control
## The pause button at the top right and the "Paused" card (web #pm): Resume, Back to home.

const INK := Color("2e2418")

var player: Node
var _cover: Control = null

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 20

func is_open() -> bool:
	return _cover != null

func _center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("pause", Vector2(s.x - 36.0, 34.0), s)

func _input(e: InputEvent) -> void:
	var press: bool = (e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed)
	if press and not is_open() and not get_tree().paused and e.position.distance_to(_center()) < 30.0 * Mobile.ui_k():
		Snd.play("click")
		open()
		get_viewport().set_input_as_handled()

## Esc: the bag and the class screen take it first; otherwise it pauses and resumes.
func _unhandled_key_input(e: InputEvent) -> void:
	if not (e.pressed and not e.echo and e.keycode == KEY_ESCAPE):
		return
	if get_children().any(func(c): return c is LayoutEditor):
		return
	if is_open():
		close()
	elif not get_tree().paused:
		open()
	get_viewport().set_input_as_handled()

func open() -> void:
	get_tree().paused = true
	SaveManager.request(get_tree())
	_cover = ColorRect.new()
	_cover.color = Color(INK, 0.45)
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_cover)
	var mid := CenterContainer.new()
	mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cover.add_child(mid)
	var u := MenuStyle.u(self)
	var card := PanelContainer.new()
	var box := MenuStyle.box(MenuStyle.PAPER, u * 6.0, u * 4.0)
	box.set_corner_radius_all(18)
	box.corner_radius_top_right = 5
	box.corner_radius_bottom_left = 5
	card.add_theme_stylebox_override("panel", box)
	mid.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(u * 3.0))
	card.add_child(v)
	_build(v)

func _build(v: VBoxContainer) -> void:
	var u := MenuStyle.u(self)
	v.add_theme_constant_override("separation", int(u * 3.0))
	v.add_child(_title("Paused"))
	for entry in [["Resume", MenuStyle.GOLD, close], ["Settings", MenuStyle.PAPER, _settings.bind(v)], ["Back to home", MenuStyle.PAPER, _home]]:
		var b := MenuStyle.button(entry[0], entry[1])
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		MenuStyle.size_button(b, u, 7.0, 40.0, 4.0, 0.8)
		b.pressed.connect(entry[2])
		v.add_child(b)

func _settings(v: VBoxContainer) -> void:
	for c in v.get_children():
		c.queue_free()
	var u := MenuStyle.u(self)
	v.add_theme_constant_override("separation", int(u * 1.6))   # tighter, so the card never touches the screen's edges
	v.add_child(_title("Settings"))
	v.add_child(SoundSettings.new(u))
	v.add_child(QualitySettings.new(u))
	var layout := MenuStyle.button("Controls layout", MenuStyle.PAPER)
	layout.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	MenuStyle.size_button(layout, u, 7.0, 40.0, 4.0, 0.8)
	layout.pressed.connect(_layout)
	v.add_child(layout)
	var back := MenuStyle.button("Back", MenuStyle.GOLD)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	MenuStyle.size_button(back, u, 7.0, 40.0, 4.0, 0.8)
	back.pressed.connect(func():
		for c in v.get_children():
			c.queue_free()
		_build(v))
	v.add_child(back)

## Web ledOpen / ledClose: the card steps aside while the buttons are being arranged.
func _layout() -> void:
	_cover.visible = false
	var editor := LayoutEditor.new()
	add_child(editor)
	editor.done.connect(func() -> void:
		editor.queue_free()
		_cover.visible = true)

func _title(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", MenuStyle.FONT_TITLE)
	l.add_theme_font_size_override("font_size", int(MenuStyle.u(self) * 11.0))
	l.add_theme_color_override("font_color", INK)
	return l

func close() -> void:
	if _cover:
		_cover.queue_free()
		_cover = null
	get_tree().paused = false

func _home() -> void:
	SaveManager.request(get_tree())
	_leave.call_deferred()

func _leave() -> void:
	Snd.voice.stop()
	get_tree().paused = false
	DialogBox.is_open = false
	GameFlow.go(get_tree(), GameFlow.HOME)

func _paint() -> void:
	var c := _center()
	ControlLayout.scale_around(_batch, c, Mobile.ui_k())
	_batch.draw_circle(c, 20.0, Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.9))
	_batch.draw_arc(c, 20.0, 0, TAU, 32, INK, 3.5)
	_batch.draw_rect(Rect2(c.x - 7, c.y - 8, 5, 16), INK)
	_batch.draw_rect(Rect2(c.x + 2, c.y - 8, 5, 16), INK)

class_name SoundSettings
extends VBoxContainer
## The three volume bars of the web Settings screen (step 5%). Used by the pause menu and the home screen.

const INK := Color("2e2418")

func _init(u: float) -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	add_theme_constant_override("separation", int(u * 2.0))
	for row in [["master", "Master Volume"], ["music", "Music"], ["snd", "Sounds"]]:
		add_child(_row(u, row[0], row[1]))

func _row(u: float, key: String, title: String) -> Control:
	var h := HBoxContainer.new()
	h.layout_direction = Control.LAYOUT_DIRECTION_LTR
	h.add_theme_constant_override("separation", int(u * 3.0))
	var l := Label.new()
	l.text = title
	l.custom_minimum_size.x = u * 30.0
	l.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	l.add_theme_font_size_override("font_size", int(u * 5.0))
	l.add_theme_color_override("font_color", INK)
	h.add_child(l)
	var s := HSlider.new()
	s.layout_direction = Control.LAYOUT_DIRECTION_LTR
	s.name = key
	s.max_value = 100
	s.step = 5
	s.value = roundf(Snd.values[key] * 100.0)
	s.custom_minimum_size = Vector2(u * 45.0, u * 8.0)   # tall enough for a finger
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(INK, 0.3)
	groove.set_corner_radius_all(5)
	groove.content_margin_top = 5
	groove.content_margin_bottom = 5
	s.add_theme_stylebox_override("slider", groove)
	var filled := groove.duplicate()
	filled.bg_color = MenuStyle.GOLD
	s.add_theme_stylebox_override("grabber_area", filled)
	s.add_theme_stylebox_override("grabber_area_highlight", filled)
	s.value_changed.connect(func(v): Snd.set_volume(key, v / 100.0))
	if key == "snd":
		s.drag_ended.connect(func(_changed): Snd.play("pick_luz"))
	h.add_child(s)
	return h

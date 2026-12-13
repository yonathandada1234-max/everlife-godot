class_name HomeScreen
extends Control
## The home screen. Port of the web #home: background video, logo, then the menu on the right:
## Continue, New Game, Settings, Editor Mode, Editor · Continue. New Game with a save asks first
## ("Starting a new game will erase your saved progress. Continue?").
## Buttons only choose where to go (GameFlow); nothing here touches players or worlds.

const LOGO := preload("res://assets/ui/logo.webp")

var _menu: VBoxContainer
var _confirm: PanelContainer
var _holder: MarginContainer
var b_cont: Button
var b_new: Button
var b_set: Button
var b_ed: Button
var b_edc: Button
var _logo: TextureRect
var _logo_box: Control

func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(HomeBackground.new())
	_holder = MarginContainer.new()
	_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_holder)
	var right := HBoxContainer.new()   # web: #home is flex, justify-content flex-end, align center
	right.alignment = BoxContainer.ALIGNMENT_END
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holder.add_child(right)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(col)
	_menu = VBoxContainer.new()
	_menu.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_menu)
	_logo = TextureRect.new()
	_logo.texture = LOGO
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo_box = Control.new()   # web: logo margin -u top, -2u bottom
	_logo_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo_box.add_child(_logo)
	_menu.add_child(_logo_box)
	b_cont = _add("Continue", MenuStyle.PAPER)
	b_new = _add("New Game", MenuStyle.PAPER)
	b_set = _add("Settings", MenuStyle.PAPER)
	b_ed = _add("Editor Mode", MenuStyle.ICE)
	b_edc = _add("Editor · Continue", MenuStyle.ICE)
	b_cont.pressed.connect(_on_continue)
	b_new.pressed.connect(_on_new)
	b_set.pressed.connect(_on_settings.bind(col))
	b_ed.pressed.connect(_on_editor)
	b_edc.pressed.connect(_on_editor_continue)
	_build_confirm(col)
	get_viewport().size_changed.connect(_apply_sizes)
	_refresh()

func _add(text: String, bg: Color) -> Button:
	var b := MenuStyle.button(text, bg)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_menu.add_child(b)
	return b

func _build_confirm(col: VBoxContainer) -> void:
	_confirm = PanelContainer.new()
	_confirm.visible = false
	col.add_child(_confirm)
	var v := VBoxContainer.new()
	v.name = "VBoxContainer"
	_confirm.add_child(v)
	var p := Label.new()
	p.name = "Msg"
	p.text = "Starting a new game will erase your saved progress. Continue?"
	p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	p.add_theme_color_override("font_color", MenuStyle.INK)
	v.add_child(p)
	var row := HBoxContainer.new()
	row.name = "Row"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	var yes := MenuStyle.button("Yes, new game", MenuStyle.GOLD)
	var no := MenuStyle.button("Cancel", MenuStyle.PAPER)
	yes.name = "Yes"
	no.name = "No"
	row.add_child(yes)
	row.add_child(no)
	yes.pressed.connect(_start_intro)
	no.pressed.connect(_refresh)

## web refreshHome(): Continue is disabled without a save; the primary (gold) button is Continue with a save, else New Game.
func _refresh() -> void:
	var has := GameFlow.has_save()
	_confirm.visible = false
	_menu.visible = true
	b_cont.disabled = not has
	b_edc.disabled = not (has or SaveStore.has(true))
	b_cont.set_meta("bg", MenuStyle.GOLD if has else MenuStyle.PAPER)
	b_new.set_meta("bg", MenuStyle.PAPER if has else MenuStyle.GOLD)
	_apply_sizes()
	(b_cont if has else b_new).grab_focus.call_deferred()

func _apply_sizes() -> void:
	var u := MenuStyle.u(self)
	var vw := get_viewport_rect().size.x
	var m := int(maxf(vw * 0.05, u * 14.0))   # web margin-right: max(5vw, u*14)
	_holder.add_theme_constant_override("margin_right", m)
	_menu.add_theme_constant_override("separation", int(u * 2.2))
	var lh := u * 36.0   # web: height u*36, width auto
	var lw := lh * LOGO.get_width() / LOGO.get_height()
	_logo.size = Vector2(lw, lh)
	_logo.position = Vector2(0, -u)
	_logo_box.custom_minimum_size = Vector2(lw, lh - u * 3.0)
	_logo_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for b in [b_cont, b_new, b_set]:
		MenuStyle.size_button(b, u, 8.0, 50.0, 4.0, 0.8)
	for b in [b_ed, b_edc]:   # web: #hmain .mb.ed {font-size 4.4u; min-width 0; opacity .75}
		MenuStyle.size_button(b, u, 4.4, 0.0, 4.0, 0.8)
		b.modulate.a = 0.75
	var card := MenuStyle.box(MenuStyle.PAPER, u * 6.0, u * 4.0)
	card.set_corner_radius_all(18)
	card.corner_radius_top_right = 5
	card.corner_radius_bottom_left = 5
	card.shadow_color = Color(MenuStyle.INK, 0.6)
	card.shadow_offset = Vector2(4, 5)
	_confirm.add_theme_stylebox_override("panel", card)
	_confirm.custom_minimum_size.x = minf(vw * 0.9, 520.0) if _confirm.visible else 0.0
	var msg: Label = _confirm.get_node("VBoxContainer/Msg")
	msg.add_theme_font_size_override("font_size", int(u * 5.8))
	msg.custom_minimum_size.x = minf(vw * 0.9, 520.0) - u * 12.0
	_confirm.get_node("VBoxContainer").add_theme_constant_override("separation", int(u * 4.0))
	var row: HBoxContainer = _confirm.get_node("VBoxContainer/Row")
	row.add_theme_constant_override("separation", int(u * 2.0))
	for b in [row.get_node("Yes"), row.get_node("No")]:
		MenuStyle.size_button(b, u, 7.0, 40.0, 4.0, 0.8)

## web bSet: the volume settings over the home screen.
func _on_settings(col: VBoxContainer) -> void:
	var u := MenuStyle.u(self)
	_menu.visible = false
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", MenuStyle.box(MenuStyle.PAPER, u * 6.0, u * 4.0))
	col.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(u * 3.0))
	card.add_child(v)
	var title := Label.new()
	title.text = "Settings"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", MenuStyle.FONT_TITLE)
	title.add_theme_font_size_override("font_size", int(u * 11.0))
	title.add_theme_color_override("font_color", MenuStyle.INK)
	v.add_child(title)
	v.add_child(SoundSettings.new(u))
	v.add_child(QualitySettings.new(u))
	var back := MenuStyle.button("Back", MenuStyle.GOLD)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	MenuStyle.size_button(back, u, 7.0, 40.0, 4.0, 0.8)
	back.pressed.connect(func():
		card.queue_free()
		_refresh())
	v.add_child(back)

func _on_continue() -> void:
	if GameFlow.has_save():
		GameFlow.editor = false
		GameFlow.start_mode = "continue"
		GameFlow.go(get_tree(), GameFlow.WORLD)

func _on_new() -> void:
	if GameFlow.has_save():
		_menu.visible = false
		_confirm.visible = true
		_apply_sizes()
		_confirm.get_node("VBoxContainer/Row/No").grab_focus.call_deferred()
	else:
		_start_intro()

func _start_intro() -> void:
	GameFlow.editor = false
	GameFlow.start_mode = "new"   # the old save is erased when the world opens (web startPlay)
	GameFlow.go(get_tree(), GameFlow.INTRO)

func _on_editor_continue() -> void:
	if GameFlow.has_save() or SaveStore.has(true):
		GameFlow.editor = true
		GameFlow.start_mode = "continue"
		GameFlow.go(get_tree(), GameFlow.WORLD)

func _on_editor() -> void:
	GameFlow.editor = true
	GameFlow.start_mode = "new"
	GameFlow.go(get_tree(), GameFlow.WORLD)   # web: startPlay(false,true), no intro (web EDIT = true)

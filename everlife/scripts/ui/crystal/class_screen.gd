class_name ClassScreen
extends Control
## The Crystal (web #crys): frame, title bar, back / close, and which view is shown. The game is paused while open.
## Views: paths (all classes), one class, one ability. Each view is built by its own script.

var player: Node
var view := "main"
var class_id := "druid"
var ability_id := ""
var message := ""
var _scroll: ScrollContainer
var _scroll_key := ""

func _ready() -> void:
	add_to_group("class_screens")
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func u() -> float:
	return get_viewport_rect().size.y / 100.0

func state() -> PlayerState:
	return player.state

func open() -> void:
	Snd.play("ward")
	visible = true
	view = "reveal" if RevealView.wanted(state()) else "main"
	message = ""
	get_tree().paused = true
	render()

func close() -> void:
	visible = false
	SaveManager.request(get_tree())
	get_tree().paused = false

func go(v: String) -> void:
	view = v
	render()

func back() -> void:
	go("cls" if view == "ab" else "main")

func _input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()

func render() -> void:
	var key := "%s/%s/%s" % [view, class_id, ability_id]
	var keep := _scroll.scroll_vertical if _scroll != null and key == _scroll_key else 0
	_scroll_key = key
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var U := u()
	var shade := ColorRect.new()
	shade.color = Color(12 / 255.0, 8 / 255.0, 24 / 255.0, 0.62)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", CrystalUI.box(Color("2a2145"), CrystalUI.INK, 3, 22, 6, 4))
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var wide := view != "main" and view != "reveal"
	var mx := U * (5.0 if wide else 12.0)
	var my := U * (2.5 if wide else 3.0)
	panel.offset_left = mx
	panel.offset_right = -mx
	panel.offset_top = my
	panel.offset_bottom = -my
	var root := CrystalUI.column(2)
	panel.add_child(root)
	var head_pad := MarginContainer.new()
	for side in ["margin_left", "margin_right"]:
		head_pad.add_theme_constant_override(side, int(U * 3.5))
	var head := CrystalUI.row(int(U * 2))
	head_pad.add_child(head)
	root.add_child(head_pad)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["margin_left", "margin_right"]:
		pad.add_theme_constant_override(side, int(U * 3))
	_scroll.add_child(pad)
	var body := CrystalUI.column(int(U * 1.6))
	pad.add_child(body)
	root.add_child(_scroll)
	var title := "The Crystal"
	match view:
		"reveal":
			RevealView.build(self, body)
		"main":
			PathsView.build(self, body)
		"cls":
			title = ClassRules.class_def(class_id)["n"]
			ClassView.build(self, body)
		"ab":
			title = ClassRules.ability(ability_id)["n"]
			AbilityView.build(self, body)
	if view == "cls" or view == "ab":
		head.add_child(CrystalUI.round_button("‹", U * 6, back, U * 10))
	var t := CrystalUI.label(title, U * 8.5, Color("f6e7b8"), true)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	head.add_child(CrystalUI.round_button("✕", U * 4.6, close, U * 10))
	_scroll.set_deferred("scroll_vertical", keep)

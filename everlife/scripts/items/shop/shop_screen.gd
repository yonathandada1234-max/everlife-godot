class_name ShopScreen
extends Control
## The shop panel (web #shop). The game is paused while it is open.

var _vendor: GDScript = ShopData   # ShopData (Bambi) or MerchantData
var _player: Node
var _story: StoryState
var _message := ""
var _greeted := -1.0e9

func _ready() -> void:
	add_to_group("shop")
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open(player: Node, story: StoryState, vendor: GDScript = ShopData) -> void:
	if vendor != _vendor:
		_greeted = -1.0e9
	_vendor = vendor
	_player = player
	_story = story
	_message = ""
	_vendor.restock(story)
	visible = true
	get_tree().paused = true
	_render()
	var now := Time.get_ticks_msec() / 1000.0
	if now - _greeted > 90.0:   # web: the greeting at most every 90 s
		_greeted = now
		_speak(_vendor.greeting())

func close() -> void:
	Snd.voice.stop()
	Snd.voice.process_mode = Node.PROCESS_MODE_PAUSABLE
	visible = false
	get_tree().paused = false
	SaveManager.request(get_tree())

## Bambi's voice goes on while the game is paused.
func _speak(text: String) -> void:
	Snd.voice.process_mode = Node.PROCESS_MODE_ALWAYS
	if _vendor == ShopData:   # only Bambi has a recorded voice
		Snd.say("Bambi", text)

func _input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()

func _buy(row: Dictionary) -> void:
	_message = _vendor.buy(_player, _story, row)
	Snd.play("click")
	_render()
	_speak(_message)

func _icon(id: String, size_px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = CrystalUI.icon(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size_px, size_px)
	return t

func _render() -> void:
	for c in get_children():
		c.queue_free()
	var u := BagUI.u(self)
	var shade := ColorRect.new()
	shade.color = Color(0.18, 0.14, 0.09, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()   # web .spanel: inset 5u 14u
	panel.add_theme_stylebox_override("panel", BagUI.box(MenuStyle.PAPER, 3))
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = u * 14
	panel.offset_right = -u * 14
	panel.offset_top = u * 5
	panel.offset_bottom = -u * 5
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", int(u))
	panel.add_child(root)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", int(u * 2))
	root.add_child(head)
	var title := BagUI.label(self, _vendor.title(), 5.5)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(_icon("luz", u * 6))
	head.add_child(BagUI.label(self, str(_player.state.bag.count("luz")), 4.6))
	head.add_child(BagUI.close_button(self, close))
	var msg := BagUI.label(self, _message if _message != "" else _vendor.greeting(), 3.4)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(msg)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", int(u))
	scroll.add_child(list)
	for row in _vendor.rows(_player, _story):
		list.add_child(_row(row, u))
	TouchPass.apply(list)

func _row(row: Dictionary, u: float) -> Control:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", BagUI.box(BagUI.FILL, 2))
	box.modulate.a = 1.0 if row["ok"] else 0.6
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", int(u * 3))
	box.add_child(line)
	line.add_child(_icon(row.get("icon", row["id"]), u * 11))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	info.add_child(BagUI.label(self, row["n"], 4.6))
	info.add_child(BagUI.label(self, row["info"], 3.2, Color(MenuStyle.INK, 0.8)))
	line.add_child(info)
	line.add_child(_icon("luz", u * 6))
	line.add_child(BagUI.label(self, str(int(row["price"])), 4.6))
	var rich: bool = row["ok"] and _player.state.bag.count("luz") >= int(row["price"])
	var b := BagUI.button(self, "Buy" if row["ok"] else String(row["sold"]), 4.6, _buy.bind(row), MenuStyle.GOLD if rich else MenuStyle.PAPER)
	b.disabled = not row["ok"]
	b.custom_minimum_size.x = u * 18
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(b)
	return box

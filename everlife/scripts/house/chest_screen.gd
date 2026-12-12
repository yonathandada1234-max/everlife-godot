class_name ChestScreen
extends Control
## The crafting panel (web #chest, renderChest, chestMatch). Put things in; if they match a recipe
## exactly, the chest makes it. Closing gives back whatever is still inside.

var _player: Node
var _in := {}          # what lies in the chest
var _message := ""

static var _data: Dictionary

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/recipes.json"))
	return _data

func _ready() -> void:
	add_to_group("chest_screen")
	process_mode = Node.PROCESS_MODE_ALWAYS
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open(player: Node) -> void:
	_player = player
	get_tree().paused = true
	_render()

func close() -> void:
	var bag: Inventory = _player.state.bag
	for id in _in:
		bag.counts[id] = bag.count(id) + _in[id]
	_in = {}
	get_tree().paused = false
	SaveManager.request(get_tree())
	get_parent().queue_free()

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()

func _recipe() -> Dictionary:
	var keys: Array = _in.keys().filter(func(k): return _in[k] > 0)
	if keys.is_empty():
		return {}
	for r in data()["recipes"]:
		var need: Dictionary = r["need"]
		if need.size() == keys.size() and keys.all(func(k): return need.has(k) and int(need[k]) == _in[k]):
			return r
	return {}

func _put(id: String) -> void:
	var bag: Inventory = _player.state.bag
	if bag.count(id) <= 0:
		return
	bag.counts[id] = bag.count(id) - 1
	_in[id] = _in.get(id, 0) + 1
	_message = ""
	Snd.play("pick")
	_render()

func _take(id: String) -> void:
	var bag: Inventory = _player.state.bag
	_in[id] -= 1
	bag.counts[id] = bag.count(id) + 1
	_message = ""
	_render()

func _craft(out: String) -> void:
	var bag: Inventory = _player.state.bag
	_in = {}
	bag.counts[out] = bag.count(out) + 1
	bag.fresh[out] = true
	_message = "The chest hums and glows. A %s is waiting for you." % ItemData.title(out)
	Snd.play("zap")
	SaveManager.request(get_tree())
	_render()

func _tile(u: float, id: String, n: int, action: Callable) -> Control:
	var b := Button.new()
	b.custom_minimum_size = Vector2(u * 16, u * 16)
	b.focus_mode = Control.FOCUS_NONE
	b.name = id if id != "" else "empty"
	for s in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(s, BagUI.box(BagUI.FILL if id != "" else Color(BagUI.FILL, 0.35), 2, 10))
	if id == "":
		b.disabled = true
		return b
	b.tooltip_text = ItemData.title(id)
	var icon := TextureRect.new()
	icon.texture = CrystalUI.icon(id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(u * 1.5))
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(icon)
	var count := BagUI.label(self, str(n), 3.6)
	count.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, int(u))
	count.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	count.grow_vertical = Control.GROW_DIRECTION_BEGIN
	b.add_child(count)
	b.pressed.connect(action)
	return b

func _column(parent: Control, u: float, title: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", int(u * 2))
	parent.add_child(col)
	col.add_child(BagUI.label(self, title, 4.4, Color(MenuStyle.INK, 0.75)))
	return col

func _grid(parent: Control, u: float) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", int(u * 2))
	g.add_theme_constant_override("v_separation", int(u * 2))
	parent.add_child(g)
	return g

func _render() -> void:
	for c in get_children():
		c.queue_free()
	var u := BagUI.u(self)
	var shade := ColorRect.new()
	shade.color = Color(0.18, 0.14, 0.09, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()   # web .cpanel: inset 5u 14u
	panel.add_theme_stylebox_override("panel", BagUI.box(MenuStyle.PAPER, 3, int(u * 3)))
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = u * 14
	panel.offset_right = -u * 14
	panel.offset_top = u * 5
	panel.offset_bottom = -u * 5
	var root := VBoxContainer.new()
	panel.add_child(root)
	var head := HBoxContainer.new()
	root.add_child(head)
	var title := BagUI.label(self, "Crafting Chest", 5.5)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(BagUI.button(self, "✕", 4.4, close))
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", int(u * 5))
	root.add_child(body)

	var bag: Inventory = _player.state.bag
	var mine := _grid(_column(body, u, "Your things"), u)
	var shown := 0
	for id in data()["materials"]:
		if bag.count(id) > 0:
			shown += 1
			mine.add_child(_tile(u, id, bag.count(id), _put.bind(id)))
	for i in range(shown, 8):
		mine.add_child(_tile(u, "", 0, Callable()))

	var right := PanelContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_stylebox_override("panel", BagUI.box(Color(120 / 255.0, 96 / 255.0, 190 / 255.0, 0.10), 2, int(u * 2.5), Color(106 / 255.0, 79 / 255.0, 192 / 255.0, 0.45)))
	body.add_child(right)
	var col := _column(right, u, "In the chest")
	var inside := _grid(col, u)
	var k := 0
	for id in data()["materials"]:
		if _in.get(id, 0) > 0:
			k += 1
			inside.add_child(_tile(u, id, _in[id], _take.bind(id)))
	for i in range(k, 4):
		inside.add_child(_tile(u, "", 0, Callable()))

	var res := VBoxContainer.new()
	res.size_flags_vertical = Control.SIZE_EXPAND_FILL
	res.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(res)
	var r := _recipe()
	if r.is_empty():
		var msg := BagUI.label(self, _message if _message != "" else ("Nothing stirs inside." if k else "The chest is empty."), 3.8, Color(MenuStyle.INK, 0.6))
		msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		res.add_child(msg)
	else:
		var line := HBoxContainer.new()
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		res.add_child(line)
		var icon := TextureRect.new()
		icon.texture = CrystalUI.icon(r["out"])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(u * 14, u * 14)
		line.add_child(icon)
		line.add_child(BagUI.label(self, ItemData.title(r["out"]), 5.0))
		var go := BagUI.button(self, "Craft", 4.6, _craft.bind(r["out"]))
		go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		res.add_child(go)

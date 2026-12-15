class_name CharacterScreen
extends Control
## The bag panel (web #inv): frame, the Bag / Attributes / Books / Class tabs and the close button.
## Each tab is built by its own script. The game is paused while it is open, like the web game.

var player: Node
var tab := "Bag"
var item := ""        # what is selected in the bag (web SEL)
var book := ""        # the book being read, "" = the shelf
var book_page := 0
var class_pick := ""   # the ability opened in the Class tab
var last_tap := {"id": "", "t": 0}   # for the double tap (the tab is rebuilt after every tap)
var _bag: BagTab = null

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open() -> void:
	visible = true
	get_tree().paused = true
	tab = "Bag"
	book = ""
	_bag = null
	render()

func close() -> void:
	visible = false
	get_tree().paused = false
	SaveManager.request(get_tree())

## Web keys: Escape, I or Tab close the bag.
func _input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_ESCAPE or e.keycode == KEY_TAB or e.physical_keycode == KEY_I):
		close()
		get_viewport().set_input_as_handled()

func _show_tab(name: String) -> void:
	tab = name
	book = ""
	render()

func render() -> void:
	var message := ""
	if is_instance_valid(_bag):
		item = _bag.selected
		message = _bag.message
	for c in get_children():
		c.queue_free()
	_bag = null
	var u := BagUI.u(self)
	var shade := ColorRect.new()
	shade.color = Color(0.18, 0.14, 0.09, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()   # web .ipanel: inset 3u 4u
	panel.add_theme_stylebox_override("panel", BagUI.box(MenuStyle.PAPER, 3))
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = u * 4
	panel.offset_right = -u * 4
	panel.offset_top = u * 3
	panel.offset_bottom = -u * 3
	var root := VBoxContainer.new()
	panel.add_child(root)
	var head := HBoxContainer.new()
	root.add_child(head)
	var tabs := ["Bag", "Attributes", "Books"]
	if not player.state.classes.unlocked.is_empty():   # web: the Class tab appears once you have a path
		tabs.append("Class")
	for name in tabs:
		var b := BagUI.button(self, name, 4.4, _show_tab.bind(name), MenuStyle.GOLD if name == tab else MenuStyle.PAPER)
		if name == "Attributes" and player.state.points > 0:
			BagUI.dot(b, Vector2(-4, -4))
		head.add_child(b)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(gap)
	var world := get_tree().get_first_node_in_group("worlds")
	if world and world.story.clock < player.state.rested_until:   # web STATS(): the Rested status
		var left := int(ceilf(player.state.rested_until - world.story.clock))
		head.add_child(BagUI.label(self, "Rested +10%% · %dm" % left, 3.4, Color("5a6fb0")))
	var clock := ClockWidget.new()
	clock.screen = self
	head.add_child(clock)
	head.add_child(BagUI.close_button(self, close))
	match tab:
		"Bag":
			_bag = BagTab.new()
			_bag.screen = self
			_bag.selected = item
			_bag.message = message
			root.add_child(_bag)
		"Attributes":
			var a := AttributesTab.new()
			a.screen = self
			root.add_child(a)
		"Class":
			var ct := ClassTab.new()
			ct.screen = self
			ct.picked = class_pick
			root.add_child(ct)
		"Books":
			var books := BooksTab.new()
			books.screen = self
			books.reading = book
			books.page = book_page
			root.add_child(books)

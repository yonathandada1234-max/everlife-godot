class_name BooksTab
extends VBoxContainer
## The "Books" tab (web renderBooks / readBook): the shelf, and an open book of two pages.

var screen: CharacterScreen
var reading := ""
var page := 0

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if reading == "":
		_shelf()
	elif reading == "journal":
		_read_journal()
	else:
		_read()

func _open(id: String, at := 0) -> void:
	screen.book = id
	screen.book_page = at
	screen.render()

func _shelf() -> void:
	var u := BagUI.u(self)
	var books: Dictionary = ItemData.db()["books"]
	var own := ["journal"] + books.keys().filter(func(k): return screen.player.state.bag.books.has(k))   # the journal is always yours
	for row in 2:
		var shelf := HBoxContainer.new()
		shelf.custom_minimum_size = Vector2(0, u * 24)
		shelf.add_theme_constant_override("separation", int(u * 1.5))
		add_child(shelf)
		for i in 10:
			var h := (78 + (i * 37 % 5) * 5 if row == 0 else 80 + (i * 53 % 4) * 5) / 100.0
			var spine: Control
			if row == 0 and i < own.size():
				var b: Dictionary = books.get(own[i], {"t": "Journal", "col": "#6b4a2a"})
				var btn := BagUI.button(self, b["t"].replace("craft", "-\ncraft"), 2.6, _open.bind(own[i]), Color(b["col"]))
				for c in ["font_color", "font_hover_color", "font_pressed_color"]:
					btn.add_theme_color_override(c, Color("f6e2b4"))
				spine = btn
			else:
				spine = Panel.new()
				spine.add_theme_stylebox_override("panel", BagUI.box(Color(MenuStyle.INK, 0.04), 2, 0, Color(MenuStyle.INK, 0.32)))
			spine.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			spine.size_flags_vertical = Control.SIZE_SHRINK_END
			spine.custom_minimum_size = Vector2(0, u * 22 * (1.0 if row == 0 and i < own.size() else h))
			shelf.add_child(spine)
		var plank := ColorRect.new()
		plank.color = Color("8a6a44")
		plank.custom_minimum_size = Vector2(0, u * 1.8)
		add_child(plank)

func _read_journal() -> void:
	var story: StoryState = get_tree().get_first_node_in_group("worlds").story
	Journal.sync(story)
	var view := JournalView.new()
	view.entries = story.journal
	view.spread = page
	add_child(view)
	var nav := HBoxContainer.new()
	add_child(nav)
	nav.add_child(BagUI.button(self, "‹ Shelf", 4.0, _open.bind(""), MenuStyle.PAPER))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_child(gap)
	var back := BagUI.button(self, "‹", 6.0, func() -> void: _open("journal", view.spread - 1), MenuStyle.PAPER)
	var on := BagUI.button(self, "›", 6.0, func() -> void: _open("journal", view.spread + 1), MenuStyle.PAPER)
	for b in [back, on]:
		b.custom_minimum_size.x = BagUI.u(self) * 12   # a thumb-sized target
		b.disabled = true
		nav.add_child(b)
	view.laid_out.connect(func(n: int) -> void:
		back.disabled = view.spread <= 0
		on.disabled = view.spread >= n - 1)

func _art(name: String, px: Vector2) -> TextureRect:
	var svg: String = ItemData.db()["book_art"][name].replace("<svg ", '<svg xmlns="http://www.w3.org/2000/svg" ')
	var img := Image.new()
	img.load_svg_from_string(svg, BagUI.svg_scale(self, px.y, BagUI.svg_height(svg)))
	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(img)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = px
	return t

func _page(row: HBoxContainer) -> VBoxContainer:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", BagUI.box(Color("f7ecd0"), 2, 12))
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(frame)
	var v := VBoxContainer.new()
	frame.add_child(v)
	return v

func _read() -> void:
	var u := BagUI.u(self)
	var b: Dictionary = ItemData.db()["books"][reading]
	if b.get("scroll", false):
		var scroll := ScrollPage.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		add_child(scroll)
		add_child(BagUI.button(self, "‹ Shelf", 4.0, func() -> void:
			reading = ""
			screen.render()))
		return
	var n: int = b["pages"].size()
	var p: Dictionary = b["pages"][page]
	var cover := PanelContainer.new()
	cover.add_theme_stylebox_override("panel", BagUI.box(Color(b["col"]), 3, 10))
	cover.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(cover)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	cover.add_child(row)
	var left := _page(row)
	var run := BagUI.label(self, b["t"], 3.2, Color(MenuStyle.INK, 0.5))
	var head := BagUI.label(self, p["h"], 8.0, Color("5a2a1c"))
	for l in [run, head]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		left.add_child(l)
	var art := _art(p["art"], Vector2(0, u * 24))
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(art)
	var right := _page(row)
	right.add_child(BagUI.label(self, "You will need", 3.9, Color("5a2a1c")))
	for need in p["need"]:
		var line := HBoxContainer.new()
		var key: String = need[0]
		if key.begins_with("@"):
			line.add_child(_art(key.substr(1), Vector2(u * 5.2, u * 5.2)))
		else:
			var t := _art("flame", Vector2(u * 5.2, u * 5.2))
			t.texture = CrystalUI.icon(key)
			line.add_child(t)
		line.add_child(BagUI.label(self, need[1], 3.5))
		right.add_child(line)
	right.add_child(BagUI.label(self, "Method", 3.9, Color("5a2a1c")))
	for i in p["steps"].size():
		right.add_child(BagUI.paragraph(self, "%d. %s" % [i + 1, p["steps"][i]], 3.4))
	right.add_child(BagUI.paragraph(self, p["note"], 3.0, Color(MenuStyle.INK, 0.75)))
	var nav := HBoxContainer.new()
	add_child(nav)
	nav.add_child(BagUI.button(self, "‹ Shelf", 4.0, _open.bind(""), MenuStyle.PAPER))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav.add_child(gap)
	for pair in [["‹", -1], ["›", 1]]:
		var to: int = page + pair[1]
		var arrow := BagUI.button(self, pair[0], 5.0, _open.bind(reading, to), MenuStyle.PAPER)
		arrow.disabled = to < 0 or to >= n
		nav.add_child(arrow)

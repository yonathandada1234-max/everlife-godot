class_name LoadingScreen
extends CanvasLayer
## Shown while the world opens (Continue, New Game, Editor Mode): a progress bar and what is being done.
## The work is cut into small steps, a few per frame, so the screen keeps moving instead of freezing:
##   1. the game's scripts and files, one by one   (0 - 70 %)
##   2. the world scene is made                     (70 - 75 %)
##   3. the far regions and the save, frame by frame (75 - 100 %, told by the world: build_progress / build_status)

const BUDGET_USEC := 20000   # work per frame before letting the screen draw again

var target := ""
var _todo: Array = []
var _total := 1
var _phase := "files"
var _bar: ProgressBar
var _status: Label
var _wait := 0
var _fade := 0.0

static func start(tree: SceneTree, path: String) -> void:
	var l := LoadingScreen.new()
	l.target = path
	tree.root.add_child(l)

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.layout_direction = Control.LAYOUT_DIRECTION_LTR   # a Hebrew phone would fill the bar from the right
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP   # nothing under it can be touched while loading
	add_child(root)
	var bg := ColorRect.new()
	bg.color = Color("2a2118")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var mid := CenterContainer.new()
	mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(mid)
	var u := MenuStyle.u(root)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(u * 3.0))
	mid.add_child(v)
	var title := Label.new()
	title.text = "Everlife"
	title.add_theme_font_override("font", MenuStyle.FONT_TITLE)
	title.add_theme_font_size_override("font_size", int(u * 16.0))
	title.add_theme_color_override("font_color", MenuStyle.PAPER)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(u * 90.0, u * 4.5)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.35)
	back.border_color = MenuStyle.PAPER
	back.set_border_width_all(2)
	back.set_corner_radius_all(int(u * 2.0))
	var fill := StyleBoxFlat.new()
	fill.bg_color = MenuStyle.GOLD
	fill.set_corner_radius_all(int(u * 2.0))
	_bar.add_theme_stylebox_override("background", back)
	_bar.add_theme_stylebox_override("fill", fill)
	v.add_child(_bar)
	_status = Label.new()
	_status.text = "Loading..."
	_status.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	_status.add_theme_font_size_override("font_size", int(u * 5.0))
	_status.add_theme_color_override("font_color", Color(MenuStyle.PAPER, 0.85))
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_status)
	if get_tree().current_scene:   # the home screen and its video stop now
		get_tree().current_scene.queue_free()
	_todo = _files()
	_total = maxi(1, _todo.size())

## Every script of the game, then the files the world scene names: each is read once here, in small steps.
func _files() -> Array:
	var out: Array = []
	for c in ProjectSettings.get_global_class_list():
		var p: String = c["path"]
		if not p.begins_with("res://addons/"):
			out.append(p)
	_deps(target, out, {})
	for file in Snd.all_files():   # sound effects too
		out.append("snd:" + file)
	return out

func _deps(path: String, out: Array, seen: Dictionary) -> void:
	for d in ResourceLoader.get_dependencies(path):
		var p: String = d.get_slice("::", d.get_slice_count("::") - 1)
		if p == "" or seen.has(p):
			continue
		seen[p] = true
		_deps(p, out, seen)
		out.append(p)

func _process(dt: float) -> void:
	match _phase:
		"files":
			var t0 := Time.get_ticks_usec()
			while not _todo.is_empty() and Time.get_ticks_usec() - t0 < BUDGET_USEC:
				var p: String = _todo.pop_front()
				if p.begins_with("snd:"):
					Snd.cache(p.substr(4))
				elif ResourceLoader.exists(p):
					load(p)
			_show(0.7 * (1.0 - float(_todo.size()) / _total), "Loading the world...")
			if _todo.is_empty():
				_phase = "scene"
				_wait = 1
				_show(0.7, "Building Lostgreen...")
		"scene":
			if _wait > 0:   # let "Building" be drawn before the long step
				_wait -= 1
				return
			get_tree().change_scene_to_packed(load(target))
			_phase = "world"
		"world":
			var w := get_tree().get_first_node_in_group("worlds")
			if w == null:
				return
			_show(0.75 + 0.25 * w.build_progress, w.build_status)
			if w.loaded:
				_phase = "fade"
				_show(1.0, "Ready")
		"fade":
			_fade += dt
			for c in get_children():
				c.modulate.a = 1.0 - _fade / 0.3
			if _fade >= 0.3:
				queue_free()

func _show(k: float, text: String) -> void:
	_bar.value = 100.0 * k
	_status.text = text

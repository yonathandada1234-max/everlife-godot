class_name QualitySettings
extends HBoxContainer
## Settings > Quality: how many pixels the WORLD is drawn with. The buttons, text and menus are always
## drawn at the screen's full sharpness. High = every pixel of the screen. Low = about the game's own
## height (648 pixels), the fastest. Medium = in between. A setting of this device, apart from the game save.

const LEVELS := [["low", "Low"], ["medium", "Medium"], ["high", "High"]]
const FILE := "quality.json"

static var _level := ""

static func level() -> String:
	if _level == "":
		_level = "high"
		var path := SaveStore.folder + FILE
		if FileAccess.file_exists(path):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if d is Dictionary and str(d.get("q", "")) in ["low", "medium", "high"]:
				_level = d["q"]
	return _level

static func set_level(tree: SceneTree, q: String) -> void:
	_level = q
	var f := FileAccess.open(SaveStore.folder + FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"q": q}))
	tree.call_group("quality_users", "apply_quality")

var _buttons := {}

func _init(u: float) -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", int(u * 2.0))
	var l := Label.new()
	l.text = "Quality"
	l.custom_minimum_size.x = u * 30.0
	l.add_theme_font_override("font", MenuStyle.FONT_TEXT)
	l.add_theme_font_size_override("font_size", int(u * 5.0))
	l.add_theme_color_override("font_color", MenuStyle.INK)
	add_child(l)
	for lv in LEVELS:
		var b := MenuStyle.button(lv[1], MenuStyle.PAPER)
		b.set_meta("u", u)
		b.pressed.connect(_pick.bind(lv[0]))
		_buttons[lv[0]] = b
		add_child(b)
	_show(level())

func _pick(q: String) -> void:
	set_level(get_tree(), q)
	Snd.play("click")
	_show(q)

func _show(q: String) -> void:
	for k in _buttons:
		var b: Button = _buttons[k]
		b.set_meta("bg", MenuStyle.GOLD if k == q else MenuStyle.PAPER)
		MenuStyle.size_button(b, b.get_meta("u"), 5.0, 18.0, 2.0, 0.6)

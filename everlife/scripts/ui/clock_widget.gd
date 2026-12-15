class_name ClockWidget
extends HBoxContainer
## The clock in the bag header (web clockHTML) with the "+1h" button that skips one game hour.

var screen: CharacterScreen

var _face := Control.new()
var _text: Label

static func _story(node: Node) -> StoryState:
	var w := node.get_tree().get_first_node_in_group("worlds")
	return w.story if w else null

func _ready() -> void:
	var u := BagUI.u(screen)
	add_theme_constant_override("separation", int(u * 1.5))
	_face.custom_minimum_size = Vector2(u * 7.6, u * 7.6)
	_face.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # stretched to the header's height the face spilled over the text
	_face.draw.connect(_draw_face)
	add_child(_face)
	_text = BagUI.label(screen, "", 3.6)
	add_child(_text)
	add_child(BagUI.button(screen, "▶▶ 1h", 3.8, _skip))
	_show_time()

func _show_time() -> void:
	var s := _story(self)
	_text.text = "%s  %s" % [DayNight.clock_text(s.clock), DayNight.phase(s.clock)]
	_face.queue_redraw()

func _skip() -> void:
	var w := get_tree().get_first_node_in_group("worlds")
	w.story.clock += 60.0
	w.life.skip(30.0)   # one game hour is 30 seconds of growing
	DayNight.night = DayNight.night_at(w.story.clock)
	Snd.play("click")
	SaveManager.request(get_tree())
	_show_time()

func _draw_face() -> void:
	var s := _story(self)
	var k := _face.size.y / 40.0
	_face.draw_set_transform(Vector2(20, 20) * k, 0, Vector2(k, k))
	var dark := DayNight.night_at(s.clock) > 0.5
	var ink := Color("2e2418")
	var mark := Color("f3e8c6") if dark else ink
	_face.draw_circle(Vector2.ZERO, 17.0, Color("4a4f7a") if dark else Color("efe1b8"))
	_face.draw_arc(Vector2.ZERO, 17.0, 0, TAU, 32, ink, 3.0, true)
	for i in 4:
		var d := Vector2.UP.rotated(i * PI / 2.0)
		_face.draw_line(d * 14.5, d * 11.0, mark, 2.0)
	var m := int(s.clock) % 1440
	_face.draw_line(Vector2.ZERO, Vector2.UP.rotated(((m / 60) % 12 + (m % 60) / 60.0) * PI / 6.0) * 9.0, mark, 3.0)
	_face.draw_line(Vector2.ZERO, Vector2.UP.rotated((m % 60) * PI / 30.0) * 12.5, Color("cf4b3a"), 2.0)
	_face.draw_circle(Vector2.ZERO, 2.2, Color("cf4b3a"))

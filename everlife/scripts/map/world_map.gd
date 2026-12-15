class_name WorldMap
extends Control
## The map button at the top right and the world map screen (web bWM, openWM, wmInfo). Needs the Old Map.

const INK := Color("2e2418")

var player: Node
var _screen := Control.new()
var _sheet := Control.new()
var _close_button: Button
var _info: Control
var _picked := ""

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.visible = false
	_screen.layout_direction = Control.LAYOUT_DIRECTION_LTR
	var layer := CanvasLayer.new()   # above the HUD buttons and the bag / crystal screens
	layer.layer = 6
	add_child(layer)
	layer.add_child(_screen)
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.18, 0.14, 0.09, 0.55)
	_screen.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sheet.draw.connect(func(): MapArt.draw(_sheet, _here(), _open_regions(), _picked))
	_sheet.gui_input.connect(_on_sheet_input)
	_screen.add_child(_sheet)

func _story() -> StoryState:
	var w := get_tree().get_first_node_in_group("worlds")
	return w.story if w else null

## Web wmHere().
func _here() -> String:
	return "frost" if player and Frostmore.inside(player.global_position) else "forest"

func _center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("map", Vector2(s.x - 140.0, 34.0), s)

func _has_button() -> bool:
	var s := _story()
	return s != null and s.map_got and player != null and not House.inside(player.global_position)

func _open_regions() -> Array:
	return ["forest", "frost"] if "compass" in player.state.bag.own else ["forest"]

func open() -> void:
	_story().map_seen = true
	_screen.visible = true
	get_tree().paused = true
	var v := get_viewport_rect().size
	var w := minf(BagUI.u(self) * 170.0, v.x * 0.97)   # web .wmbox
	var k := minf(w / 1000.0, v.y * 0.96 / 590.0)
	_sheet.scale = Vector2(k, k)
	_sheet.size = Vector2(1000, 560)
	_sheet.position = (v - Vector2(1000, 560) * k) / 2.0
	if _close_button:
		_close_button.queue_free()
	_close_button = BagUI.button(self, "✕", 4.4, close)
	_screen.add_child(_close_button)
	_close_button.position = _sheet.position + Vector2(1000 * k - BagUI.u(self) * 9.0, 8)
	_show_info("")

func close() -> void:
	_screen.visible = false
	get_tree().paused = false
	SaveManager.request(get_tree())

func _on_sheet_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	var R: Dictionary = GameData.of("world_map")["regions"]
	var hit := ""
	for k in R:
		var d: Vector2 = e.position - Vector2(R[k]["cx"], R[k]["cy"])
		if Vector2(d.x / R[k]["rx"], d.y / R[k]["ry"]).length() <= 1.05:
			hit = k
	_show_info(hit)

## The little card about the tapped land (web wmInfo).
func _show_info(k: String) -> void:
	_picked = k
	_sheet.queue_redraw()
	if _info:
		_info.queue_free()
		_info = null
	if k == "":
		return
	var r: Dictionary = GameData.of("world_map")["regions"][k]
	var known: bool = k in _open_regions()
	var width := _sheet.size.x * _sheet.scale.x
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", BagUI.box(Color("f3e8c6"), 3))
	var v := VBoxContainer.new()
	card.add_child(v)
	v.add_child(BagUI.label(self, r["n"] if known else "Unexplored", 4.4))
	v.add_child(BagUI.label(self, ("You are here" if k == _here() else "Discovered") if known else "Locked", 2.8, Color(MenuStyle.INK, 0.7)))
	var text := BagUI.label(self, r["d"] if known else "Blank on the old map. Whoever went that way never came back to fill it in.", 3.1)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = width * 0.31
	v.add_child(text)
	if known and k != _here() and not Cave.inside(player.global_position):
		v.add_child(BagUI.button(self, "Travel", 3.4, _travel.bind(k)))
	_screen.add_child(card)
	_info = card
	card.position = _sheet.position + Vector2(width * (0.63 if r["cx"] < 520 else 0.04), _sheet.size.y * _sheet.scale.y * 0.62)

func _travel(to: String) -> void:
	close()
	get_tree().call_group("worlds", "travel", player, to)

func _can_open() -> bool:
	return _has_button() and not get_tree().paused and not DialogBox.is_open and player.is_alive()

func _input(e: InputEvent) -> void:
	if _screen.visible:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
		return
	var press: bool = (e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed)
	if press and _can_open() and e.position.distance_to(_center()) < 26.0 * Mobile.ui_k():
		Snd.play("click")
		open()
		get_viewport().set_input_as_handled()

func _process(_dt: float) -> void:
	queue_redraw()

## Web drawWMBtn().
func _paint() -> void:
	if _screen.visible or not _has_button():
		return
	var c := _center()
	ControlLayout.scale_around(_batch, c, Mobile.ui_k())
	_batch.draw_circle(c, 20.0, Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.9))
	_batch.draw_arc(c, 20.0, 0, TAU, 32, INK, 3.5)
	var p := PackedVector2Array()
	for q in [[-11, -8], [-4, -10], [4, -7], [11, -9], [11, 8], [4, 10], [-4, 7], [-11, 9]]:
		p.append(c + Vector2(q[0], q[1]))
	_batch.draw_colored_polygon(p, Color("ead7a6"))
	p.append(p[0])
	_batch.draw_polyline(p, INK, 1.8)
	_batch.draw_line(c + Vector2(-4, -10), c + Vector2(-4, 7), INK, 1.6)
	_batch.draw_line(c + Vector2(4, -7), c + Vector2(4, 10), INK, 1.6)
	_batch.draw_line(c + Vector2(5, -3), c + Vector2(9, 1), Color("cf4b3a"), 2.2)
	_batch.draw_line(c + Vector2(9, -3), c + Vector2(5, 1), Color("cf4b3a"), 2.2)
	if not _story().map_seen:
		_batch.draw_circle(c + Vector2(14, -14), 6.0, Color("cf4b3a"))
		_batch.draw_arc(c + Vector2(14, -14), 6.0, 0, TAU, 16, INK, 2.0)

class_name AbilityButtons
extends Control
## Mana bar and the two ability buttons of ONE local player (web feBar, drawAbility, abDown).
## Press casts; hold and drag aims, release casts.

const INK := Color("2e2418")

var player: Player
var _id := -2          # finger (or mouse) holding a button
var _from := Vector2.ZERO

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	add_to_group("layout_users")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout_direction = Control.LAYOUT_DIRECTION_LTR   # Hebrew system locale would mirror it
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _center(slot: int) -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("ab%d" % slot, Vector2(s.x - (196 if slot else 140), s.y - (98 if slot else 104)), s)

func _input(e: InputEvent) -> void:
	var caster: AbilityCaster = player.abilities
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT):
		var id: int = e.index if e is InputEventScreenTouch else 99
		if e.pressed:
			if _id != -2:
				return
			for slot in 2:
				if caster.slot_ability(slot) != "" and e.position.distance_to(_center(slot)) < 24.0 * ControlLayout.size_scale() + 6.0:
					_id = id
					_from = _center(slot)
					caster.aim_start(slot)
					get_viewport().set_input_as_handled()
					return
		elif id == _id:
			_id = -2
			caster.aim_end()
			get_viewport().set_input_as_handled()
	elif _id != -2 and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		var id: int = e.index if e is InputEventScreenDrag else 99
		if id == _id:
			caster.aim_drag(e.position - _from)

var _shown := Vector3i()
var _moving := false

## Painted again while a button counts down or shakes, or when the mana shown changes.
func _process(_dt: float) -> void:
	if player == null:
		return
	var caster: AbilityCaster = player.abilities
	var moving: bool = caster.flash > 0.0 or caster.aim["on"]
	for id in caster.run:
		var s: Dictionary = caster.run[id]
		if s["t"] > 0.0 or s["cd"] > 0.0 or s["nope"] > 0.0:
			moving = true
	var now := Vector3i(int(caster.state().mana), caster.slot_ability(0).hash(), caster.slot_ability(1).hash())
	if moving or _moving or now != _shown or Engine.get_process_frames() % 15 == 0:
		_shown = now
		queue_redraw()
	_moving = moving

func _text(at: Vector2, s: String, px: int, col: Color, outline := 3) -> void:
	var f := MenuStyle.FONT_TEXT
	var p := at + Vector2(-60, px * 0.36)
	if outline > 0:
		_batch.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_CENTER, 120, px, outline, INK)
	_batch.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_CENTER, 120, px, col)

func _paint() -> void:
	if player == null:
		return
	var caster: AbilityCaster = player.abilities
	_mana_bar(caster)
	for slot in 2:
		var id := caster.slot_ability(slot)
		if id != "":
			ControlLayout.scale_around(_batch, _center(slot))
			_button(caster, id, slot)
			_batch.draw_set_transform(Vector2.ZERO)

func _mana_bar(caster: AbilityCaster) -> void:
	var mx := Stats.max_mana(caster.state())
	var e: float = caster.state().mana
	var f := clampf(e / mx, 0.0, 1.0)
	var fl := absf(sin(caster.flash * 14.0)) if caster.flash > 0.0 else 0.0
	_batch.draw_style_box(CrystalUI.box(INK, INK, 0, 11, 11, 0), Rect2(27, 39, 146, 21))
	_batch.draw_style_box(CrystalUI.box(Color("4a3650"), INK, 0, 8, 8, 0), Rect2(30, 42, 140, 15))
	if f > 0.0:
		_batch.draw_style_box(CrystalUI.box(Color("c9b4ff") if fl > 0.5 else Color("7d6be0"), INK, 0, 8, 8, 0), Rect2(30, 42, maxf(140.0 * f, 15.0), 15))
	_text(Vector2(100, 49.5), "%d / %d" % [int(floorf(e)), mx], 11, Color("f4efff"))
	if fl > 0.0:
		_batch.draw_style_box(CrystalUI.box(Color.TRANSPARENT, Color(Color("c9b4ff"), 0.55 * fl), 2, 8, 8, 0), Rect2(28, 40, 144, 19))

## Web drawAbility() for an item charm.
func _charm_button(caster: AbilityCaster, id: String, slot: int) -> void:
	var s: Dictionary = caster.info(id)
	var c := _center(slot)
	if s["nope"] > 0.0:
		c.x += sin(s["nope"] * 90.0) * 3.0
	var charm: Dictionary = CharmPowers.CHARMS[id]
	var cooling: bool = s["cd"] > 0.0 and s["t"] <= 0.0
	_batch.draw_circle(c, 24.0, Color(120 / 255.0, 110 / 255.0, 95 / 255.0, 0.75) if cooling else charm["col"])
	_batch.draw_arc(c, 24.0, 0, TAU, 36, INK, 3.5, true)
	_batch.draw_texture_rect(CrystalUI.icon(id), Rect2(c.x - 16, c.y - 17, 32, 32), false, Color(1, 1, 1, 0.55 if cooling else 1.0))
	if s["t"] > 0.0:
		_batch.draw_arc(c, 29.0, -PI / 2, -PI / 2 + TAU * s["t"] / s["dur"], 32, charm["ring"], 4.5, true)
	elif cooling:
		_text(c + Vector2(0, 1), str(int(ceilf(s["cd"]))), 17, Color("fff7dc"), 4)

func _button(caster: AbilityCaster, id: String, slot: int) -> void:
	if CharmPowers.is_charm(id):
		_charm_button(caster, id, slot)
		return
	var s: Dictionary = caster.info(id)
	var c := _center(slot)
	if s["nope"] > 0.0:
		c.x += sin(s["nope"] * 90.0) * 3.0
	var walking: bool = caster.state().classes.current == ClassRules.ability(id)["cls"]
	var dark: bool = not walking or (s["t"] <= 0.0 and not caster.has_mana(caster.cost(id)) and not (id == "f_tk" and not caster.feid.held().is_empty()))
	_batch.draw_circle(c, 24.0, Color(120 / 255.0, 110 / 255.0, 95 / 255.0, 0.75) if dark else Color(204 / 255.0, 234 / 255.0, 166 / 255.0, 0.95))
	_batch.draw_arc(c, 24.0, 0, TAU, 36, INK, 3.5, true)
	_batch.draw_texture_rect(CrystalUI.icon(id), Rect2(c.x - 16, c.y - 17, 32, 32), false, Color(1, 1, 1, 0.55 if dark else 1.0))
	if s["t"] > 0.0:
		_batch.draw_arc(c, 29.0, -PI / 2, -PI / 2 + TAU * s["t"] / s["dur"], 32, Color("5f9a3a"), 4.5, true)
	var cost := caster.cost(id)
	var at := c + Vector2(24, 24) * 0.72
	_batch.draw_circle(at, 9.0, Color("4a4458") if dark else Color("6a58d0"))
	_batch.draw_arc(at, 9.0, 0, TAU, 20, INK, 1.6, true)
	_text(at, str(cost), 11, Color("a9a3b8") if dark else Color("efe9ff"), 0)

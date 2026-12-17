class_name BossBar
extends Control
## The boss's health across the top while he is fighting (web drawBossBar). Any node in group "bosses"
## with bar_on(), boss_name(), hp and max_hp is shown.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

var _shown := false

func _process(_dt: float) -> void:
	var on := false
	for b in get_tree().get_nodes_in_group("bosses"):
		if b.bar_on():
			on = true
			break
	if on or _shown:
		queue_redraw()
	_shown = on

func _draw() -> void:
	for b in get_tree().get_nodes_in_group("bosses"):
		if not b.bar_on():
			continue
		var right := get_viewport_rect().size.x - 118.0
		var w := maxf(110.0, minf(380.0, right - 250.0))
		var x := 250.0 + (right - 250.0 - w) / 2.0
		draw_rect(Rect2(x - 3, 19, w + 6, 16), Color("2e2418"))
		var cols: Array = b.bar_colors() if b.has_method("bar_colors") else [Color("6b3a3a"), Color("cf4b3a")]
		draw_rect(Rect2(x, 22, w, 10), cols[0])
		draw_rect(Rect2(x, 22, w * maxf(0.0, b.hp) / b.max_hp, 10), cols[1])
		if b.has_method("bar_colors"):   # web: Athronos and the Warlord have outlined names
			draw_string_outline(MenuStyle.FONT_TEXT, Vector2(x, 54), b.boss_name(), HORIZONTAL_ALIGNMENT_CENTER, w, 15, 4, Color("2e2418"))
		draw_string(MenuStyle.FONT_TEXT, Vector2(x, 54), b.boss_name(), HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color("f3e8c6"))
		return

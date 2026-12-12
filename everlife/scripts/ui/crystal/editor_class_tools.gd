class_name EditorClassTools
extends RefCounted
## Editor Mode buttons on the class card (web edTools).

static func build(s: ClassScreen, into: VBoxContainer) -> void:
	var U := s.u()
	var p := s.player
	var c := s.class_id
	var lv: int = s.state().classes.of_class(c)["lv"]
	into.add_child(CrystalUI.label("Editor · saved apart from your game", U * 3.0, Color("8fd3df"), false, true))
	var add := func(row: Container, text: String, action: Callable) -> void:
		row.add_child(CrystalUI.button(text, U * 3.2, func() -> void:
			action.call()
			s.render()))
	var r1 := HFlowContainer.new()
	into.add_child(r1)
	add.call(r1, "Lv −1", func() -> void: ClassEditor.set_level(p, c, lv - 1))
	add.call(r1, "Lv +1", func() -> void: ClassEditor.set_level(p, c, lv + 1))
	add.call(r1, "Lv +10", func() -> void: ClassEditor.set_level(p, c, lv + 10))
	var r2 := HFlowContainer.new()
	into.add_child(r2)
	var num := SpinBox.new()
	num.min_value = 1
	num.max_value = int(GameData.of("classes")["level"]["max"])
	num.value = lv
	r2.add_child(num)
	add.call(r2, "Set level", func() -> void: ClassEditor.set_level(p, c, int(num.value)))
	var r3 := HFlowContainer.new()
	into.add_child(r3)
	add.call(r3, "+1 point", func() -> void: ClassEditor.add_points(p, c, 1))
	add.call(r3, "+5 points", func() -> void: ClassEditor.add_points(p, c, 5))
	var r4 := HFlowContainer.new()
	into.add_child(r4)
	add.call(r4, "Max everything", func() -> void: ClassEditor.max_all(p, c))
	add.call(r4, "Reset tree", func() -> void: ClassEditor.reset(p, c))

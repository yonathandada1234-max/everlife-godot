class_name ScrollPage
extends VBoxContainer
## The ancient scroll found in Myrel's Tomb: torn and smudged words (web readScroll).

func _rod(u: float) -> Panel:
	var rod := Panel.new()
	rod.add_theme_stylebox_override("panel", BagUI.box(Color("8a6a44"), 2, 0))
	rod.custom_minimum_size.y = u * 4.2
	return rod

func _blot(u: float, width: float, col: Color, height := 4.4) -> Control:
	var p := Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(int(u * 1.8))
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size = Vector2(u * width, u * height)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return p

func _ready() -> void:
	var u := BagUI.u(self)
	add_theme_constant_override("separation", 0)
	add_child(_rod(u))
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", BagUI.box(Color("eadbb2"), 2, int(u * 6)))
	paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(paper)
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	flow.add_theme_constant_override("h_separation", int(u * 1.6))
	flow.add_theme_constant_override("v_separation", int(u * 2))
	paper.add_child(flow)
	var words := func(text: String) -> void:
		for w in text.split(" "):
			flow.add_child(BagUI.label(self, w, 5.0))
	var torn := Color("4a3826")
	words.call("The Tomb of Myrel, God of the")
	flow.add_child(_blot(u, 18.0, torn, 6.0))
	words.call("died from his wounds a few years after the world was destroyed.")
	var smudge := Color(58 / 255.0, 42 / 255.0, 26 / 255.0, 0.45)
	for width in [11.0, 7.0, 9.0]:
		flow.add_child(_blot(u, width, smudge))
	flow.add_child(_blot(u, 13.0, torn, 5.6))
	add_child(_rod(u))

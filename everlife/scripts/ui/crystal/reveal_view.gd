class_name RevealView
extends RefCounted
## The Crystal waking to Myrel's Luz Bone (web crRender 'reveal'): two dim emblems and one button.
## Holding the bone wakes Druid and Feidweaver.

const DIM := {"druid": Color(0.28, 0.34, 0.24), "feid": Color(0.28, 0.24, 0.36)}

static func wanted(s: PlayerState) -> bool:
	return s.bag.has("mbone") and not s.classes.unlocked.has("druid")

static func build(s: ClassScreen, body: VBoxContainer) -> void:
	var U := s.u()
	var row := CrystalUI.row(int(U * 4))
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(row)
	var emblems: Array[TextureRect] = []
	for id in ["druid", "feid"]:
		var e := CrystalUI.image("emblem_" + id, U * 24)
		e.modulate = DIM[id]
		e.pivot_offset = Vector2(U * 12, U * 12)
		row.add_child(e)
		emblems.append(e)
		var pulse := e.create_tween().set_loops()
		pulse.tween_property(e, "self_modulate", Color(1.5, 1.5, 1.5), 1.1).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(e, "self_modulate", Color.WHITE, 1.1).set_trans(Tween.TRANS_SINE)
	body.add_child(CrystalUI.centered(CrystalUI.label("The crystal grows warm. Deep inside it, something green begins to stir, and beside it a thread of violet light.", U * 4.2, CrystalUI.TEXT, false, true)))
	body.add_child(CrystalUI.centered(CrystalUI.label("It knows Myrel’s Luz Bone.", U * 4.2, Color(CrystalUI.TEXT, 0.7), false, true)))
	var wake := CrystalUI.button("Hold the bone to the crystal", U * 4.2, _wake.bind(s, emblems), true)
	wake.name = "Wake"
	body.add_child(wake)

static func _wake(s: ClassScreen, emblems: Array[TextureRect]) -> void:
	var button := s.find_child("Wake", true, false) as Button
	if button == null or button.disabled:
		return
	button.disabled = true
	Snd.play("lvl")
	var t := s.create_tween().set_parallel()
	for e in emblems:
		t.tween_property(e, "modulate", Color(1.15, 1.15, 1.15), 1.2)
		t.tween_property(e, "scale", Vector2(1.1, 1.1), 1.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.chain().tween_callback(_done.bind(s))

static func _done(s: ClassScreen) -> void:
	ClassRules.unlock(s.player, "druid")
	ClassRules.unlock(s.player, "feid")
	s.state().bag.own.erase("mbone")
	SaveManager.request(s.get_tree())
	ItemActions.toast(s.player, "Two paths awaken: Druid and Feidweaver")
	s.message = "Choose the path you want to walk first."
	s.go("main")

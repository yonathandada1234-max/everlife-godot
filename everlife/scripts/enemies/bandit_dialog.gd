class_name BanditDialog
extends BanditDraw
## Bandit talk: interact button (web nearX()) and the dialog (web openBandit()).

var talked := false

# ---- interact button (web nearX(): alive, not hostile, within 95) ----
var prio := 20
var button_kind := "talk"

func interact_dist(p: Node) -> float:
	return _dist(p.global_position)

func can_interact(p: Node) -> bool:
	return hp > 0 and not hostile and interact_dist(p) < 95.0

func button_anchor() -> Vector2:
	return Vector2(global_position.x, global_position.y - 105.0)

func interact(_p: Node) -> void:
	open_bandit()

func _dialog() -> DialogBox:
	return get_tree().get_first_node_in_group("dialog")

func _hud() -> Node:
	return get_tree().get_first_node_in_group("hud")


func open_bandit() -> void:
	var dlg := _dialog()
	if dlg == null:
		return
	var go := func(txt: String) -> Callable:
		return func() -> void:
			hostile = true
			talked = true
			dlg.show_dialog("Bandit", txt, [["Fight", dlg.close]])
	var options: Array = []
	var p := nearest_player()
	if p != null and int(p.state.attr["cun"]) >= 2:
		options.append(["[Cunning] Easy, fool. I’m your father, on a secret mission. Now get lost.", func() -> void:
			talked = true
			hostile = false
			dlg.show_dialog("Bandit", "...Father? But you don’t even have horns... Wait, is that why mine are so crooked? ...A secret mission. Right. I never saw you, Dad.", [["Good boy.", dlg.close]])])
	options.append(["I have nothing.", go.call("Shame. Then I’ll take it the hard way.")])
	options.append(["Not a chance.", go.call("Brave. Stupid, but brave.")])
	dlg.show_dialog("Bandit", "Well, look at that. A lost little human. Haven’t seen one of your kind in years. Empty your pockets and maybe you walk away from this.", options)

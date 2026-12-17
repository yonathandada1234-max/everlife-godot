class_name Tom
extends Node2D
## Tom the bear (web NPC, talkBear / bearMenu / bearFavor): sits in the big tree and gives the Bone King quest.
## The node is at the foot of the tree, one step in front of it.

const TILT := 0.78
const FOOT := Vector2(1750, 575)   # web NPC

var story: StoryState
var prio := 30
var button_kind := "talk"
var _asker: Node   # who is talking to him

func _ready() -> void:
	position = FOOT + Vector2(0, 1)
	add_to_group("interactables")

func _dist(p: Node) -> float:
	return Vector2(p.global_position.x - FOOT.x, (p.global_position.y - FOOT.y) / TILT).length()

func interact_dist(p: Node) -> float:
	return _dist(p)

func can_interact(p: Node) -> bool:
	return _dist(p) < 95.0

func button_anchor() -> Vector2:
	return FOOT + Vector2(0, -150)

func _dlg() -> DialogBox:
	return get_tree().get_first_node_in_group("dialog")

func _say(text: String, options: Array) -> void:
	var d := _dlg()
	if d:
		d.show_dialog("Tom" if story.tom_met else "Bear", text, options)

func _bye() -> Array:
	return ["Goodbye", func(): _dlg().close()]

func interact(p: Node) -> void:
	_asker = p
	if story.bone_done and story.quest != 2:
		story.quest = 2
		story.tom_met = true
		_say("So it’s true... the Bone King is gone. I haven’t felt this safe in years. Thank you, human. I won’t forget it.",
			[["You’re welcome.", func():
				if story.tom_stone:
					_menu()
				else:
					_stone_talk()]])
		return
	if not story.tom_met:
		story.tom_met = true
		_say("Whoa... a human. That’s a rare sight. I’m Tom. How are you?",
			[["I’m fine.", func(): _menu("Good. Not many walk these woods and stay fine for long.")],
			["Been better.", func(): _menu("Aren’t we all. These woods wear everyone down.")]])
		return
	_menu()

func _menu(before := "") -> void:
	var back := [["Back", func(): _menu()]]
	var options := [
		["Who are you?", func(): _say("I’m Tom. Just an old bear who climbed a tree and never came down. Up here the skeletons can’t reach me. Mostly.", back)],
		["What is this place?", func(): _say("What’s left of the old forest. Then the disaster came, and most of your kind didn’t survive it. The rest of us changed. Some learned to speak. Some stopped living and kept walking anyway.", back)]]
	if story.bone_done and not story.tom_stone:
		options.push_front(["I defeated the Bone King.", _stone_talk])
	if story.bone_done:
		options.append(_bye())
	elif story.quest == 1:
		options.append(["About the Bone King...", func(): _say("He sits on his stone throne in the far south-east corner of the forest. I can hear that chain of his at night.", back)])
		options.append(_bye())
	else:
		options.append(["Nothing, really.", _favor])
	# world expansion: the way on, and the hat
	if story.bone_done and story.tom_stone:
		options.insert(options.size() - 1, ["What now?", _frost_talk])
	if story.cabin_opened and not story.hat_given:
		options.insert(options.size() - 1, ["I got into the cabin.", _hat_talk])
	_say((before + " " if before != "" else "") + ("Anything else on your mind?" if story.bone_done else "Is there anything you want to ask me?"), options)

func _favor() -> void:
	_say("Then maybe you could do something for me. The Bone King has sent his skeletons after me. Could you put an end to him, please? He sits on a stone throne in the far south-east corner of the forest.",
		[["I’ll take care of it.", func():
			story.quest = 1
			SaveManager.request(get_tree())
			_say("Thank you. I owe you one.", [_bye()])],
		["Not right now.", func(): _say("I understand. Just don’t wait too long.", [_bye()])]])

func _frost_talk() -> void:
	story.frost_hint = true
	SaveManager.request(get_tree())
	_say("You should go to Frostmore. Maybe we’ll find something there that will help us.", [["Back", func(): _menu()]])

func _hat_talk() -> void:
	_hat_line(["Who are you, anyway? Where did you come from?", "Never mind... I’d rather not know.",
		"Here. Take this hat. It will help you uncover secrets.",
		"I recommend going to Frostmore. There is a secret path to the summit of the mountains.",
		"You’ll find what you need there."], 0)

func _hat_line(lines: Array, i: int) -> void:
	if i < lines.size() - 1:
		_say(lines[i], [["…", func(): _hat_line(lines, i + 1)]])
		return
	_say(lines[i], [["Thank you.", func():
		_give_hat(_asker)
		_dlg().close()]])

## Once only, however the talk is reached.
func _give_hat(p: Node) -> void:
	if story.hat_given:
		return
	story.hat_given = true
	story.frost_hint = true
	var bag: Inventory = p.state.bag
	if not bag.has("seekhat"):
		bag.own.append("seekhat")
		bag.fresh["seekhat"] = true
	Snd.play("pick")
	ItemActions.toast(p, "Obtained: " + ItemData.title("seekhat"))
	SaveManager.request(get_tree())

## Web fsTomTalk(): after the Bone King falls, Tom hands over Mewen's Stone.
func _stone_talk() -> void:
	var lines := ["Well, human... you actually defeated him.", "I have something for you.",
		"This stone belonged to an old friend of mine, Mewen. That was many years ago...", "I think he’d be happy knowing it’s in your hands now."]
	_stone_line(lines, 0)

func _stone_line(lines: Array, i: int) -> void:
	if i < lines.size() - 1:
		_say(lines[i], [["…", func(): _stone_line(lines, i + 1)]])
	else:
		_say(lines[i], [["Thank you, Tom.", func():
			story.tom_stone = true
			FeidStones.give(_asker, "mewen")
			SaveManager.request(get_tree())
			_dlg().close()]])

func _process(_dt: float) -> void:
	if ViewUtil.near_view(self, global_position + Vector2(0, -70), 120.0):
		queue_redraw()

func _draw() -> void:
	var listening := DialogBox.is_open and DialogBox.speaker in ["Tom", "Bear"]
	var p := get_tree().get_first_node_in_group("players")
	var alert := p != null and _dist(p) < 95.0 and not DialogBox.is_open
	TomArt.draw(self, Vector2(0, -77), DialogBox.talk_amount(["Tom", "Bear"]), listening, story.bone_done, alert)

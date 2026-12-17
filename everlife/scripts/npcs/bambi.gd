class_name Bambi
extends Node2D
## Bambi the deer (web DR, talkDeer / askBrother / deerSad): the missing brother, the two charms and the shop.

const TILT := 0.78
const AT := Vector2(4770, 1200)   # web DR = (WW-230, 800+OY)

var story: StoryState
var prio := 30
var button_kind := "talk"
var _asker: Node

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	position = AT
	add_to_group("interactables")
	NpcGuard.add(self, 100.0)

func _dist(p: Node) -> float:
	return Vector2(p.global_position.x - AT.x, (p.global_position.y - AT.y) / TILT).length()

func interact_dist(p: Node) -> float:
	return _dist(p)

func can_interact(p: Node) -> bool:
	return _dist(p) < 95.0

func button_anchor() -> Vector2:
	return AT + Vector2(0, -110)

## Grieving (web deerSit).
func sitting() -> bool:
	return story.deer_sit > 0.0 and story.clock < story.deer_sit

func _dlg() -> DialogBox:
	return get_tree().get_first_node_in_group("dialog")

func _say(text: String, options: Array) -> void:
	var d := _dlg()
	if d:
		d.show_dialog("Bambi" if story.deer_state > 0 else "Deer", text, options)

func _close() -> void:
	_dlg().close()

func _option(label: String, action := Callable()) -> Array:
	return [label, action if action.is_valid() else _close]

func _shop() -> void:
	_close()
	get_tree().call_group("shop", "open", _asker, story)

func _sell_options(later := "Later.") -> Array:
	return [_option("What are you selling?", _shop), _option(later)]

func interact(p: Node) -> void:
	_asker = p
	_talk()

func _talk() -> void:
	var bag: Inventory = _asker.state.bag
	if sitting():
		_say("...Not now, human. Please." if story.deer_state == 2 else "...Not now. I’m still thinking about him.", [_option("Goodbye")])
		return
	if story.deer_state == 0:
		_ask_brother(false)
		return
	if story.deer_state == 1 and story.deer_seen and not story.deer_asked_again:
		story.deer_asked_again = true
		_ask_brother(true)
		return
	if story.deer_state == 2 and "hart" not in bag.own:
		story.deer_sorry = false
		_say("Thank you for giving me time. I’m... better. Life goes on, even out here. You didn’t have to bring me news like that, human, but you did. Take this. It was my brother’s. The deer will answer to it, for his sake.",
			[_option("Take the charm.", _take_hart)])
		return
	if _asker.state.level >= 2 and "compass" not in bag.own and not story.deer_compass:
		story.deer_compass = true
		_say("You’ve grown, human. I can tell. Then you might want this: an old compass. It doesn’t point north. It points to Frostmore, the snowlands far to the north-east. %d Luz bones and it’s yours." % ShopData.price("compass"),
			[_option("Let me see.", _shop), _option("Not now.")])
		return
	if story.deer_sorry:
		story.deer_sorry = false
		_say("Thank you for giving me time. I’m... better. Life goes on, even out here. Let’s talk business." if story.deer_state == 2 else "Sorry about earlier. I’m better now. Let’s talk business.", _sell_options())
		return
	if "wand" in bag.own:
		_say("Back again? I hope that wand hasn’t burned down half the forest yet.", _sell_options("Not yet."))
		return
	if "crown" in bag.own:
		_say("Wait... is that the Bone King’s crown? You actually did it. The Fire Wand is yours, if you’re willing to part with it. Do we have a deal?",
			[_option("Deal.", _deal), _option("Not yet.")])
		return
	_say("Back again, human? I trade in rare things, and there’s one thing I’ve wanted for years: the Bone King’s crown. Bring it to me and I’ll give you a wand that breathes fire.",
		_sell_options("I’ll keep that in mind."))

func _take_hart() -> void:
	ItemActions.receive(_asker, "hart")
	_say("He would have liked you. Now... let’s talk business.", _sell_options())

## The crown for the Fire Wand.
func _deal() -> void:
	var bag: Inventory = _asker.state.bag
	bag.own.erase("crown")
	bag.fresh.erase("crown")
	if bag.gear.get("head") == "crown":
		bag.gear["head"] = null
	ItemActions.receive(_asker, "wand")
	_say("A fair trade. Take care of that wand. It has a temper.", [_option("I will.")])

## Web askBrother(): the answer decides which charm (if any) you get.
func _ask_brother(again: bool) -> void:
	var options := []
	if story.deer_seen:
		options.append(_option("Yes.", _tell_truth))
		if int(_asker.state.attr.get("cun", 0)) >= 1:
			options.append(_option("[Cunning] He’s alive. Just busy.", _lie))
	options.append(_option("No.", _not_seen.bind(again)))
	_say("Human... any sign of my brother?" if again else "A human, out here? I thought your kind was almost gone... I’m Bambi. I run a little shop here, when there’s anything to sell. But wait, before anything else. Have you seen my brother? He looks like me, wears a green coat.", options)

func _not_seen(again: bool) -> void:
	story.deer_state = 1
	if again:
		_say("Oh. Please keep looking, human. He went west, past the river.", [_option("I will.", _talk)])
		return
	_say("He went west to trade three days ago and never came back. I keep telling myself he just got lost... Human, would you look for him? He took the road west, past the river.",
		[_option("I’ll look for him.")])

func _tell_truth() -> void:
	story.deer_state = 2
	var bandit := get_tree().get_first_node_in_group("bandit")
	var text := "...Antlers like mine? Green coat? And that horned bandit sitting on him like he was a log?" if bandit and bandit.hp > 0 else "...Antlers like mine? Green coat? Lying out there in the west, all alone?"
	_say(text, [_option("I’m sorry.", _grieve)])

func _grieve() -> void:
	story.deer_sit = story.clock + 240.0
	story.deer_sorry = true
	SaveManager.request(get_tree())
	_say("He went west to trade. I told him not to go alone. He never listened to me... I can’t sell anything right now, human. Come back in a few hours.", [_option("I’ll leave you be.")])

func _lie() -> void:
	story.deer_state = 3
	_say("Alive?! ...Oh, thank the old trees. Busy. Of course he is, he forgets the rest of us whenever he’s trading. Here, human, take this. Our mother made it. The deer will feel safe around you.",
		[_option("Take the charm.", _take_fawn)])

func _take_fawn() -> void:
	ItemActions.receive(_asker, "fawn")
	_say("Now, what can I get you?", _sell_options())

## Web: you have seen the body once it is on your screen and you are close to it.
func _physics_process(_dt: float) -> void:
	if story.deer_seen:
		return
	for p in get_tree().get_nodes_in_group("players"):
		var w := Vector2(p.global_position.x - BrotherCorpse.AT.x, (p.global_position.y - BrotherCorpse.AT.y) / TILT)
		if p.is_alive() and w.length() < 280.0 and ViewUtil.visible_rect(self).grow(-20.0).has_point(BrotherCorpse.AT):
			story.deer_seen = true

func _process(_dt: float) -> void:
	if ViewUtil.near_view(self, global_position + Vector2(0, -40), 100.0):
		queue_redraw()

func _paint() -> void:
	DeerArt.draw(_batch, sitting(), DialogBox.talk_amount(["Bambi", "Deer"]))

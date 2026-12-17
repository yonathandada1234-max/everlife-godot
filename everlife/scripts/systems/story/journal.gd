class_name Journal
extends Node
## The protagonist's journal (world expansion, not in the web game). The objectives and their words are in
## data/journal.json; when each is written and ticked off follows from the story flags, so old saves fill in too.
## Saved as story.journal = [[id, done], ...] in the order they were written.

const EVERY := 0.5

static var _texts: Dictionary = {}
static var _order: Array = []

var story: StoryState
var _t := 0.0

static func text(id: String) -> String:
	_load()
	return _texts.get(id, "")

static func _load() -> void:
	if not _order.is_empty():
		return
	for e in JSON.parse_string(FileAccess.get_file_as_string("res://data/journal.json"))["entries"]:
		_texts[e["id"]] = e["text"]
		_order.append(e["id"])

## [written, done] of one objective, from what has happened.
static func _state(s: StoryState, id: String) -> Array:
	match id:
		"where":
			return [true, s.tom_met or s.quest > 0]
		"boneking":
			return [s.quest > 0, s.bone_done]
		"bambi":
			return [s.deer_state > 0, s.deer_state >= 2]   # truth or lie, he has his answer
		"granny":
			return [s.granny_st > 0, s.granny_st >= 2]
		"frost":
			return [s.frost_hint, false]   # left open for what comes later
		"summit":
			return [s.hat_given, false]
	return [false, false]

static func sync(s: StoryState) -> void:
	_load()
	for id in _order:
		var st := _state(s, id)
		var at := -1
		for i in s.journal.size():
			if s.journal[i][0] == id:
				at = i
				break
		if at < 0:
			if st[0]:
				s.journal.append([id, st[1]])
		elif st[1]:
			s.journal[at][1] = true   # a tick is never taken back

func _ready() -> void:
	sync(story)

func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = EVERY
	if not story.cabin_opened and _been_home():   # saves from before the cabin was remembered
		story.cabin_opened = true
	sync(story)

func _been_home() -> bool:
	if not story.bed.is_empty():
		return true
	for p in get_tree().get_nodes_in_group("players"):
		if p.state.bag.books.has("hearth"):
			return true
	return false

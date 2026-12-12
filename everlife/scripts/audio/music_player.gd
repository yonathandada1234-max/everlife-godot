class_name MusicPlayer
extends Node
## Looped tracks faded in and out by where you are (web mTick). Tracks are listed in data/audio.json;
## a track whose file is not in the project stays silent.

const BOSS := ["bone", "wiz", "yeti"]   # these fade faster

var _on := {}   # id -> {player, gain}

## The track wanted right now ("" = none). Bosses and other worlds add their ids here (stage 6).
func _wanted() -> String:
	var tree := get_tree()
	if tree.get_first_node_in_group("worlds") == null:
		return ""
	for p in tree.get_nodes_in_group("players"):
		if p.is_alive():
			return "forest"
	return ""

func _process(dt: float) -> void:
	var want := _wanted()
	if want != "" and not _on.has(want):
		_start(want)
	for id in _on.keys():
		var t: Dictionary = _on[id]
		var on: bool = id == want
		var tau := (0.5 if id in BOSS else 1.4) if on else (1.1 if id in BOSS else 0.9)
		t["gain"] += ((1.0 if on else 0.0) - t["gain"]) * (1.0 - exp(-dt / tau))
		t["player"].volume_db = linear_to_db(maxf(t["gain"], 0.0001))
		if not on and t["gain"] < 0.002:
			t["player"].queue_free()
			_on.erase(id)

func _start(id: String) -> void:
	var path: String = "res://assets/audio/" + GameData.of("audio")["music"].get(id, "")
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	stream.set("loop", true)
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = "Music"
	p.volume_db = -80.0
	add_child(p)
	p.play()
	_on[id] = {"player": p, "gain": 0.0}

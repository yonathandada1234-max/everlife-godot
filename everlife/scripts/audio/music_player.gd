class_name MusicPlayer
extends Node
## Looped tracks faded in and out by where you are (web mTick). Tracks are listed in data/audio.json;
## a track whose file is not in the project stays silent.

const BOSS := ["bone", "wiz", "yeti"]   # these fade faster

var _on := {}   # id -> {player, gain}
var _loaded := {}   # id -> stream, kept once read (a fight should not wait for its track to load)
var _warm := 0.0
var _fetch := MusicFetch.new()

func _ready() -> void:
	add_child(_fetch)

## The track wanted right now ("" = silence), for this device's player (web mTick).
## A fighting boss (group "boss_music", music_track(player)) wins over the area; the area is asked from the
## world (music_track(player)), so new worlds and bosses only have to answer these.
func _wanted() -> String:
	var tree := get_tree()
	var p := tree.get_first_node_in_group("players")
	if p == null or not p.is_alive() or Snd.values["music"] <= 0.0:
		return ""
	for boss in tree.get_nodes_in_group("boss_music"):
		var track: String = boss.music_track(p)
		if track != "":
			return track
	for world in tree.get_nodes_in_group("worlds"):
		return world.music_track(p)
	return ""

func _process(dt: float) -> void:
	_warm_up(dt)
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

## Boss tracks are read ahead, one every few seconds once a game runs, so a fight starts without a pause.
func _warm_up(dt: float) -> void:
	if get_tree().get_first_node_in_group("worlds") == null:
		return
	_warm += dt
	if _warm < 4.0:
		return
	_warm = 0.0
	for id in BOSS + ["forest", "frost", "reaper", "rk"]:
		if not _loaded.has(id):
			_track(id)
			return

func _track(id: String) -> AudioStream:
	if not _loaded.has(id):
		var file: String = GameData.of("audio")["music"].get(id, "")
		if file == "":
			_loaded[id] = null
			return null
		var s := _fetch.stream(file)
		if s == null and OS.has_feature("web") and not _fetch.failed(file):
			return null   # still downloading: asked again next frame
		if s:
			s.set("loop", true)
		_loaded[id] = s
	return _loaded[id]

func _start(id: String) -> void:
	var stream := _track(id)
	if stream == null:   # missing, or not downloaded yet
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = "Music"
	p.volume_db = -80.0
	add_child(p)
	p.play()
	_on[id] = {"player": p, "gain": 0.0}

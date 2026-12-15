extends Node
## Autoload "Snd": every sound in the game goes through here (web SND).
## What each sound is made of (files, volume, pitch) is in data/audio.json.

var values := {}            # master / music / snd, 0..1
var voice := VoicePlayer.new()
var last := ""              # the last effect asked for (used by tests)
var _fx := SfxPool.new()
var _amb := SfxPool.new()
var _duck := -1.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	values = AudioSettings.load_values()
	for bus in ["Game", "Music", "Ambience", "SFX"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master" if bus == "Game" else "Game")
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, "Voice")
	AudioServer.set_bus_send(AudioServer.bus_count - 1, "SFX")
	var comp := AudioEffectCompressor.new()
	comp.threshold = -12.0
	comp.ratio = 4.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Game"), comp)
	for n in [_fx, _amb]:
		add_child(n)
	_fx.setup("fx", 16, "SFX")
	_amb.setup("amb", 4, "Ambience")
	add_child(voice)
	var music := MusicPlayer.new()
	music.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(music)
	add_child(Ambience.new())
	get_tree().node_added.connect(_on_node)
	_apply()

## Every button in every menu clicks (web: one click listener on the whole page).
func _on_node(n: Node) -> void:
	if n is BaseButton:
		n.pressed.connect(play.bind("click"))

## Web apply(): the volumes; everything is quieter while the game is paused.
func _apply() -> void:
	_duck = 0.55 if get_tree().paused else 1.0
	_bus("Game", values["master"] * 1.7 * _duck)
	_bus("Music", values["music"] * 0.3)
	_bus("Ambience", values["snd"] * 0.5)
	_bus("SFX", values["snd"])

func _bus(name: String, v: float) -> void:
	var i := AudioServer.get_bus_index(name)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.00001)))
	AudioServer.set_bus_mute(i, v <= 0.0)

func set_volume(key: String, v: float) -> void:
	values[key] = clampf(v, 0.0, 1.0)
	AudioSettings.store(values)
	_apply()

func _process(_dt: float) -> void:
	if _duck != (0.55 if get_tree().paused else 1.0):
		_apply()

## Play an effect. Give `at` (world position) for sounds that fade with distance from the player.
## `big` picks the heavy version ("x_big") when there is one.
func play(name: String, at: Variant = null, big := false, volume := 1.0, rate := 1.0) -> void:
	var all: Dictionary = GameData.of("audio")["sounds"]
	if big and all.has(name + "_big"):
		name += "_big"
	if not all.has(name):
		return
	last = name
	if values["snd"] <= 0.0:
		return
	var d: Dictionary = all[name]
	var pan := 0.0
	var p := get_tree().get_first_node_in_group("players") as Node2D
	if at != null and d.get("pos", false) and p != null:
		var off: Vector2 = at - p.global_position
		volume *= pow(maxf(0.0, 1.0 - Vector2(off.x, off.y / 0.78).length() / 760.0), 1.3)
		pan = off.x / 420.0
	var r: Array = d.get("rate", [1.0, 1.0])
	_fx.play(_stream(d), float(d["vol"]) * volume, rate * randf_range(r[0], r[1]), pan)

## Birds and crackles: the ambience channel, at a place left or right.
func ambient(name: String, volume: float, pan: float) -> void:
	var d: Dictionary = GameData.of("audio")["sounds"][name]
	_amb.play(_stream(d), float(d["vol"]) * volume, 1.0, pan)

var _cache := {}   # file -> stream: a sound read from disk once, not again on every hit

## Every effect file, so the loading screen can read them all before play (no reading on the first hit).
func all_files() -> Array:
	var out: Array = []
	for d in GameData.of("audio")["sounds"].values():
		for file in d["files"]:
			if not file in out:
				out.append(file)
	return out

func cache(file: String) -> void:
	if not _cache.has(file):
		_cache[file] = load("res://assets/audio/" + file)

func _stream(d: Dictionary) -> AudioStream:
	var files: Array = d["files"]
	var file: String = files[randi() % files.size()]
	if not _cache.has(file):
		_cache[file] = load("res://assets/audio/" + file)
	return _cache[file]

## A spoken moment that is not a dialog box (ids in data/audio.json "cues").
func cue(name: String, index := 0) -> void:
	voice.say([GameData.of("audio")["cues"][name][index]])

## A dialog box shows this text: speak it if there are recordings (web say()).
func say(who: String, text: String) -> void:
	voice.say(VoicePlayer.lines_for(who, text))

class_name VoicePlayer
extends Node
## Spoken lines, one after another with a short breath between them (web vNext: 180 ms).
## Pauses together with the game (web vPause).

const GAIN := 1.5      # web VG
const GAP := 0.18

var _player := AudioStreamPlayer.new()
var _queue: Array = []
var _wait := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_player.bus = "Voice"   # its own bus, so mouths can follow the recording
	_player.volume_db = linear_to_db(GAIN)
	add_child(_player)

## The line ids spoken by name in this text (web vSay: every known line found inside it, in order).
static func lines_for(who: String, text: String) -> Array:
	var said := _plain(text)
	for pack in GameData.of("audio")["voices"]:
		if who not in pack["names"]:
			continue
		var hits := []
		for line in pack["lines"]:
			var at := said.find(_plain(line[0]))
			if at >= 0:
				hits.append([at, line[1]])
		if hits.size() > 0:
			hits.sort_custom(func(a, b): return a[0] < b[0])
			return hits.map(func(h): return h[1])
	return []

static func _plain(t: String) -> String:
	return t.replace("’", "'").replace("“", "").replace("”", "")

## Lines whose recording is not in the project are simply not spoken.
func say(ids: Array, rate := 1.0) -> bool:
	stop()
	for id in ids:
		if not ResourceLoader.exists("res://assets/audio/voice/%s.mp3" % id):
			return false
	_queue = ids.duplicate()
	_wait = 0.0   # the first line starts at once; the breath is only between lines
	_player.pitch_scale = rate
	return ids.size() > 0

func stop() -> void:
	_queue = []
	_player.stop()

## How loud the voice is right now (web vLvl).
func level() -> float:
	return db_to_linear(AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Voice"), 0)) * 0.4

func speaking() -> bool:
	return _player.playing or _queue.size() > 0

func _process(dt: float) -> void:
	if _player.playing:
		_wait = GAP
		return
	_wait -= dt
	if _wait <= 0.0 and _queue.size() > 0:
		_player.stream = load("res://assets/audio/voice/%s.mp3" % _queue.pop_front())
		_player.play()

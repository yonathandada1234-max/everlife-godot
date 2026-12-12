class_name SfxPool
extends Node
## A few players, each on its own small bus with a panner, so every sound can sit left or right (web StereoPanner).

var _players: Array[AudioStreamPlayer] = []
var _panners: Array[AudioEffectPanner] = []
var _next := 0

func setup(prefix: String, count: int, send: String) -> void:
	for i in count:
		var bus := "%s%d" % [prefix, i]
		AudioServer.add_bus()
		var n := AudioServer.bus_count - 1
		AudioServer.set_bus_name(n, bus)
		AudioServer.set_bus_send(n, send)
		var pan := AudioEffectPanner.new()
		AudioServer.add_bus_effect(n, pan)
		_panners.append(pan)
		var p := AudioStreamPlayer.new()
		p.bus = bus
		add_child(p)
		_players.append(p)

func play(stream: AudioStream, volume: float, rate := 1.0, pan := 0.0) -> void:
	if stream == null or volume <= 0.001:
		return
	var i := _next
	for j in _players.size():   # the first free one, else the oldest
		if not _players[(_next + j) % _players.size()].playing:
			i = (_next + j) % _players.size()
			break
	_next = (i + 1) % _players.size()
	_panners[i].pan = clampf(pan, -1.0, 1.0)
	var p := _players[i]
	p.stream = stream
	p.volume_db = linear_to_db(volume)
	p.pitch_scale = maxf(0.05, rate)
	p.play()

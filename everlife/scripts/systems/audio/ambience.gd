class_name Ambience
extends Node
## The sounds of the place (web tick()): wind, the river, birds in the forest, the hearth in the house.
## Heard from this device's player.

var _loops := {}            # name -> {player, gain}
var _bird := 1.5
var _crack := 0.0
var _drip := 1.0

func _ready() -> void:
	for name in ["wind", "river", "rumble"]:
		var d: Dictionary = GameData.of("audio")["loops"][name]
		var stream: AudioStream = load("res://assets/audio/" + d["file"])
		if stream is AudioStreamWAV:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
		else:
			stream.set("loop", true)
		var p := AudioStreamPlayer.new()
		p.stream = stream
		p.bus = "Ambience"
		p.volume_db = -80.0
		add_child(p)
		_loops[name] = {"player": p, "gain": 0.0, "vol": float(d["vol"])}

func _process(dt: float) -> void:
	var world := get_tree().get_first_node_in_group("worlds") as ForestWorld
	var p := get_tree().get_first_node_in_group("players") as Node2D
	var wind := 0.0
	var water := 0.0
	var fire := 0.0
	var outside := false
	var rumble := 0.0
	if world != null and p != null:
		var at := p.global_position
		if Reaper.inside(at):
			rumble = 0.2
		elif Cave.inside(at) or Tomb.inside(at):
			rumble = 0.2
			if Cave.inside(at):
				_drip -= dt
				if _drip <= 0.0:
					_drip = 1.2 + randf() * 3.5
					Snd.ambient("drip", 1.0, randf_range(-0.7, 0.7))
		elif House.inside(at):
			fire = maxf(0.0, 1.0 - _far(at, House.HEARTH) / 560.0) * 0.75
		elif Frostmore.inside(at):   # web: a harder wind, and no birds or crickets
			wind = 0.09 + _wind_strength(world) * 0.17
		else:
			outside = true
			wind = 0.035 + _wind_strength(world) * 0.13
			var dx := maxf(0.0, absf(at.x - world.river_x(at.y)) - WaterRules.RHW)
			water = maxf(0.0, 1.0 - dx / 520.0) * 0.16
			var lake := _far(at, world.lake) - float(world.d["LR"])
			water = maxf(water, maxf(0.0, 1.0 - maxf(0.0, lake) / 280.0) * 0.05)
	_fade("wind", wind, dt, 0.6, (360.0 + wind * 2200.0) / 450.0)
	_fade("river", water / 0.16 * 0.28, dt, 0.4)
	_fade("rumble", rumble, dt, 0.6)
	if outside:
		_bird -= dt
		if _bird <= 0.0:
			_bird = 2.5 + randf() * 6.0
			Snd.ambient("bird", 1.0, randf_range(-0.8, 0.8))
	if fire > 0.0:
		_crack -= dt
		if _crack <= 0.0:
			_crack = 0.04 + randf() * 0.22 / (fire + 0.25)
			Snd.ambient("crackle", fire, randf_range(-0.15, 0.15))

func _far(a: Vector2, b: Vector2) -> float:
	return Vector2(a.x - b.x, (a.y - b.y) / 0.78).length()

func _wind_strength(world: Node) -> float:
	for c in world.get_children():
		if c is Wind:
			return c.strength
	return 0.12

func _fade(name: String, target: float, dt: float, tau: float, rate := 1.0) -> void:
	var l: Dictionary = _loops[name]
	l["gain"] += (target - l["gain"]) * (1.0 - exp(-dt / tau))
	var p: AudioStreamPlayer = l["player"]
	var v: float = l["gain"] * l["vol"]
	if v < 0.001:
		p.stop()
		return
	p.volume_db = linear_to_db(v)
	p.pitch_scale = rate
	if not p.playing:
		p.play()

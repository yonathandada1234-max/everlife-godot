class_name Weather
extends Node
## Rain over Lostgreen (world expansion; data/weather.json). It comes every few days at no fixed hour, weakens
## fire, eats campfires faster and fills the old well. story.weather = {"next", "until", "wet"} in game minutes,
## so leaving, returning or reloading never rolls the sky again.

static var raining := false

var story: StoryState

static func num(key: String) -> float:
	return float(GameData.of("weather")["rain"][key])

## Under the open sky of Lostgreen.
static func outdoor(at: Vector2) -> bool:
	return not (Frostmore.inside(at) or Reaper.inside(at) or Cave.inside(at) or Tomb.inside(at) or House.inside(at))

static func wet(at: Vector2) -> bool:
	return raining and outdoor(at)

## What fire is worth at this spot.
static func fire_mult(at: Vector2) -> float:
	return num("fire_damage") if wet(at) else 1.0

## Central action: bring the weather up to the clock (which can jump: sleeping, skipping an hour).
static func advance(s: StoryState) -> void:
	var w: Dictionary = s.weather
	var now := s.clock
	if not w.has("next"):   # a new game, or a save from before there was weather
		var already := randf() < num("new_game_chance")
		w["next"] = now if already else now + randf_range(num("gap_min"), num("gap_max"))
		w["until"] = 0.0
		w["wet"] = 0.0
	for guard in 64:
		if float(w["until"]) > 0.0:   # it is raining
			if now < float(w["until"]):
				break
			_soak(s, float(w["until"]) - float(w["since"]))
			w["next"] = float(w["until"]) + randf_range(num("gap_min"), num("gap_max"))
			w["until"] = 0.0
		elif now >= float(w["next"]):
			w["since"] = float(w["next"])
			w["until"] = float(w["next"]) + randf_range(num("dur_min"), num("dur_max"))
		else:
			break
	raining = float(w["until"]) > 0.0
	if raining:
		_soak(s, now - float(w["since"]))

## Enough rain has fallen: the well holds water from then on.
static func _soak(s: StoryState, minutes: float) -> void:
	if minutes >= num("fill_after"):
		s.well_full = true

func _ready() -> void:
	advance(story)

func _physics_process(_dt: float) -> void:
	advance(story)

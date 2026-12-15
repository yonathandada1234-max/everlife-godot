class_name DayNight
extends RefCounted
## Day and night in the forest (web nightF, NS, NSP). `night` is set every tick by the WorldClock.

static var night := 0.0   # 0 = full day, 1 = full night

static func night_at(clock: float) -> float:
	var h := fmod(clock / 60.0, 24.0)
	if h >= 7.0 and h < 17.0:
		return 0.0
	if h >= 17.0 and h < 19.0:
		return (h - 17.0) / 2.0
	if h >= 19.0 or h < 5.0:
		return 1.0
	return 1.0 - (h - 5.0) / 2.0

## The dead hit harder and move faster at night.
static func damage_mult() -> float:
	return 1.5 if night > 0.5 else 1.0

static func speed_mult() -> float:
	return 1.25 if night > 0.5 else 1.0

static func clock_text(clock: float) -> String:
	var m := int(clock) % 1440
	return "Day %d · %02d:%02d" % [int(clock / 1440.0) + 1, m / 60, m % 60]

static func phase(clock: float) -> String:
	var hh := (int(clock) % 1440) / 60
	if hh < 6:
		return "Night"
	if hh < 11:
		return "Morning"
	if hh < 16:
		return "Afternoon"
	if hh < 18:
		return "Evening"
	return "Night"

class_name WorldClock
extends Node
## Game time in minutes (web WT): starts at 8:00, two game minutes per real second, stands still while someone talks.

var story: StoryState

func _physics_process(dt: float) -> void:
	if not DialogBox.is_open:
		story.clock += dt * 2.0
	DayNight.night = DayNight.night_at(story.clock)

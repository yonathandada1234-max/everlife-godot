class_name WorldClock
extends Node
## Game time in minutes (web WT): starts at 8:00, two game minutes per real second, stands still while someone talks.

var story: StoryState

func _physics_process(dt: float) -> void:
	if not DialogBox.is_open and not _beyond():
		story.clock += dt * 2.0
	DayNight.night = DayNight.night_at(story.clock)

## Web: time does not pass in Reaper's Gate.
func _beyond() -> bool:
	return get_tree().get_nodes_in_group("players").any(func(p): return Reaper.inside(p.global_position))

class_name VideoFit
extends AspectRatioContainer
## Keeps a video's proportions (VideoStreamPlayer alone would stretch it). cover = web object-fit:cover,
## otherwise web object-fit:contain.

var player := VideoStreamPlayer.new()

func _init(stream: VideoStream, cover: bool) -> void:
	stretch_mode = AspectRatioContainer.STRETCH_COVER if cover else AspectRatioContainer.STRETCH_FIT
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	player.stream = stream
	player.expand = true
	player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_dt: float) -> void:
	var tex := player.get_video_texture()
	if tex and tex.get_height() > 0:
		ratio = float(tex.get_width()) / tex.get_height()

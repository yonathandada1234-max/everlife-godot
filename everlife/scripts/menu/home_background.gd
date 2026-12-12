class_name HomeBackground
extends Control
## Web #hbg: the poster (home.jpg) under the looping muted video (home.mp4), covering the screen,
## plus a dark shade on the right (gradient 90deg: transparent at 40% -> rgba(10,6,16,.55)).
## The video fades in over .6 s once it starts playing.

const POSTER := preload("res://assets/ui/home.jpg")
var video: VideoStreamPlayer
var _faded := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("1d1626")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var ph := TextureRect.new()
	ph.texture = POSTER
	ph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED   # web: cover
	ph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ph)
	if ResourceLoader.exists(GameFlow.HOME_VIDEO):
		video = VideoStreamPlayer.new()
		video.stream = load(GameFlow.HOME_VIDEO)
		video.expand = true
		video.loop = true
		video.volume_db = -80.0           # web: muted
		video.modulate.a = 0.0
		video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		video.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(video)
		video.play()
	var shade := TextureRect.new()
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(10 / 255.0, 6 / 255.0, 16 / 255.0, 0.55)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(1, 0)
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

func _process(_dt: float) -> void:
	if video and not _faded and video.is_playing() and video.get_stream_position() > 0.0:
		_faded = true
		create_tween().tween_property(video, "modulate:a", 1.0, 0.6)

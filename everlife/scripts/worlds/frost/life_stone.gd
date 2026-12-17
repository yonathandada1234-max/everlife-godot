class_name LifeStone
extends Node2D
## The Stone of Life, under the old woman's tree once Mitzi is home again (web fsLifeHere, fsUpd).
## No marker and no message: walk over it.

const TILT := 0.78

var world: ForestWorld

func _ready() -> void:
	position = Frostmore.place("granny") + Vector2(-74, 26)
	visible = false

func _physics_process(_dt: float) -> void:
	visible = world.story.granny_st >= 2 and not world.story.life_found
	if not visible:
		return
	for p in get_tree().get_nodes_in_group("players"):
		if p.is_alive() and Vector2(p.global_position.x - position.x, (p.global_position.y - position.y) / TILT).length() < 28.0:
			world.story.life_found = true
			FeidStones.give(p, "life")
			SaveManager.request(get_tree())
			return

func _process(_dt: float) -> void:
	if visible and ViewUtil.near_view(self, global_position, 60.0):
		queue_redraw()

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 2, 10, 3.5, 14), Color(Color("2e2418"), 0.25))
	_batch.draw_texture_rect(FeidStones.icon("life", 1), Rect2(-13, -15, 26, 26), false)
	_batch.draw_circle(Vector2(0, -2), 9.0, Color(Color("d6283a"), 0.16 + 0.1 * sin(Time.get_ticks_msec() / 1000.0 * 1.7)))

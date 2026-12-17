class_name CrownDrop
extends Node2D
## The crown where the Bone King fell (web DROP / drawDrop). Walk over it to take it.

var taken := false

static func spawn(parent: Node, at: Vector2) -> void:
	var c := CrownDrop.new()
	c.position = at
	c.add_to_group("crown_drop")
	parent.add_child.call_deferred(c)

func _physics_process(_dt: float) -> void:
	for p in get_tree().get_nodes_in_group("players"):
		if not taken and p.is_alive() and Vector2(p.global_position.x - position.x, (p.global_position.y - position.y) / 0.78).length() < 30.0:
			taken = true
			for w in get_tree().get_nodes_in_group("worlds"):
				w.story.crown_taken = true
			ItemActions.receive(p, "crown")
			ItemActions.toast(p, "You got: Bone King’s Crown 👑")
			Snd.play("pick")
			queue_free()

func _process(_dt: float) -> void:
	queue_redraw()

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var up := Vector2(0, -14 + sin(Time.get_ticks_msec() / 300.0) * 4.0)
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	_batch.draw_circle(Vector2.ZERO, 12.0, Color(Color("2e2418"), 0.22))
	_batch.draw_set_transform(up, 0, Vector2.ONE)
	_batch.draw_circle(Vector2(0, -6), 20.0, Color(Color("f6d35c"), 0.35))
	_batch.draw_set_transform(up, 0, Vector2(1.5, 1.5))
	SkelArt.poly(_batch, [[-11, 7], [-13, -6], [-6, 0], [0, -10], [6, 0], [13, -6], [11, 7]], Color("d9a441"))
	SkelArt.oval(_batch, 0, 2, 2.5, 2.5, Color("cf4b3a"))

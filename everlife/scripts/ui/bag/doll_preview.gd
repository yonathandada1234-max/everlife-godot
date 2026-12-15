class_name DollPreview
extends Control
## The character standing in the bag, wearing what is equipped (web drawPreview).

var player: Node

func _draw() -> void:
	var w := size.x
	var h := size.y
	var crown: bool = player.state.bag.gear.get("head") != null
	var sc := minf(w / 90.0, h / (120.0 if crown else 104.0))
	var fsize := int(round(maxf(14.0, minf(w * 0.11, h * 0.075))))
	var y := maxf(fsize + 4.0, h * 0.84 - (78.0 if crown else 62.0) * sc)
	draw_string_outline(MenuStyle.FONT_TEXT, Vector2(0, y), "Stuph", HORIZONTAL_ALIGNMENT_CENTER, w, fsize, 6, Color(0.953, 0.91, 0.776, 0.95))
	draw_string(MenuStyle.FONT_TEXT, Vector2(0, y), "Stuph", HORIZONTAL_ALIGNMENT_CENTER, w, fsize, MenuStyle.INK)
	var holder := Node2D.new()
	holder.position = Vector2(w / 2.0, h * 0.84)
	holder.scale = Vector2(sc, sc)
	holder.draw.connect(func():   # the game's own drawing, in one batch: crisp edges at this size and round line ends like in the world
		var b := DrawBatch.new(holder)
		b.round_caps = true
		PlayerArt.draw(b, PlayerArt.pose(player.state.bag, 1.0, 0.0, 0.0, 0.0, Vector2.RIGHT))
		b.flush())
	for c in get_children():
		c.queue_free()
	add_child(holder)

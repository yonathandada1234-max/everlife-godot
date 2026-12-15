class_name BoneKingParts
extends Node2D
## The things around the Bone King that sort on their own: his stone throne, the chained hammer
## and the red warnings on the ground. A y-sorted holder, so each part is drawn at its own depth.

var boss: BoneKing
var throne := true   # the wizard's skeletons have none
var _throne := Node2D.new()
var _hammer := Node2D.new()
var _warn := Node2D.new()

func _ready() -> void:
	y_sort_enabled = true
	_throne.position = BoneKing.HOME + Vector2(0, -14)
	_warn.position = Vector2(0, -100000)   # under everything that stands
	for n in [_warn, _throne, _hammer]:
		add_child(n)
	_throne.visible = throne
	_throne.draw.connect(func(): _batched(_throne, func(c): BoneKingArt.throne(c)))
	_hammer.draw.connect(func(): _batched(_hammer, func(c): BoneKingArt.hammer(c, boss, _hammer.position)))
	_warn.draw.connect(func(): _batched(_warn, func(c): BoneKingArt.warning(c, boss, _warn.position)))

static func _batched(n: Node2D, paint: Callable) -> void:
	var b := DrawBatch.new(n)
	paint.call(b)
	b.flush()

func _process(_dt: float) -> void:
	if not is_instance_valid(boss):
		return
	_hammer.position = Vector2(boss.hammer.x, maxf(boss.hammer.y, boss.global_position.y + 1.0))
	if ViewUtil.near_view(self, boss.global_position, 800.0):   # far away: nobody sees them
		_hammer.queue_redraw()
		_warn.queue_redraw()
	if throne and ViewUtil.near_view(self, BoneKing.HOME, 200.0):
		_throne.queue_redraw()

class_name Campfire
extends Node2D
## A campfire (web FIRES, lightFire, fireDlg, doSleep, drawFire). Fire on a pile of three or more
## branches lights it; it burns 5 to 8 game hours, keeps the shades away and lets you sleep.

const TILT := 0.78
const RADIUS := 240.0   # web FR
const INK := Color("2e2418")

var story: StoryState
var until := 0.0
var dur := 300.0
var prio := 40
var button_kind := "sleep"

func _ready() -> void:
	add_to_group("campfires")
	add_to_group("interactables")
	var glow := FireGlow.new()
	add_child(glow)

## Fire touched this fallen branch: true if it and the branches around it became a campfire.
static func try_light(drop: DropItem, world: ForestWorld) -> bool:
	var pile := []
	for d in drop.get_tree().get_nodes_in_group("drops"):
		if d.id == "branch" and not d.is_queued_for_deletion() and Vector2(d.position.x - drop.position.x, (d.position.y - drop.position.y) / TILT).length() < 46.0:
			pile.append(d)
	if pile.size() < 3:
		return false
	pile = pile.slice(0, 6)
	var mid := Vector2.ZERO
	for d in pile:
		mid += d.position
		d.remove_from_group("drops")
		d.queue_free()
	mid /= pile.size()
	var hours := 60.0 * minf(8.0, 5.0 + pile.size() - 3.0)
	spawn(world, mid, world.story.clock + hours, hours)
	Snd.play("ignite", mid)
	ScreenFx.shake(3.0)
	SpellFx.burst(world.actors, mid, [Color("ff9a3c"), Color("f6d35c"), Color("e0552f")], 18, 140.0, 14.0)
	SaveManager.request(drop.get_tree())
	return true

static func spawn(world: ForestWorld, at: Vector2, until_clock: float, total: float) -> void:
	var f := Campfire.new()
	f.story = world.story
	f.position = at
	f.until = until_clock
	f.dur = total
	world.actors.add_child(f)

## Is there a fire within `range` of this point?
static func near(tree: SceneTree, at: Vector2, range_px: float) -> bool:
	for f in tree.get_nodes_in_group("campfires"):
		if Vector2(at.x - f.position.x, (at.y - f.position.y) / TILT).length() < range_px:
			return true
	return false

func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - position.x, (p.global_position.y - position.y) / TILT).length()

func can_interact(p: Node) -> bool:
	return interact_dist(p) < 80.0

func button_anchor() -> Vector2:
	return position + Vector2(0, -78)

func interact(p: Node) -> void:
	var d: DialogBox = get_tree().get_first_node_in_group("dialog")
	var h := maxi(1, int(roundf((until - story.clock) / 60.0)))
	d.show_dialog("Campfire", "The fire crackles softly. It will burn for about %d%s" % [h, " more hour." if h == 1 else " more hours."],
		[["Sleep", _sleep.bind(p)], ["Not now", d.close]])

## Web doSleep(): at night until six in the morning, by day at most three hours; never past the fire.
func _sleep(p: Node) -> void:
	var left := until - story.clock - 5.0
	var to_morning := fposmod(6.0 * 60.0 - fmod(story.clock, 1440.0), 1440.0)
	var time := minf(left, to_morning) if DayNight.night > 0.3 else minf(left, 180.0)
	time = maxf(20.0, time)
	story.clock += time
	DayNight.night = DayNight.night_at(story.clock)
	p.state.hp = p.state.max_hp
	get_tree().get_first_node_in_group("dialog").close()
	var hours := maxi(1, int(roundf(time / 60.0)))
	var hud := get_tree().get_first_node_in_group("hud")
	if hud:
		hud.fade()
		hud.toast("You slept for %d%s" % [hours, " hour." if hours == 1 else " hours."])
	for w in get_tree().get_nodes_in_group("worlds"):
		w.life.skip(time / 2.0)
	SaveManager.request(get_tree())

func _physics_process(dt: float) -> void:
	if not DialogBox.is_open and Weather.wet(position):   # the rain eats into what is left of it
		until -= dt * 2.0 * (Weather.num("campfire_burn") - 1.0)
	if story.clock >= until:
		DropItem.spawn(get_parent(), position + Vector2(6, 6), "coal")
		SpellFx.burst(get_parent(), position, [Color("9a9590"), Color("6b6560")], 10, 60.0, 10.0)
		remove_from_group("campfires")
		queue_free()

func _process(_dt: float) -> void:
	if ViewUtil.near_view(self, global_position, 100.0):
		queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var k := 0.55 + 0.45 * minf(1.0, (until - story.clock) / 60.0)
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 0, 46, 16), Color(1.0, 170 / 255.0, 80 / 255.0, 0.18))
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 1, 22, 8), Color(INK, 0.35))
	for i in 8:
		var a := i / 8.0 * TAU
		SkelArt.oval(_batch, cos(a) * 20.0, sin(a) * 7.5, 5, 3.6, Color("9a9586") if i % 2 else Color("8b8778"))
	for log_ in [[-13, 3, 12, -4], [-12, -4, 13, 3]]:
		_batch.draw_line(Vector2(log_[0], log_[1]), Vector2(log_[2], log_[3]), INK, 8.0)
		_batch.draw_line(Vector2(log_[0], log_[1]), Vector2(log_[2], log_[3]), Color("6b5238"), 5.0)
	for f in [[0, -6, 13, 0], [-6, -3, 9, 2], [6, -3, 9, 4]]:
		var kk: float = k * (1.0 + 0.2 * sin(t * 11.0 + f[3]) + 0.1 * sin(t * 17.0 + f[3] * 2.0))
		FireArt.draw(_batch, f[0], f[1], f[2] * 0.75 * kk, f[2] * 1.55 * kk)
	for i in 5:
		var ph := fmod(t * 0.8 + i * 0.21 + position.x * 0.001, 1.0)
		_batch.draw_rect(Rect2(sin(i * 2.3 + ph * 5.0) * 10.0 - 1.0, -14.0 - ph * 46.0, 2.2, 2.2), Color(Color("f6d35c"), 1.0 - ph))
	for i in 3:
		var ph := fmod(t * 0.35 + i / 3.0, 1.0)
		_batch.draw_circle(Vector2(sin(ph * 4.0 + i) * 7.0 + ph * 10.0, -30.0 - ph * 70.0), 5.0 + ph * 12.0, Color(Color("6b6560"), (1.0 - ph) * 0.28))

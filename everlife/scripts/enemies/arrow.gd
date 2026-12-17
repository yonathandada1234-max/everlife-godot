class_name Arrow
extends Node2D
## Enemy arrow: port of updArrows()/drawArrow(). Flies in a straight line, dies after 1 s, when it hits a tree
## (web blkObj at its ground point) or a player (not while the player is dashing).

const TILT := 0.78
const INK := Color("2e2418")
var vel := Vector2.ZERO
var dir := Vector2.RIGHT
var life := 1.0
var n := 1.25   # damage multiplier: damage = n * 20
var fiery := false   # a ghost's fireball: sets you burning
var drunk_shooter: Node = null   # loosed by a drunk archer: it strikes other foes too

func _ready() -> void:
	add_to_group("arrows")
	if fiery:
		add_to_group("reaper_lights")

func reaper_lights(add: Callable) -> void:
	add.call(global_position, 110.0, 0.8)

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	position += vel * dt
	life -= dt
	var dead := life <= 0.0
	if not dead and Reaper.inside(position):
		dead = not Reaper.walk(position + Vector2(0, 20), true)
	if not dead:
		var q := PhysicsPointQueryParameters2D.new()
		q.position = Vector2(position.x, position.y + 20.0)
		q.collision_mask = 8  # trees/rocks only (web blocked(...,fly=true) -> blkObj)
		dead = get_world_2d().direct_space_state.intersect_point(q, 1).size() > 0
	if not dead:
		for p in get_tree().get_nodes_in_group("players"):
			if p.dash > 0.0:
				continue
			var d := Vector2(position.x - p.global_position.x, (position.y + 20.0 - p.global_position.y) / TILT).length()
			if d < 16.0:
				if p.inv <= 0.0 and p.state.hp > 0:
					Snd.play("hit_arrow", p.global_position)
					p.take_damage(dir, 14.0, n)
					if fiery:
						Afflictions.of(p).ignite(3.0)
				dead = true
				break
	if not dead:
		for a in Allies.living(get_tree()):
			if Vector2(position.x - a.global_position.x, (position.y + 20.0 - a.global_position.y) / TILT).length() < 18.0:
				Allies.hurt(a, dir, 1.0)
				dead = true
				break
	if not dead:
		for g in NpcGuard.all:
			if g.here() and Vector2(position.x - g.global_position.x, (position.y + 20.0 - g.global_position.y) / TILT).length() < 18.0:
				g.struck()
				dead = true
				break
	if not dead:
		for bn in get_tree().get_nodes_in_group("bandit"):
			if bn.hp > 0 and Vector2(position.x - bn.global_position.x, (position.y + 20.0 - bn.global_position.y) / TILT).length() < 16.0:
				bn.bandit_damage(dir.angle(), 140.0, round(20.0 * n), true)  # web: dmgBN(angle,140,round(20*n),true)
				dead = true
				break
	if not dead and drunk_shooter:
		for o in get_tree().get_nodes_in_group("enemies"):
			if o == drunk_shooter or o.hp <= 0 or o.status.under or o.is_in_group("bandit"):
				continue
			if Vector2(position.x - o.global_position.x, (position.y + 20.0 - o.global_position.y) / TILT).length() < 20.0:
				o.magic_hit(maxi(1, int(20.0 * n)), dir, 140.0, null)
				dead = true
				break
	if dead:
		if life <= 0.0 and not fiery:   # flew its whole range: it drops and sticks in the ground
			StuckArrows.drop(self, position + Vector2(0, 20), vel, INK)
		queue_free()
	queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	if fiery:
		_draw_fireball()
		return
	_batch.draw_set_transform(Vector2(0, 20), 0, Vector2(1, 3.0 / 8.0))
	_batch.draw_circle(Vector2.ZERO, 8.0, Color(INK, 0.2))
	_batch.draw_set_transform(Vector2.ZERO, atan2(dir.y * TILT, dir.x), Vector2.ONE)
	_batch.draw_line(Vector2(-14, 0), Vector2(10, 0), INK, 4.0)
	_batch.draw_line(Vector2(-14, 0), Vector2(10, 0), Color("e8e0c8"), 2.0)
	SkelArt.poly(_batch, [[10, -4], [17, 0], [10, 4]], INK)

## Web drawFireball.
func _draw_fireball() -> void:
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 20, 7, 2.6), Color(0, 0, 0, 0.25))
	var back := Vector2.from_angle(atan2(dir.y * TILT, dir.x))
	for i in [3, 2, 1]:
		_batch.draw_circle(-back * i * 7.0, 7.0 - i, Color(224 / 255.0, 96 / 255.0, 46 / 255.0, [0.0, 0.5, 0.32, 0.18][i]))
	var r := 7.5 + sin(Time.get_ticks_msec() / 1000.0 * 20.0) * 0.8
	_batch.draw_circle(Vector2.ZERO, r + 1.0, INK)
	_batch.draw_circle(Vector2.ZERO, r - 1.0, Color("e0602e"))
	_batch.draw_circle(back * 1.5, 3.4, Color("ffd27a"))

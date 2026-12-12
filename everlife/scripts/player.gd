class_name Player
extends CharacterBody2D
## Reusable player. Instance as many times as needed. Never looked up by path: it joins group "players".
## Input does NOT live here: any controller (keyboard, touch, network) calls request_move().

const BASE_SPEED := 150.0  # web: mv = 150 * MSPD()
const TILT := 0.78         # web: vertical speed is multiplied by TILT (top-down perspective)

@export var state: PlayerState = PlayerState.new()

var move_intent := Vector2.ZERO  # length 0..1
var facing := Vector2.RIGHT
var face_side := 1.0             # web: P.fs (+1 right / -1 left)
var walk := 0.0                  # web: P.walk phase
var moving_blend := 0.0          # web: P._mv
var atk := 0.0        # web: P.atk (attack animation time left)
var acd := 0.0        # web: P.acd (attack cooldown)
var hit_done := true
var inv := 0.0        # web: P.inv (invincibility after a hit)
var flash := 0.0      # web: P.flash
var dead_t := 0.0
var spawn_pos := Vector2.ZERO

# Fists (web FISTS): dmg 5, cd .3. Range 80 * RG(); RG() = 0.65 without a weapon.
const FISTS_DMG := 5
const FISTS_CD := 0.3
const ATK_TIME := 0.25
const DEATH_TIME := 3.8  # web DS.T
# Dash (web): Space / dash button. P.dash=.17 s at 560 px/s (vertical * TILT), invulnerable, cancels attack.
const DASH_TIME := 0.17
const DASH_SPEED := 560.0
var dash := 0.0
var abilities := AbilityCaster.new()

func _ready() -> void:
	add_to_group("players")
	spawn_pos = global_position
	abilities.name = "Abilities"
	add_child(abilities)
	var aim := AimOverlay.new()
	aim.caster = abilities
	add_child(aim)

func is_alive() -> bool:
	return state.hp > 0

## Called by the world: camera limits (world size) and zoom (web: S = max(1, min(W,H)/480)).
func setup_camera(limits: Rect2, zoom: float) -> void:
	var cam: Camera2D = $Camera2D
	cam.limit_left = int(limits.position.x)
	cam.limit_top = int(limits.position.y)
	cam.limit_right = int(limits.end.x)
	cam.limit_bottom = int(limits.end.y)
	cam.zoom = Vector2(zoom, zoom)

## Central action: attack request (keyboard / touch button / later the network).
func request_attack() -> void:
	if state.hp <= 0 or acd > 0.0 or atk > 0.0 or dash > 0.0:
		return
	atk = ATK_TIME
	acd = FISTS_CD / Stats.attack_speed_mult(state)
	hit_done = false

## Central action: use the ability in slot 0 or 1.
func request_ability(slot: int) -> void:
	abilities.request_cast(slot)

## Central action: dash request (keyboard / touch button / later the network). No cooldown in the web game.
## Web talk/interact button: acts on the best nearby interactable (bandit, pushable stone, ...).
func request_interact() -> void:
	var t := Interact.pick(get_tree(), self)
	if t:
		t.interact(self)

func request_dash() -> void:
	if state.hp <= 0 or dash > 0.0:
		return
	dash = DASH_TIME
	atk = 0.0
	if move_intent.length() < 0.12:
		facing = Vector2(face_side, 0.0)
	else:
		facing = move_intent.normalized()
		if absf(move_intent.x) > 0.2:
			face_side = 1.0 if move_intent.x > 0.0 else -1.0

## Central action: take damage. Port of hurt(dx,dy,k,n): damage = max(1, n*20 - defense).
func take_damage(dir: Vector2, knock: float, n: float) -> void:
	if inv > 0.0 or dash > 0.0 or state.hp <= 0:
		return
	var share: Variant = abilities.on_hurt(n)   # Druid: thorns, poison blood, Living Armor
	if share is bool:
		return
	n *= float(share)
	var dmg := maxf(1.0, n * 20.0 - 0.0)  # defense is 0 for now (web does not round)
	state.hp = maxf(0.0, state.hp - dmg)
	flash = 0.5
	inv = 1.0
	move_and_collide(Vector2(dir.x, dir.y * TILT) * knock)
	if state.hp <= 0:
		dead_t = 0.0
		atk = 0.0

func _melee_hit() -> void:
	var aim := facing.angle()
	for e in get_tree().get_nodes_in_group("enemies"):
		var dx: float = e.global_position.x - global_position.x
		var dy: float = (e.global_position.y - global_position.y) / TILT
		var l := maxf(sqrt(dx * dx + dy * dy), 0.0001)
		var reach: float = e.hit_reach * 0.65  # RG() without weapon
		if l < reach and e.has_method("take_hit") and not e.status.under:
			var d := absf(angle_difference(atan2(dy, dx), aim))
			if d < 1.3:
				e.last_hit_by = self
				e.take_hit(Stats.melee_damage(state, FISTS_DMG), Vector2(dx / l, dy / l))

func _respawn() -> void:
	state.hp = state.max_hp
	global_position = spawn_pos
	inv = 1.0
	dead_t = 0.0
	atk = 0.0
	dash = 0.0
	rotation = 0.0

var river_side := 1.0   # web P.rs: which river bank the player was last on (see WaterRules)

## Central action: apply a movement request (called by input controllers).
func request_move(dir: Vector2) -> void:
	move_intent = dir.limit_length(1.0)

func _physics_process(dt: float) -> void:
	inv -= dt
	flash -= dt
	acd -= dt
	if state.hp <= 0:
		dead_t += dt
		velocity = Vector2.ZERO
		rotation = 1.4 * minf(1.0, dead_t / 0.35)  # web: g.rotate(1.4*min(1,DS.t/.35))
		if dead_t >= DEATH_TIME:
			_respawn()
		queue_redraw()
		return
	modulate.a = 0.5 if (dash > 0.0 or (flash > 0.0 and int(floor(flash * 20.0)) % 2 == 1)) else 1.0
	var al := move_intent.length()
	if al > 0.12 and atk <= 0.0 and dash <= 0.0:
		facing = move_intent / al
		if absf(move_intent.x) > 0.2:
			face_side = 1.0 if move_intent.x > 0.0 else -1.0
	var mv := BASE_SPEED * Stats.move_mult(state)
	velocity = Vector2(move_intent.x * mv, move_intent.y * mv * TILT)
	if atk > 0.0:
		atk -= dt
		velocity = Vector2(velocity.x * 0.35 + facing.x * 70.0, velocity.y * 0.35 + facing.y * 70.0 * TILT)
		if not hit_done and atk < 0.17:
			hit_done = true
			_melee_hit()
	if dash > 0.0:
		dash -= dt
		velocity = Vector2(facing.x * DASH_SPEED, facing.y * DASH_SPEED * TILT)
	var before := global_position
	move_and_slide()
	for world in get_tree().get_nodes_in_group("worlds"):
		world.constrain_player(self)
	var moved := global_position.distance_to(before)
	walk += dt * (12.0 if al > 0.12 else 0.0)
	moving_blend += ((1.0 if (moved > 0.15 or atk > 0.0 or dash > 0.0) else 0.0) - moving_blend) * 0.15
	queue_redraw()

# ---- Look: ported from drawPlayer() in the web game (no armor/gear yet) ----
const INK := Color("2e2418")
const SK := Color("ecc9a0")
const HC := Color("5b3a24")
const TUNIC := Color("f3eee2")

func _poly(pts: Array, fill: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	draw_colored_polygon(p, fill)
	var closed := p.duplicate()
	closed.append(p[0])
	draw_polyline(closed, INK, 1.4, true)

func _draw() -> void:
	var f := face_side
	var s := sin(walk) * 5.0
	var t := Time.get_ticks_msec() / 1000.0
	var br := sin(t * 2.3)
	var iw := 1.0 - moving_blend
	var bob := absf(sin(walk)) * -2.5 * (0.4 + 0.6 * moving_blend)
	# shadow
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	draw_circle(Vector2.ZERO, 15, Color(INK, 0.22))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# legs
	for leg in [[-3.6, s], [3.6, -s]]:
		var a := Vector2(leg[0], -14)
		var b := Vector2(leg[0] + leg[1], -1)
		draw_line(a, b, INK, 6.5, true)
		draw_line(a, b, SK, 3.4, true)
	for fx in [-3.6 + s, 3.6 - s]:
		draw_set_transform(Vector2(fx + f * 1.4, 0), 0, Vector2(1, 2.2 / 3.9))
		draw_circle(Vector2.ZERO, 3.9, Color("3a2a1e"))
	draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(1.0 + 0.025 * br * iw, 1.0 + 0.035 * br * iw))
	# back arm, shorts, tunic, neck
	var bx := -f * 8.5 + s * 0.5
	draw_line(Vector2(-f * 6.5, -31), Vector2(bx, -19), INK, 6.4, true)
	draw_line(Vector2(-f * 6.5, -31), Vector2(bx, -19), TUNIC, 3.6, true)
	draw_circle(Vector2(bx, -18.5), 2.6, SK)
	_poly([[-8.8,-16],[8.8,-16],[9.4,-9],[1.2,-9],[0,-11.5],[-1.2,-9],[-9.4,-9]], TUNIC)
	draw_line(Vector2(-8.6, -14), Vector2(8.6, -14), Color("9bb3c9"), 1.3)
	_poly([[-7.6,-13],[-7,-30],[-4.5,-34.5],[4.5,-34.5],[7,-30],[7.6,-13]], TUNIC)
	draw_rect(Rect2(-2.4, -38.5, 4.8, 4.5), SK)
	# head (mirrored by facing)
	draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(f * (1.0 + 0.025 * br * iw), 1.0 + 0.035 * br * iw))
	_ellipse(Vector2(0, -46), 9.6, 10.4, SK)
	_poly([[-10,-43],[-11,-50],[-8.5,-55.5],[-3,-58.5],[3.5,-58],[8.5,-54.5],[10.6,-49],[9.5,-48.4],[7.5,-51.6],[4,-50],[1.5,-52.2],[-1.5,-49.6],[-4.5,-48.6],[-5.6,-44],[-7.5,-39.5],[-10,-40]], HC)
	_ellipse(Vector2(-3.9, -44.5), 1.9, 2.7, SK)
	if fmod(t, 4.1) < 0.13:
		draw_line(Vector2(1.2, -45.4), Vector2(4, -45.4), INK, 1.4)
		draw_line(Vector2(5.4, -45.4), Vector2(8.2, -45.4), INK, 1.4)
	else:
		draw_circle(Vector2(2.6, -45.6), 1.5, INK)
		draw_circle(Vector2(6.8, -45.6), 1.5, INK)
	draw_line(Vector2(1.2, -48.6), Vector2(3.8, -49.1), HC, 1.5)
	draw_line(Vector2(5.6, -49.1), Vector2(8.2, -48.6), HC, 1.5)
	# front arm + fist (punch reaches toward the aim while attacking)
	draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(1.0 + 0.025 * br * iw, 1.0 + 0.035 * br * iw))
	var hx := f * 10.0
	var hy := -22.0
	var hpx := hx + f
	var hpy := hy + 4.0
	if atk > 0.0:
		var pp := sin(PI * (1.0 - atk / ATK_TIME))
		var ang := facing.angle()
		hpx = hx + cos(ang) * (6.0 + pp * 14.0)
		hpy = hy + sin(ang) * (6.0 + pp * 14.0) * TILT
	draw_line(Vector2(f * 6.5, -31), Vector2(hpx, hpy), INK, 6.4, true)
	draw_line(Vector2(f * 6.5, -31), Vector2(hpx, hpy), SK, 3.6, true)
	draw_circle(Vector2(hpx, hpy), 4.2, INK)
	draw_circle(Vector2(hpx, hpy), 2.9, SK)

func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 25:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
	draw_polyline(pts, INK, 2.0, true)

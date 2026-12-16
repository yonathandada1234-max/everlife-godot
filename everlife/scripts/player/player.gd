class_name Player
extends CharacterBody2D
## Reusable player. Instance as many times as needed. Never looked up by path: it joins group "players".
## Input does NOT live here: any controller (keyboard, touch, network) calls request_move().

const BASE_SPEED := 150.0  # web: mv = 150 * MSPD()
const TILT := 0.78         # web: vertical speed is multiplied by TILT (top-down perspective)

@export var state: PlayerState = PlayerState.new()

var move_intent := Vector2.ZERO  # length 0..1
var facing := Vector2.RIGHT
var hurt_dir := Vector2.ZERO   # web P.hdx/hdy: which way the last blow pushed (see HitFx)
var face_side := 1.0             # web: P.fs (+1 right / -1 left)
var walk := 0.0                  # web: P.walk phase
var moving_blend := 0.0          # web: P._mv
var atk := 0.0        # web: P.atk (attack animation time left)
var acd := 0.0        # web: P.acd (attack cooldown)
var hit_done := true
var scripted := false   # a story moment holds the player still
var chv := 0.0        # web: P.chv, how charged this attack is
var charge := AttackCharge.new()
var inv := 0.0        # web: P.inv (invincibility after a hit)
var flash := 0.0      # web: P.flash
var dead_t := 0.0
var spawn_pos := Vector2.ZERO

# Weapon damage and cooldown come from the equipped item (data/items.json). Range 80 * RG(): 1 armed, 0.65 bare-handed.
const ATK_TIME := 0.25
const DEATH_TIME := 3.8  # web DS.T
# Dash (web): Space / dash button. P.dash=.17 s at 560 px/s (vertical * TILT), invulnerable, cancels attack.
const DASH_TIME := 0.17
const DASH_SPEED := 560.0
var dash := 0.0
var _step_k := 0
var abilities := AbilityCaster.new()

var slip := 0.0
var slip_vel := Vector2.ZERO

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_batch.round_caps = true
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	add_to_group("players")
	Smooth.on(self)   # the camera, a child, glides with it
	spawn_pos = global_position
	abilities.name = "Abilities"
	add_child(abilities)
	var aim := AimOverlay.new()
	aim.caster = abilities
	add_child(aim)
	add_child(charge)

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
## `charged` 0..1 and `aim` come from holding and dragging the attack button.
func request_attack(charged := 0.0, aim := Vector2.ZERO) -> void:
	if aim != Vector2.ZERO:
		facing = aim
		if absf(aim.x) > 0.2:
			face_side = 1.0 if aim.x > 0.0 else -1.0
	if scripted or state.hp <= 0 or acd > 0.0 or atk > 0.0 or dash > 0.0 or Afflictions.is_frozen(self):
		return
	if aim == Vector2.ZERO:
		LockOn.face(self)
	chv = charged
	atk = ATK_TIME
	acd = float(ItemData.weapon(state.bag.weapon_id())["cd"]) / (Stats.attack_speed_mult(state) + abilities.druid.attack_speed_bonus() + abilities.feid.passives.aspd_bonus())
	hit_done = false
	var w: String = state.bag.weapon_id()
	if w in ["bow", "wand", "twand"]:
		return   # they shoot when the arm comes down
	_brush_plants()
	Snd.play("swing_fists" if w in ["", "fists"] else ("swing_lsword" if w == "lsword" else ("swing_hammer" if w == "yhammer" else "swing")))

func _brush_plants() -> void:
	for o in get_tree().get_nodes_in_group("trees"):
		var v := Vector2(o.global_position.x - global_position.x, (o.global_position.y - global_position.y) / 0.78)
		if v.length() < 75.0 and absf(v.angle_to(Vector2(facing.x, facing.y))) < 1.3:
			o.hit_shake()
			if o.data.get("lk", 0):
				get_tree().call_group("mermaid", "reed_hit", self)

## Central action: use the ability in slot 0 or 1.
func request_ability(slot: int) -> void:
	if not Afflictions.is_frozen(self):
		abilities.request_cast(slot)

## Central action: dash request (keyboard / touch button / later the network). No cooldown in the web game.
## Web talk/interact button: acts on the best nearby interactable (bandit, pushable stone, ...).
func request_interact() -> void:
	var t := Interact.pick(get_tree(), self)
	if t:
		t.interact(self)

func request_dash() -> void:
	if scripted or state.hp <= 0 or dash > 0.0 or Afflictions.is_frozen(self) or not dash_ready():
		return
	_dash_chain += 1
	_dash_rested = 0.0
	dash = DASH_TIME
	Snd.play("dash")
	abilities.feid.passives.on_dash()
	atk = 0.0
	if move_intent.length() < 0.12:
		facing = Vector2(face_side, 0.0)
	else:
		facing = move_intent.normalized()
		if absf(move_intent.x) > 0.2:
			face_side = 1.0 if move_intent.x > 0.0 else -1.0

## Two dashes to a burst: a short gap after the first, a longer rest after the second. Resting that long
## after a single dash starts a new burst.
func dash_ready() -> bool:
	var d: Dictionary = GameData.of("progression")["dash"]
	if _dash_chain == 0 or _dash_rested >= float(d["rest"]):
		return true
	return _dash_chain == 1 and _dash_rested >= float(d["gap"])

## Central action: take damage. Port of hurt(dx,dy,k,n): damage = max(1, n*20 - defense).
func take_damage(dir: Vector2, knock: float, n: float) -> void:
	if inv > 0.0 or dash > 0.0 or state.hp <= 0:
		return
	var share: Variant = abilities.on_hurt(dir, n)   # Feid Shield, Druid thorns / poison blood / Living Armor
	if share is bool:
		return
	n *= float(share)
	var dmg := maxf(1.0, n * 20.0 - state.bag.armor())  # web: damage minus worn armor (not rounded)
	hurt_dir = dir
	state.hp = maxf(0.0, state.hp - dmg)
	Snd.play("hurt")
	flash = 0.5
	inv = 1.0
	move_and_collide(Vector2(dir.x, dir.y * TILT) * knock)
	if state.hp <= 0:
		dead_t = 0.0
		atk = 0.0

## Web PD(): round(wDmg * charge * empowerment); wDmg includes Feid Infusion.
func attack_damage(mult: float) -> int:
	var magic := String(ItemData.weapon(state.bag.weapon_id()).get("tag", "")).begins_with("Magic")
	var feid := abilities.feid.passives
	var up := feid.empower() + abilities.druid.attack_bonus(not magic) + (feid.overflow() if magic else 0.0)
	return int(roundf((Stats.weapon_damage(state) + feid.infusion(mult > 1.001)) * mult * up))

func _strike() -> void:
	LockOn.face(self)   # web: the lock also decides at the moment the blow lands
	var w: String = state.bag.weapon_id()
	if w in ["bow", "wand"]:
		Projectile.shoot(self, facing.angle(), w == "wand", 1.0 + chv)
	elif w == "twand":
		ThunderWand.cast(self, facing.angle(), 1.0 + chv)
	else:
		_melee_hit()

func _melee_hit() -> void:
	var rg := (1.0 if state.bag.weapon_id() != "" else 0.65) * (1.0 + chv * 0.3)   # web RG()
	for ward in get_tree().get_nodes_in_group("wards"):
		for r in range(24, int(98.0 * rg) + 1, 12):
			var at := global_position + Vector2(facing.x * r, facing.y * r * TILT)
			if ward.covers(at, 8.0):
				ward.hit(at)
				break
	var aim := facing.angle()
	for soul in get_tree().get_nodes_in_group("souls") + get_tree().get_nodes_in_group("strikables"):
		soul.try_hit(self, aim, rg)
	var before := FeidStones.snapshot(self)
	var struck := false
	var first: Node = null
	for e in get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("animals"):
		var dx: float = e.global_position.x - global_position.x
		var dy: float = (e.global_position.y - global_position.y) / TILT
		var l := maxf(sqrt(dx * dx + dy * dy), 0.0001)
		var reach: float = e.hit_reach * rg  
		if l < reach and e.has_method("take_hit") and not e.status.under:
			var d := absf(angle_difference(atan2(dy, dx), aim))
			if d < 1.3:
				e.last_hit_by = self
				var dmg := int(roundf(attack_damage(1.0 + chv) * e.status.taken()))
				if not struck:   # web: one weapon sample per swing, in place of the bone sound
					struck = true
					var w: String = state.bag.weapon_id()
					Snd.play("hit_punch" if w in ["", "fists"] else ("hit_lsword" if w == "lsword" else ("hit_hammer" if w == "yhammer" else "hit_sword")), e.global_position)
				e.quiet_hit = true
				var hp0: float = e.hp
				e.take_hit(dmg, Vector2(dx / l, dy / l))
				abilities.druid.on_weapon_hit(hp0 - maxf(0.0, e.hp))
				if first == null and e is EnemyBase:
					first = e
	if first:
		abilities.on_weapon_attack(first, attack_damage(1.0 + chv))
	FeidStones.steal(self, before)

func _respawn() -> void:
	get_tree().call_group("bosses", "on_player_respawn")
	Afflictions.of(self).clear()
	state.hp = state.max_hp
	global_position = spawn_pos
	$Camera2D.position = Vector2.ZERO
	reset_physics_interpolation()
	get_tree().call_group("worlds", "camera_outside", self)
	inv = 1.0
	dead_t = 0.0
	atk = 0.0
	dash = 0.0
	slip = 0.0
	rotation = 0.0

var _dash_chain := 0         # dashes used in this burst
var _dash_rested := 9.0      # time since the last dash ended
var river_side := 1.0   # web P.rs: which river bank the player was last on (see WaterRules)

## Lost footing on ice: carried the way you were going, a little faster, for a moment (web P.slip, P.sv).
func start_slip(v: Vector2) -> void:
	slip = 0.75
	slip_vel = v * 1.15
	atk = 0.0

## Central action: apply a movement request (called by input controllers).
func request_move(dir: Vector2) -> void:
	move_intent = Vector2.ZERO if scripted else dir.limit_length(1.0)

func _physics_process(dt: float) -> void:
	inv -= dt
	flash -= dt
	acd -= dt
	if state.hp <= 0:
		dead_t += dt
		velocity = Vector2.ZERO
		rotation = 1.4 * minf(1.0, dead_t / 0.35)  # web: g.rotate(1.4*min(1,DS.t/.35))
		if dead_t >= DEATH_TIME:
			var passage := get_tree().get_first_node_in_group("passages")
			if passage:
				passage.die(self)   # web: every death leads to Reaper's Gate
			else:
				_respawn()
		queue_redraw()
		return
	if Afflictions.is_frozen(self):   # no moving, no striking
		velocity = Vector2.ZERO
		atk = 0.0
		dash = 0.0
		slip = 0.0
		queue_redraw()
		return
	modulate.a = 0.5 if (dash > 0.0 or (flash > 0.0 and int(floor(flash * 20.0)) % 2 == 1)) else 1.0
	var al := move_intent.length()
	if al > 0.12 and atk <= 0.0 and dash <= 0.0:
		facing = move_intent / al
		if absf(move_intent.x) > 0.2:
			face_side = 1.0 if move_intent.x > 0.0 else -1.0
	var mv := BASE_SPEED * (Stats.move_mult(state) + abilities.feid.passives.move_bonus()) * Afflictions.speed_mult(self)
	velocity = Vector2(move_intent.x * mv, move_intent.y * mv * TILT)
	if atk > 0.0:
		atk -= dt
		velocity = Vector2(velocity.x * 0.35 + facing.x * 70.0, velocity.y * 0.35 + facing.y * 70.0 * TILT)
		if not hit_done and atk < 0.17:
			hit_done = true
			_strike()
	if dash <= 0.0:
		_dash_rested += dt
		if _dash_rested >= float(GameData.of("progression")["dash"]["rest"]):
			_dash_chain = 0
	if dash > 0.0:
		dash -= dt
		velocity = Vector2(facing.x * DASH_SPEED, facing.y * DASH_SPEED * TILT)
	if slip > 0.0:   # no steering on ice; a dash breaks out of it
		slip -= dt
		if dash > 0.0:
			slip = 0.0
		else:
			velocity = slip_vel
	var before := global_position
	move_and_slide()
	for world in get_tree().get_nodes_in_group("worlds"):
		world.constrain_player(self)
	var moved := global_position.distance_to(before)
	walk += dt * (12.0 if al > 0.12 else 0.0)
	_step_sound()
	moving_blend += ((1.0 if (moved > 0.15 or atk > 0.0 or dash > 0.0) else 0.0) - moving_blend) * 0.15
	Smooth.step(self)
	queue_redraw()

## A footstep every half turn of the walk (web: k = floor(walk / PI)).
func _step_sound() -> void:
	var k := int(floor(walk / PI))
	if k == _step_k:
		return
	_step_k = k
	if dash <= 0.0:
		for world in get_tree().get_nodes_in_group("worlds"):
			Snd.play("step_" + world.step_surface(global_position))

func _paint() -> void:
	var pose := PlayerArt.pose(state.bag, face_side, walk, moving_blend, atk, facing)
	pose["chv"] = chv
	PlayerArt.draw(_batch, pose)

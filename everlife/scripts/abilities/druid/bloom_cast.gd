class_name BloomCast
extends RefCounted
## Bloom of Life: growing the flower (web castBloom).

static func cast(dp: DruidPowers, at: Variant) -> bool:
	var pos := dp.player.global_position + Vector2(dp.player.facing.x * 34.0, dp.player.facing.y * 34.0 * AbilityWorld.TILT + 6.0)
	if at != null:
		pos = at
	var R := dp.num("bloom", "R") * (1.0 + dp.num("bloom", "R_r") * dp.rk("d_bloom", "rad"))
	var n := int(dp.num("bloom", "pulses") + dp.num("bloom", "pulse_r") * dp.rk("d_bloom", "pulse"))
	var h := dp.num("bloom", "heal") + dp.num("bloom", "heal_r") * dp.rk("d_bloom", "nect")
	for b in dp.alive_list(dp.blooms):
		b.queue_free()
	dp.blooms.clear()
	_flower(dp, pos, R, n, h, dp.num("bloom", "first"), 1.0)
	if dp.rk("d_bloom", "twin") > 0:
		var off := Vector2(-70.0 if dp.player.face_side > 0 else 70.0, 10.0)
		_flower(dp, pos + off, R * dp.num("bloom", "twin_R"), n, h * dp.num("bloom", "twin_heal"), 1.2, 0.7)
	SpellFx.burst(dp.caster.world(), pos, SpellFx.LEAVES, 16, 120.0, 20.0)
	Snd.play("ward", pos)
	return true

static func _flower(dp: DruidPowers, pos: Vector2, R: float, n: int, h: float, first: float, s: float) -> void:
	var b := BloomFlower.new()
	b.powers = dp
	b.R = R
	b.left = n
	b.heal_n = h
	b.next = first
	b.size = s
	dp.spawn(b, pos)
	dp.blooms.append(b)

class_name BloomCast
extends RefCounted
## Bloom of Life: growing the flower (web castBloom).

static func cast(dp: DruidPowers, at: Variant) -> bool:
	var pos := dp.player.global_position + Vector2(dp.player.facing.x * 34.0, dp.player.facing.y * 34.0 * AbilityWorld.TILT + 6.0)
	if at != null:
		pos = at
	for b in dp.alive_list(dp.blooms):
		b.queue_free()
	dp.blooms.clear()
	var st := DruidStats.bloom(dp.caster.state())
	var b := BloomFlower.new()
	b.powers = dp
	b.st = st
	b.R = st["R"]
	b.left = st["pulses"]
	b.next = dp.num("bloom", "first")
	dp.spawn(b, pos)
	dp.blooms.append(b)
	SpellFx.burst(dp.caster.world(), pos, SpellFx.LEAVES, 16, 120.0, 20.0)
	Snd.play("ward", pos)
	return true

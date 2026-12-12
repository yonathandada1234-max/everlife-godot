extends SceneTree
var fails := 0
const S := "C:/Users/97250/AppData/Local/Temp/claude/s/070451277114/scratchpad/"
func ok(c: bool, what: String) -> void:
	if not c: fails += 1
	print(("ok   " if c else "FAIL ") + what)
func wait(sec: float) -> void:
	var end := Time.get_ticks_msec() + int(sec * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame
func shot(n: String) -> void:
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(S + n + ".png")
func _init() -> void:
	DirAccess.make_dir_recursive_absolute("user://test_saves")
	load("res://scripts/save/save_store.gd").folder = "user://test_saves/"
	var gf = load("res://scripts/menu/game_flow.gd")
	await process_frame
	gf.editor = false
	gf.start_mode = "new"
	change_scene_to_file("res://main.tscn")
	await wait(3.5)
	var p = get_nodes_in_group("players")[0]
	var rg = get_nodes_in_group("reapers")[0]
	p.state.max_hp = 9999.0
	p.state.hp = 9999.0
	rg.enter(p)
	var g: Array = get_nodes_in_group("ghosts")
	ok(g.size() == 8 and get_nodes_in_group("souls").size() == 7, "8 ghosts, 7 souls")
	var by := {}
	for q in g:
		if not by.has(q.kind): by[q.kind] = q
	p.global_position = by["frost"].global_position + Vector2(-50, 10)
	var chilled := false
	var burnt := false
	var buffed := false
	for i in 500:
		await process_frame
		for c in p.get_children():
			if c.get_script() and c.get_script().resource_path.ends_with("afflictions.gd"):
				chilled = chilled or c.chill > 0.0
				burnt = burnt or c.burn > 0.0
		buffed = buffed or g.any(func(q): return q.buffed)
		if i == 150: await shot("gh1")
		if i == 330: await shot("gh2")
	for q in g:
		if q != by["fire"]: q.hp = 0
	var spot: Vector2 = by["fire"].global_position + Vector2(-240, 0)
	for i in 900:
		p.global_position = spot
		p.inv = 0.0
		await process_frame
		for c in p.get_children():
			if c.get_script() and c.get_script().resource_path.ends_with("afflictions.gd"):
				burnt = burnt or c.burn > 0.0
		if burnt: break
	for q in g:
		if q != by["fire"]:
			q.hp = q.max_hp
			q.burst_done = false
			q.mark_rewarded()
	rg.reset()
	p.state.hp = 9999.0
	ok(chilled, "frost slows")
	ok(burnt, "fire burns")
	ok(buffed, "support strengthens")
	var f = by["frost"]
	await wait(0.3)
	f.magic_hit(500, Vector2.RIGHT, 0.0, p)
	await wait(0.2)
	await shot("gh3")
	await wait(1.0)
	ok(f.hp <= 0 and p.state.xp > 0, "ghost dies and gives xp %d" % p.state.xp)
	var soul = get_nodes_in_group("souls")[0]
	p.global_position = soul.global_position + Vector2(-45, 0)
	p.state.hp = 100.0
	p.inv = 999.0
	soul._sc = 0.01
	await wait(3.0)
	await shot("gh4")
	ok(soul._say > 0.0 or soul._line != "", "the soul speaks")
	p.global_position = soul.global_position + Vector2(-45, 0)
	p.facing = Vector2.RIGHT
	p.request_attack()
	await wait(1.0)
	ok(not soul.alive and p.state.hp >= 125.0, "freed and healed %d" % int(p.state.hp))
	print("fps ", Performance.get_monitor(Performance.TIME_FPS))
	load("res://scripts/save/save_store.gd").clear(false)
	print("fails=", fails)
	quit()

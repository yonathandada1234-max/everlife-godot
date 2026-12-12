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
	var world = get_nodes_in_group("worlds")[0]
	var rg = get_nodes_in_group("reapers")[0]
	p.inv = 999.0
	var t0 := Time.get_ticks_msec()
	rg.enter(p)
	await wait(2.0)
	var clock: float = world.story.clock
	await wait(1.0)
	ok(world.story.clock == clock, "time stands still")
	ok(world.music_track(p) == "reaper", "music")
	await shot("rg1")
	var spots := {"rg2": Vector2(130000 + 1100, 1300), "rg3": Vector2(130000 + 3980, 2420), "rg4": Vector2(130000 + 1240, 1050), "rg5": Vector2(130000 + 250, 1470)}
	for n in spots:
		p.global_position = spots[n]
		await wait(1.2)
		await shot(n)
		print("fps ", n, " ", Performance.get_monitor(Performance.TIME_FPS))
	var before: Vector2 = p.global_position
	p.global_position = Vector2(130000 + 100, 1000)
	p.request_move(Vector2.LEFT)
	for i in 240:
		p.request_move(Vector2.LEFT)
		await physics_frame
	ok(p.global_position.x > 130000 + 18, "the edge stops you")
	load("res://scripts/save/save_store.gd").clear(false)
	print("fails=", fails)
	quit()

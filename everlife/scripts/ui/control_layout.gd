class_name ControlLayout
extends RefCounted
## Where the touch buttons stand and how big they are (web LAY, localStorage "everlifeLayout").
## p: id -> [x, y] as fractions of the screen; sc: size of all of them; jf: joystick fixed in place.
## A setting of this device, apart from the game save.

const DEFAULT_PATH := "layout.json"

static var p := {}
static var sc := 1.0
static var jf := false
static var _loaded := false

static func _path() -> String:
	return SaveStore.folder + DEFAULT_PATH

static func ensure() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(_path()):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(_path()))
	if d is Dictionary:
		p = d.get("p", {})
		p.erase("crystal")   # the old Crystal button no longer exists
		sc = clampf(float(d.get("sc", 1.0)), 0.7, 1.5)
		jf = bool(d.get("jf", false))

static func save() -> void:
	var f := FileAccess.open(_path(), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"p": p, "sc": sc, "jf": jf}))

static func reset() -> void:
	p = {}
	sc = 1.0
	jf = false

static func size_scale() -> float:
	ensure()
	return sc * Mobile.ui_k()

## The middle of button `id`: where the player put it, else `normal`.
static func at(id: String, normal: Vector2, screen: Vector2) -> Vector2:
	ensure()
	if p.has(id):
		return Vector2(p[id][0], p[id][1]) * screen
	if Mobile.on():
		var spot: Variant = Mobile.spot(id, screen)
		if spot != null:
			return spot
	return normal

## Draw calls after this come out size_scale() times bigger around `c`.
static func scale_around(item: Object, c: Vector2, k := 0.0) -> void:
	if k <= 0.0:
		k = size_scale()
	item.draw_set_transform(c * (1.0 - k), 0.0, Vector2(k, k))

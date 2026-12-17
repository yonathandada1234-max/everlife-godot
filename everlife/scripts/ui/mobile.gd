class_name Mobile
extends RefCounted
## Mobile mode: phones and tablets, where a finger is the main pointer. Bigger touch buttons placed for
## thumbs, and fewer particles. A desktop keeps the web game's own sizes. Test on a PC with `-- --mobile`.

const MARGIN := 40.0        # from the screen edges, in game units (the screen is at least 648 high)
const PHONE_SIDE := 600.0   # a shorter CSS side than this is a phone

static var _on := -1
static var _k := 1.0

static func on() -> bool:
	if _on < 0:
		_detect()
	return _on == 1

static func _detect() -> void:
	var yes := OS.get_cmdline_user_args().has("--mobile") or OS.has_feature("mobile")
	var side := 390.0
	if OS.has_feature("web"):
		yes = yes or bool(JavaScriptBridge.eval("matchMedia('(pointer: coarse)').matches"))
		side = float(JavaScriptBridge.eval("Math.min(innerWidth, innerHeight)"))
	elif OS.has_feature("mobile"):   # the app: the short side in the same units a phone browser uses (160 per inch)
		var px := DisplayServer.screen_get_size()
		side = mini(px.x, px.y) * 160.0 / maxf(DisplayServer.screen_get_dpi(), 160.0)
	_on = 1 if yes else 0
	# the smaller the phone, the bigger the buttons must be drawn to stay under a thumb
	_k = 1.0 if not yes else (clampf(640.0 / side, 1.5, 1.8) if side < PHONE_SIDE else 1.25)

## How many times bigger the touch buttons are than on a desktop.
static func ui_k() -> float:
	on()
	return _k

## Fewer bits of blood, dirt and leaves on a phone.
static func fewer(n: int) -> int:
	return (n + 1) / 2 if on() else n

## True on every other frame of a phone: slow idle animation need not be repainted more often.
static func rest() -> bool:
	return on() and Engine.get_process_frames() % 2 == 1

## Where a button stands on a phone before the player moves it. Null = no special place.
static func spot(id: String, s: Vector2) -> Variant:
	var k := ui_k()
	var m := MARGIN
	var atk := Vector2(s.x - m - 38 * k, s.y - m - 38 * k)
	var dash := Vector2(atk.x - 68 * k - 18, s.y - m - 30 * k)
	var ab0 := Vector2(dash.x, dash.y - 54 * k - 18)
	var q0 := Vector2(dash.x - 52 * k - 22, s.y - m - 22 * k)
	var top := 20 * k + 18
	var right := s.x - m - 20 * k
	var step := 40 * k + 20
	match id:
		"joy": return Vector2(m + 70 * k, s.y - m - 70 * k)
		"atk": return atk
		"ammo": return atk + Vector2(9 * k, -111 * k - 48)
		"dash": return dash
		"lock": return Vector2(atk.x + 9 * k, atk.y - 57 * k - 24)
		"ab0": return ab0
		"ab1": return ab0 + Vector2(-48 * k - 16, 8)
		"q0": return q0
		"q1": return q0 + Vector2(-44 * k - 14, 0)
		"pause": return Vector2(right, top)
		"bag": return Vector2(right - step, top)
		"map": return Vector2(right - step * 2, top)
	return null

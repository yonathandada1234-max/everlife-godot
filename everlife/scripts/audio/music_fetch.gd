class_name MusicFetch
extends Node
## On the web the music is not inside the game download (it would double it): each track is fetched from
## the site the first time it is wanted, in the background, and kept. Elsewhere tracks load from the project.

const WEB_DIR := "audio/"   # next to index.html (copied there when the web build is published)

var _streams := {}    # file -> AudioStream (null while it downloads)
var _busy := ""       # one download at a time
var _queue: Array = []

## The track, or null while it is still on its way (ask again next frame).
func stream(file: String) -> AudioStream:
	if _streams.has(file):
		return _streams[file]
	if file == _busy or file in _queue:   # on its way
		return null
	var path := "res://assets/audio/" + file
	if ResourceLoader.exists(path):
		_streams[file] = load(path)
	elif OS.has_feature("web"):
		want(file)
		return null
	else:
		_streams[file] = null
	return _streams[file]

## True once a download was tried and gave nothing (the track stays silent).
func failed(file: String) -> bool:
	return _streams.has(file) and _streams[file] == null

## Start fetching a track that will be needed (no-op when it is here or on its way).
func want(file: String) -> void:
	if _streams.has(file) or file == _busy or file in _queue:
		return
	if ResourceLoader.exists("res://assets/audio/" + file):
		return
	_queue.append(file)
	_next()

func _next() -> void:
	if _busy != "" or _queue.is_empty():
		return
	_busy = _queue.pop_front()
	var req := HTTPRequest.new()
	add_child(req)
	req.request_completed.connect(_got.bind(req, _busy))
	if req.request(_base() + WEB_DIR + _busy) != OK:
		_got(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray(), req, _busy)

## The page's own folder (HTTPRequest needs a full address).
static func _base() -> String:
	var href := str(JavaScriptBridge.eval("location.href.split('?')[0].split('#')[0]"))
	return href.substr(0, href.rfind("/") + 1)

func _got(result: int, code: int, _h: PackedStringArray, body: PackedByteArray, req: HTTPRequest, file: String) -> void:
	req.queue_free()
	if result == HTTPRequest.RESULT_SUCCESS and code == 200 and body.size() > 0:
		var s := AudioStreamMP3.new()
		s.data = body
		_streams[file] = s
	else:
		_streams[file] = null   # silent, as when a track is missing
	_busy = ""
	_next()

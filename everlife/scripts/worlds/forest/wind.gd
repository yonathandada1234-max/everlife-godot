class_name Wind
extends Node
## Port of updWind(): gusts every 28-58 s, 3-4.5 s long. strength is the web WS (0.12 calm .. 1 gust).

var strength := 0.12
var _wg := 0.0
var _wgt := 0.0

func _process(dt: float) -> void:
	_wgt -= dt
	if _wgt <= 0.0 and _wg <= 0.0:
		_wg = 3.0 + randf() * 1.5
		_wgt = 28.0 + randf() * 30.0
	var tgt := 1.0 if _wg > 0.0 else 0.12
	if _wg > 0.0:
		_wg -= dt
	strength += (tgt - strength) * minf(1.0, dt * 1.1)

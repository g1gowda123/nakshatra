extends Control
## A slim vertical ruler for the black-hole exhibit. It maps the probe's
## distance in Schwarzschild radii (Rs) onto a log scale so the crowded inner
## region — where the clock actually changes — gets room to breathe.

var distance := 2.2

const MIN_R := 1.0
const MAX_R := 8.0
const TICKS := [
	{"r": 1.0, "label": "1"},
	{"r": 1.1, "label": ""},
	{"r": 1.5, "label": ""},
	{"r": 2.0, "label": "2"},
	{"r": 3.0, "label": ""},
	{"r": 4.0, "label": "4"},
	{"r": 5.0, "label": ""},
	{"r": 6.0, "label": ""},
	{"r": 8.0, "label": "8"},
]

const AXIS := Color(0.62, 0.58, 0.46, 0.55)
const TICK := Color(0.78, 0.72, 0.56, 0.92)
const MARK := Color(0.96, 0.72, 0.30, 1.0)


func set_distance(value: float) -> void:
	var next := clampf(value, MIN_R, MAX_R)
	if is_equal_approx(next, distance):
		return
	distance = next
	queue_redraw()


func _draw() -> void:
	var font := UI.mono_font()
	var top := 16.0
	var bottom := size.y - 24.0
	if bottom <= top:
		return
	var x := 26.0
	draw_line(Vector2(x, top), Vector2(x, bottom), AXIS, 1.0)

	for tick in TICKS:
		var t := _fraction(float(tick["r"]))
		var y := lerpf(bottom, top, t)
		var label := str(tick["label"])
		var major := label != ""
		draw_line(Vector2(x, y), Vector2(x + (11.0 if major else 6.0), y), TICK, 1.0)
		if major:
			draw_string(font, Vector2(x + 17.0, y + 4.0), label,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 11, TICK)

	var tm := _fraction(distance)
	var ym := lerpf(bottom, top, tm)
	draw_line(Vector2(x - 7.0, ym), Vector2(x + 22.0, ym), MARK, 2.0)
	draw_circle(Vector2(x, ym), 3.6, MARK)
	draw_string(font, Vector2(0, ym + 4.0), "%.2f" % distance,
		HORIZONTAL_ALIGNMENT_RIGHT, x - 9.0, 10, MARK)
	draw_string(font, Vector2(x - 10.0, bottom + 14.0), "steps",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 9, AXIS)


func _fraction(r: float) -> float:
	var v := (log(clampf(r, MIN_R, MAX_R)) - log(MIN_R)) / (log(MAX_R) - log(MIN_R))
	return clampf(v, 0.0, 1.0)

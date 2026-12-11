extends Control
## The hub orbit: a brass line drawn *in the sky*, not a panel sitting on it.
##
## The old version was a rounded square housing with four screws and a circle
## drawn inside it — two geometries fighting. This version removes the housing
## entirely. The 3D hill and sky stay visible through the ring, which reads as an
## instrument engraved onto the evening rather than a widget pasted over it.

var done: Array = []
var selected := -1
var hovered := -1
var accent := Color(Design.GOLD, 0.52)
var phosphor := Color(Design.PHOSPHOR, 0.66)
var quiet := Color(Design.CREAM, 0.16)
var _t := 0.0


func _ready() -> void:
	set_process(true)


func _process(delta: float) -> void:
	if G.reduced_motion:
		return
	_t += delta
	queue_redraw()


func _draw() -> void:
	if size.x < 80.0 or size.y < 80.0:
		return
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.405

	# A soft vignette gives the centre note a bed without hiding the hill.
	for i in range(10, 0, -1):
		var frac := float(i) / 10.0
		draw_circle(c, r * 0.70 * frac, Color(0.04, 0.037, 0.031, 0.045))

	# The orbit line itself: a thin brass circle with a breathing phosphor hair.
	draw_arc(c, r, 0.0, TAU, 160, Color(accent, 0.34), 1.4)
	draw_arc(c, r * 0.985, 0.0, TAU, 160, Color(phosphor, 0.10), 1.0)

	# Cardinal ticks: the instrument's engraved scale.
	for i in 28:
		var a := TAU * float(i) / 28.0
		var inner := r * (0.955 if i % 7 != 0 else 0.925)
		var outer := r * 1.012
		var tick := Color(Design.CREAM, 0.26 if i % 7 == 0 else 0.12)
		draw_line(c + Vector2(cos(a), sin(a)) * inner, c + Vector2(cos(a), sin(a)) * outer, tick, 1.0)

	# Seven segments. A finished exhibit is a lit length of brass; an unvisited
	# one is a quiet engraved line. No colour swap alone carries the state.
	for i in 7:
		var seg := TAU / 7.0
		var start := -PI * 0.5 + seg * float(i) + 0.055
		var end := start + seg - 0.11
		var lit := i < done.size() and bool(done[i])
		if lit:
			draw_arc(c, r * 0.92, start, end, 48, Color(phosphor, 0.80), 5.0)
			draw_arc(c, r * 0.92, start, end, 48, Color(Design.GOLD, 0.42), 9.0)
		elif i == hovered:
			draw_arc(c, r * 0.92, start, end, 48, Color(accent, 0.78), 3.0)
		else:
			draw_arc(c, r * 0.92, start, end, 48, quiet, 1.5)

	# A small needle between the centre and the selected medallion.
	if selected >= 0 and selected < 7:
		var seg := TAU / 7.0
		var a := -PI * 0.5 + seg * (float(selected) + 0.5)
		var dir := Vector2(cos(a), sin(a))
		var tip := c + dir * (r * 0.76)
		var base := c + dir * (r * 0.64)
		var side := Vector2(-dir.y, dir.x) * 5.0
		draw_line(base, tip, Color(Design.GOLD, 0.42), 1.4)
		draw_colored_polygon(PackedVector2Array([tip, base + side, base - side]), Color(Design.GOLD, 0.94))

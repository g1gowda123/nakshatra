class_name MechanicalButton
extends Button
## A Button with the physical details a StyleBoxFlat cannot draw.
##
## The default is deliberately quiet: one catch of light along the top edge and
## one soft shadow along the bottom. Screws are opt-in hardware, because stamping
## four screws onto every text link is what made the old UI read as a skin rather
## than an instrument. Set `hardware = true` for large console keys only.

## Draw the full hardware treatment (screws + inset plate). Off by default.
var hardware := false
## Flat text links should draw no mechanical edges at all.
var plain := false
## Circular controls (hub medallions, dial buttons) get a rim instead of screws.
var circular := false
var screw_color := Color(Design.INK, 0.9)
var highlight_color := Color(Design.CREAM, 0.26)
var shadow_line_color := Color(0, 0, 0, 0.38)
var rim_color := Color(Design.BRASS, 0.55)


func _draw() -> void:
	if plain or size.x < 16.0 or size.y < 16.0:
		return
	var is_circle := circular or absf(size.x - size.y) < maxf(4.0, minf(size.x, size.y) * 0.10)
	if is_circle:
		var c := size * 0.5
		var rr := minf(size.x, size.y) * 0.5 - 1.5
		draw_arc(c, rr, 0.0, TAU, 64, rim_color, 1.2)
		draw_arc(c, rr, -PI * 0.62, -PI * 0.12, 28, highlight_color, 1.6)
		draw_arc(c, rr, PI * 0.38, PI * 0.88, 28, shadow_line_color, 1.6)
		if hardware:
			for ang in [-45.0, 45.0, 135.0, 225.0]:
				var a := deg_to_rad(ang)
				var p := c + Vector2(cos(a), sin(a)) * (rr - 6.0)
				draw_circle(p, 2.4, screw_color)
		return

	# A soft catch of light along the top, shadow along the bottom. Inset by the
	# corner radius so the line never pokes out of a curved corner.
	var inset := 12.0 if hardware else 10.0
	draw_line(Vector2(inset, 2.0), Vector2(size.x - inset, 2.0), highlight_color, 1.4)
	draw_line(Vector2(inset, size.y - 2.0), Vector2(size.x - inset, size.y - 2.0), shadow_line_color, 1.4)
	if not hardware:
		return
	draw_rect(Rect2(Vector2(3, 3), size - Vector2(6, 6)), Color(Design.BEZEL_EDGE, 0.42), false, 1.5)
	for p in [
		Vector2(8, 8),
		Vector2(size.x - 8, 8),
		Vector2(8, size.y - 8),
		Vector2(size.x - 8, size.y - 8),
	]:
		draw_circle(p, 2.6, screw_color)

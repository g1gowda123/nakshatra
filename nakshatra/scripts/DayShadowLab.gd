extends Control
## Sun, Day & Shadows: Class 4 EVS sky explorer (Sunrise East -> Noon -> Sunset West -> Night).
## Answers core Class 4 exam questions hands-on: shadow length/direction, why stars disappear by day, and sundials.

var hour := 8.0
var stage := 0
var feedback := ""
var feedback_color := G.GOLD
var _updating := false

var canvas: Control
var hour_slider: HSlider
var hour_label: Label
var readout_label: Label
var prompt_label: Label
var feedback_label: Label
var pips_box: HBoxContainer
var next_btn: Button
var ui_root: Control

var _stars: Array = []

const TASKS := [
	{
		"id": "morning",
		"en": "Set time to Morning (6–8 AM) to see long shadows from the rising Sun.",
		"kn": "ಬೆಳಗಿನ ಉದ್ದ ನೆರಳನ್ನು ನೋಡಲು ಸಮಯವನ್ನು ಬೆಳಿಗ್ಗೆ (6–8 AM) ಗೆ ತನ್ನಿ.",
		"why_en": "Correct! In the morning the Sun rises in the EAST low in the sky, so shadows are LONG and point WEST.",
		"why_kn": "ಸರಿ! ಬೆಳಿಗ್ಗೆ ಸೂರ್ಯ ಪೂರ್ವದಲ್ಲಿ ಕೆಳಗಿರುತ್ತಾನೆ, ಆದ್ದರಿಂದ ನೆರಳು ಉದ್ದವಾಗಿ ಪಶ್ಚಿಮದ ಕಡೆಗೆ ಬೀಳುತ್ತದೆ.",
		"hint_en": "Tap 'Morning 7 AM' or drag the time slider to 6:00–8:00 AM.",
		"hint_kn": "'Morning 7 AM' ಒತ್ತಿ ಅಥವಾ ಸ್ಲೈಡರ್ ಅನ್ನು 6:00–8:00 AM ಗೆ ತನ್ನಿ."
	},
	{
		"id": "noon",
		"en": "Find Noon — the time when shadows are the SHORTEST of the whole day.",
		"kn": "ದಿನದ ಅತ್ಯಂತ ಚಿಕ್ಕ ನೆರಳು ಕಾಣುವ ಮಧ್ಯಾಹ್ನ (Noon) ಸಮಯವನ್ನು ಹುಡುಕಿ.",
		"why_en": "Correct! At 12 Noon the Sun is overhead, so shadows shrink shortest right under the pole.",
		"why_kn": "ಸರಿ! ಮಧ್ಯಾಹ್ನ 12 ಗಂಟೆಗೆ ಸೂರ್ಯ ನೆತ್ತಿಯ ಮೇಲಿರುತ್ತಾನೆ, ಆದ್ದರಿಂದ ನೆರಳು ಅತ್ಯಂತ ಚಿಕ್ಕದಾಗಿರುತ್ತದೆ.",
		"hint_en": "Look for 12:00 PM (Noon) right in the middle of East and West.",
		"hint_kn": "ಪೂರ್ವ ಮತ್ತು ಪಶ್ಚಿಮದ ಮಧ್ಯೆ ಮಧ್ಯಾಹ್ನ 12:00 PM ನೋಡಿ."
	},
	{
		"id": "evening",
		"en": "Move to late afternoon / Sunset (4–6 PM). Which direction do shadows point now?",
		"kn": "ಸಂಜೆ / ಸೂರ್ಯಾಸ್ತಕ್ಕೆ (4–6 PM) ತನ್ನಿ. ಈಗ ನೆರಳು ಯಾವ ದಿಕ್ಕಿಗೆ ಬೀಳುತ್ತದೆ ನೋಡಿ.",
		"why_en": "Correct! When the Sun sets in the WEST, shadows grow LONG again and point EAST.",
		"why_kn": "ಸರಿ! ಸೂರ್ಯ ಪಶ್ಚಿಮದಲ್ಲಿ ಮುಳುಗುವಾಗ ನೆರಳು ಮತ್ತೆ ಉದ್ದವಾಗಿ ಪೂರ್ವದ ಕಡೆಗೆ ಬೀಳುತ್ತದೆ.",
		"hint_en": "Drag toward 5:00 PM (17:00) or tap 'Sunset 5 PM'.",
		"hint_kn": "'Sunset 5 PM' ಒತ್ತಿ ಅಥವಾ 5:00 PM ಕಡೆಗೆ ಸ್ಲೈಡ್ ಮಾಡಿ."
	},
	{
		"id": "night",
		"en": "Slide into Night (after 7 PM) to discover what happens to the stars!",
		"kn": "ನಕ್ಷತ್ರಗಳು ಏನಾಗುತ್ತವೆ ಎಂದು ನೋಡಲು ರಾತ್ರಿಗೆ (7 PM ನಂತರ) ತನ್ನಿ!",
		"why_en": "Correct! Stars stay in the sky all day, too — the Sun's bright daylight simply hides them until night!",
		"why_kn": "ಸರಿ! ನಕ್ಷತ್ರಗಳು ಹಗಲಿನಲ್ಲಿಯೂ ಆಕಾಶದಲ್ಲಿರುತ್ತವೆ — ಆದರೆ ಸೂರ್ಯನ ಪ್ರಖರ ಬೆಳಕು ಅವುಗಳನ್ನು ಮರೆಮಾಡುತ್ತದೆ!",
		"hint_en": "Tap 'Night 9 PM' or drag past 19:30 (7:30 PM).",
		"hint_kn": "'Night 9 PM' ಒತ್ತಿ ಅಥವಾ 7:30 PM ನಂತರಕ್ಕೆ ಸ್ಲೈಡ್ ಮಾಡಿ."
	}
]


func _ready() -> void:
	_seed_stars()
	_build_ui()
	G.language_changed.connect(_rebuild)
	get_viewport().size_changed.connect(_on_resize)


func _seed_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	_stars.clear()
	for i in 90:
		_stars.append({
			"x": rng.randf(),
			"y": rng.randf_range(0.05, 0.72),
			"r": rng.randf_range(1.0, 2.5),
			"b": rng.randf_range(0.5, 1.0)
		})


func _rebuild() -> void:
	_build_ui()


func _build_ui() -> void:
	if ui_root:
		ui_root.queue_free()
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.theme = UI.theme()
	add_child(ui_root)

	var bg := ColorRect.new()
	bg.color = G.BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(bg)

	var outer := UI.margin(UI.pad(), 12, UI.pad(), 14)
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(outer)

	var col := UI.vbox(10)
	outer.add_child(col)
	col.add_child(_top_bar())

	var compact := UI.is_compact() or UI.is_portrait()
	var split: BoxContainer = UI.vbox(10) if compact else UI.hbox(14)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(split)

	var sky_frame := PanelContainer.new()
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color("0c0f16")
	ssb.border_color = Color(Design.BEZEL_EDGE, 0.8)
	ssb.set_border_width_all(2)
	ssb.set_corner_radius_all(Design.PANEL_RADIUS)
	sky_frame.add_theme_stylebox_override("panel", ssb)
	sky_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sky_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sky_frame.custom_minimum_size = Vector2(0, 210 if compact else 320)
	sky_frame.clip_contents = true
	split.add_child(sky_frame)

	canvas = Control.new()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(_draw_sky)
	sky_frame.add_child(canvas)

	var panel := UI.panel(14 if compact else 16, 0.94)
	if compact:
		panel.custom_minimum_size = Vector2(0, clampf(UI.viewport_size().y * 0.48, 330, 420))
		panel.size_flags_vertical = Control.SIZE_SHRINK_END
	else:
		panel.custom_minimum_size = Vector2(380, 0)
		panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(panel)

	var scroll := UI.scroll()
	panel.add_child(scroll)
	var v := UI.vbox(7)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)

	v.add_child(UI.micro(G.t("CLASS 4 EVS  ·  OUR SKY", "4ನೇ ತರಗತಿ ಪರಿಸರ ಅಧ್ಯಯನ  ·  ನಮ್ಮ ಆಕಾಶ"), G.TEAL, 9))

	hour_label = UI.heading("", 22 if compact else 26, G.CREAM)
	v.add_child(hour_label)

	readout_label = UI.label("", 13, Design.PHOSPHOR)
	readout_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(readout_label)

	v.add_child(UI.micro(G.t("TIME OF DAY", "ದಿನದ ಸಮಯ"), Color(G.GOLD, 0.85), 8))
	hour_slider = HSlider.new()
	hour_slider.min_value = 6.0
	hour_slider.max_value = 22.0
	hour_slider.step = 0.25
	hour_slider.value = hour
	hour_slider.custom_minimum_size = Vector2(0, 32)
	hour_slider.value_changed.connect(func(val):
		if _updating:
			return
		hour = float(val)
		_refresh())
	v.add_child(hour_slider)

	var presets := UI.hbox(5)
	presets.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(presets)
	for item in [
		[G.t("7 AM", "ಬೆಳಿಗ್ಗೆ 7"), 7.0],
		[G.t("12 PM", "ಮಧ್ಯಾಹ್ನ 12"), 12.0],
		[G.t("5 PM", "ಸಂಜೆ 5"), 17.0],
		[G.t("9 PM", "ರಾತ್ರಿ 9"), 21.0],
	]:
		var b := UI.ghost_button(str(item[0]), 11 if compact else 12)
		b.custom_minimum_size = Vector2(0, 36)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var hval := float(item[1])
		b.pressed.connect(func():
			Sfx.play("click")
			hour = hval
			_updating = true
			hour_slider.value = hour
			_updating = false
			_refresh())
		presets.add_child(b)

	v.add_child(UI.divider())
	v.add_child(UI.micro(G.t("EXAM CHECK", "ಪರೀಕ್ಷಾ ಪ್ರಶ್ನೆ"), G.GOLD, 8))
	prompt_label = UI.label("", 15 if compact else 17, G.CREAM, "body_med")
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(prompt_label)

	pips_box = UI.hbox(5)
	v.add_child(pips_box)

	var btn_row := UI.hbox(8)
	v.add_child(btn_row)
	var hint_btn := UI.ghost_button(G.t("Hint", "ಸುಳಿವು"), 13)
	hint_btn.custom_minimum_size = Vector2(90, 42)
	hint_btn.pressed.connect(_show_hint)
	btn_row.add_child(hint_btn)

	var check_btn := UI.button(G.t("Check answer", "ಉತ್ತರ ನೋಡಿ"), true, 15)
	check_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	check_btn.custom_minimum_size = Vector2(0, 42)
	check_btn.pressed.connect(_check_task)
	btn_row.add_child(check_btn)

	next_btn = UI.button(G.t("Next question  ›", "ಮುಂದಿನ ಪ್ರಶ್ನೆ  ›"), true, 15)
	next_btn.visible = false
	next_btn.custom_minimum_size = Vector2(0, 42)
	next_btn.pressed.connect(_next_task)
	v.add_child(next_btn)

	feedback_label = UI.label("", 13, G.GOLD)
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(feedback_label)

	_refresh()


func _top_bar() -> Control:
	var acts: Array = [
		{"text": G.t("SKY ATLAS", "ನಕ್ಷತ್ರ ನಕ್ಷೆ"), "fn": func(): Router.go("res://scenes/Atlas.tscn")},
	]
	return UI.app_bar(
		G.t("Sun, Day & Shadows", "ಸೂರ್ಯ, ಹಗಲು ಮತ್ತು ನೆರಳು"),
		G.t("ROTATION · SHADOWS · DAYTIME STARS", "ತಿರುಗುವಿಕೆ · ನೆರಳು · ಹಗಲು ನಕ್ಷತ್ರಗಳು"),
		"res://scenes/Lab.tscn",
		acts,
		Vector2i(-1, -1),
		"THE SKY LAB"
	)


func _format_hour(h: float) -> String:
	var hi := int(floor(h))
	var mins := int(round((h - floor(h)) * 60.0)) % 60
	var ap := "AM" if hi < 12 else "PM"
	var h12 := hi % 12
	if h12 == 0:
		h12 = 12
	return "%d:%02d %s" % [h12, mins, ap]


func _refresh() -> void:
	if canvas:
		canvas.queue_redraw()
	if hour_label:
		hour_label.text = _format_hour(hour)
	if readout_label:
		if hour < 10.5:
			readout_label.text = G.t("Sun: East (rising)  ·  Shadow: LONG pointing West\nStars: Hidden by bright sunlight", "ಸೂರ್ಯ: ಪೂರ್ವ (ಉದಯ)  ·  ನೆರಳು: ಉದ್ದ (ಪಶ್ಚಿಮದ ಕಡೆ)\nನಕ್ಷತ್ರಗಳು: ಸೂರ್ಯನ ಬೆಳಕಿನಿಂದ ಮರೆಯಾಗಿವೆ")
		elif hour <= 13.5:
			readout_label.text = G.t("Sun: Overhead (Noon)  ·  Shadow: SHORTEST right below\nStars: Hidden by bright sunlight", "ಸೂರ್ಯ: ನೆತ್ತಿಯ ಮೇಲೆ (ಮಧ್ಯಾಹ್ನ)  ·  ನೆರಳು: ಅತ್ಯಂತ ಚಿಕ್ಕದು\nನಕ್ಷತ್ರಗಳು: ಸೂರ್ಯನ ಬೆಳಕಿನಿಂದ ಮರೆಯಾಗಿವೆ")
		elif hour <= 18.2:
			readout_label.text = G.t("Sun: West (setting)  ·  Shadow: LONG pointing East\nStars: Hidden until sunset", "ಸೂರ್ಯ: ಪಶ್ಚಿಮ (ಅಸ್ತ)  ·  ನೆರಳು: ಉದ್ದ (ಪೂರ್ವದ ಕಡೆ)\nನಕ್ಷತ್ರಗಳು: ಸೂರ್ಯಾಸ್ತದ ನಂತರ ಕಾಣಿಸುತ್ತವೆ")
		else:
			readout_label.text = G.t("Night sky: Sun below horizon  ·  No sunlight shadow\nStars: Bright and clearly visible!", "ರಾತ್ರಿ ಆಕಾಶ: ಸೂರ್ಯ ಅಸ್ತ  ·  ಬಿಸಿಲಿನ ನೆರಳು ಇಲ್ಲ\nನಕ್ಷತ್ರಗಳು: ಪ್ರಕಾಶಮಾನವಾಗಿ ಕಾಣಿಸುತ್ತವೆ!")
	if prompt_label:
		if stage >= TASKS.size():
			prompt_label.text = G.t("All 4 Sun & Shadow questions solved! Keep experimenting with any hour.", "ಎಲ್ಲಾ 4 ಸೂರ್ಯ ಮತ್ತು ನೆರಳಿನ ಪ್ರಶ್ನೆಗಳು ಮುಗಿದವು!")
		else:
			var task: Dictionary = TASKS[stage]
			prompt_label.text = G.t(str(task["en"]), str(task["kn"]))
	if pips_box:
		for c in pips_box.get_children():
			c.queue_free()
		var st := []
		for i in TASKS.size():
			st.append(2 if i < stage else (1 if i == stage else 0))
		pips_box.add_child(UI.pip_row(st, 11.0, G.GOLD))
	if feedback_label:
		feedback_label.text = feedback
		feedback_label.add_theme_color_override("font_color", feedback_color)


func _show_hint() -> void:
	if stage >= TASKS.size():
		return
	var task: Dictionary = TASKS[stage]
	feedback = G.t(str(task["hint_en"]), str(task["hint_kn"]))
	feedback_color = G.GOLD
	Sfx.play("chime")
	_refresh()


func _check_task() -> void:
	if stage >= TASKS.size():
		return
	var task: Dictionary = TASKS[stage]
	var id := str(task["id"])
	var ok := false
	match id:
		"morning": ok = hour >= 6.0 and hour <= 8.5
		"noon": ok = absf(hour - 12.0) <= 0.75
		"evening": ok = hour >= 15.75 and hour <= 18.25
		"night": ok = hour >= 19.25
	if ok:
		Sfx.play("success")
		feedback = G.t(str(task["why_en"]), str(task["why_kn"]))
		feedback_color = G.TEAL
		next_btn.visible = true
		next_btn.text = G.t("Finish  ›", "ಮುಗಿಸಿ  ›") if stage >= TASKS.size() - 1 else G.t("Next question  ›", "ಮುಂದಿನ ಪ್ರಶ್ನೆ  ›")
		_refresh()
	else:
		Sfx.play("soft_error")
		feedback = G.t("Not quite — look at the sky readout and try: " + str(task["hint_en"]), "ಇನ್ನೂ ಸರಿಯಾಗಿಲ್ಲ — ಸುಳಿವು ನೋಡಿ: " + str(task["hint_kn"]))
		feedback_color = G.ROSE
		_refresh()


func _next_task() -> void:
	stage += 1
	next_btn.visible = false
	feedback = ""
	if stage >= TASKS.size():
		Sfx.play("lantern")
	_refresh()


func _draw_sky() -> void:
	var s := canvas.size
	if s.x < 10 or s.y < 10:
		return
	var horizon_y := s.y * 0.76

	# Sky color based on hour (6..18 daytime arc, >18.25 night)
	var day_frac := 0.0
	if hour >= 6.0 and hour <= 18.25:
		day_frac = sin(clampf((hour - 6.0) / 12.25, 0.0, 1.0) * PI)
	var dawn_frac := clampf(1.0 - absf(hour - 6.5) / 1.5, 0.0, 1.0) + clampf(1.0 - absf(hour - 17.75) / 1.5, 0.0, 1.0)
	dawn_frac = clampf(dawn_frac, 0.0, 1.0)

	var top_col := Color("0a0d16").lerp(Color("1c4b82"), day_frac)
	var low_col := Color("121521").lerp(Color("66a6d6"), day_frac).lerp(Color("e07b42"), dawn_frac * 0.75)
	var sky_pts := PackedVector2Array([Vector2(0, 0), Vector2(s.x, 0), Vector2(s.x, horizon_y), Vector2(0, horizon_y)])
	var sky_cols := PackedColorArray([top_col, top_col, low_col, low_col])
	canvas.draw_polygon(sky_pts, sky_cols)

	# Stars appear smoothly only once daylight fades below twilight.
	var star_alpha := clampf(1.0 - day_frac * 2.5, 0.0, 1.0)
	if star_alpha > 0.02:
		for st in _stars:
			var sx := float(st["x"]) * s.x
			var sy := float(st["y"]) * horizon_y
			canvas.draw_circle(Vector2(sx, sy), float(st["r"]), Color(Design.CREAM, star_alpha * float(st["b"])))

	# Draw Sun arc (6:00 East left -> 12:00 Overhead center -> 18:00 West right)
	if hour <= 18.5:
		var t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
		var margin_x := s.x * 0.14
		var sun_x := lerpf(margin_x, s.x - margin_x, t)
		var sun_y := horizon_y - sin(t * PI) * (horizon_y * 0.76) - 18.0
		canvas.draw_circle(Vector2(sun_x, sun_y), 38.0, Color(Design.GOLD, 0.16))
		canvas.draw_circle(Vector2(sun_x, sun_y), 24.0, Color(Design.GOLD, 0.35))
		canvas.draw_circle(Vector2(sun_x, sun_y), 14.0, Color("fff3c4"))

	# Ground plane + Sundial Gnomon Pole
	canvas.draw_rect(Rect2(Vector2(0, horizon_y), Vector2(s.x, s.y - horizon_y)), Color("262119"))
	canvas.draw_line(Vector2(0, horizon_y), Vector2(s.x, horizon_y), Color(Design.GOLD, 0.55), 2.0)

	var base := Vector2(s.x * 0.5, horizon_y + 20.0)
	var pole_h := 56.0

	# Shadow points AWAY from the Sun: Sun on East (left) casts shadow toward West (right).
	if hour <= 18.25:
		var t := clampf((hour - 6.0) / 12.25, 0.0, 1.0)
		var angle := (0.5 - t) * PI * 0.92
		var shadow_dx := sin(angle) * minf(165.0, s.x * 0.36)
		var shadow_pts := PackedVector2Array([
			base + Vector2(-4, -3),
			base + Vector2(4, 5),
			base + Vector2(shadow_dx + 4.0, 10.0),
			base + Vector2(shadow_dx - 4.0, 2.0),
		])
		canvas.draw_colored_polygon(shadow_pts, Color(0.03, 0.03, 0.04, 0.92))
		canvas.draw_line(base + Vector2(0, 1), base + Vector2(shadow_dx, 6), Color(Design.PHOSPHOR, 0.55), 2.0)
		# Draw subtle ray from sun to shadow tip
		var sun_t := clampf((hour - 6.0) / 12.0, 0.0, 1.0)
		var sun_pt := Vector2(lerpf(s.x * 0.14, s.x * 0.86, sun_t), horizon_y - sin(sun_t * PI) * (horizon_y * 0.76) - 18.0)
		canvas.draw_line(sun_pt, base + Vector2(0, -pole_h), Color(Design.GOLD, 0.22), 1.5)
		canvas.draw_line(base + Vector2(0, -pole_h), base + Vector2(shadow_dx, 6), Color(Design.GOLD, 0.14), 1.0)

	# Gnomon pole
	canvas.draw_line(base, base + Vector2(0, -pole_h), Design.CREAM, 4.0)
	canvas.draw_circle(base + Vector2(0, -pole_h), 4.0, Design.GOLD)

	# Compass Horizon Markers: E, NOON SHADOW POLE, W
	var font := UI.body_med_font()
	canvas.draw_string(font, Vector2(18, horizon_y + 34), G.t("EAST (Sunrise)", "ಪೂರ್ವ (ಸೂರ್ಯೋದಯ)"), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Design.GOLD)
	canvas.draw_string(font, Vector2(s.x - 150, horizon_y + 34), G.t("WEST (Sunset)", "ಪಶ್ಚಿಮ (ಸೂರ್ಯಾಸ್ತ)"), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Design.GOLD)
	canvas.draw_string(font, base + Vector2(-42, 32), G.t("SHADOW POLE", "ನೆರಳಿನ ಕಂಬ"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(Design.PHOSPHOR, 0.85))


func _on_resize() -> void:
	_build_ui()

extends Node3D
## Title screen: a real star field, a paper postcard, and one clear invitation.

var sky: SkyDome
var hill: SkyHill
var ui_root: Control
var content_root: Control
var overlay: Control
var _portrait := false
var _compact := false
var _rebuilding := false
var _t := 0.0


func _ready() -> void:
	_build_world()
	_build_ui()
	get_viewport().size_changed.connect(_on_resize)
	G.language_changed.connect(_on_language_changed)
	set_process(true)
	_check_debug_route.call_deferred()


func _check_debug_route() -> void:
	# Hidden QA route: --screen=lab / moon / stars / scale / seasons / quiz / atlas / finale
	var scene_key := ""
	if OS.get_cmdline_user_args().has("--skip-briefing"):
		for id in G.MODULES:
			G.briefing_seen[id] = true
	# QA capture helper: --modal=story|teacher|credits opens a title modal.
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--modal="):
			match a.get_slice("=", 1):
				"story": _show_story.call_deferred()
				"teacher": _show_teacher.call_deferred()
				"credits": _show_credits.call_deferred()
	if OS.has_feature("web"):
		var q = JavaScriptBridge.eval("window.location.search", true)
		if q is String:
			scene_key = _query_value(q, "scene")
			if _query_value(q, "demo") == "1":
				G.unlock_all()
	elif OS.get_cmdline_user_args().size() > 0:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--screen="):
				scene_key = a.get_slice("=", 1)
			elif a == "--mosh-demo":
				get_tree().create_timer(0.8).timeout.connect(func(): Router.go("res://scenes/Lab.tscn"))
			elif a == "--demo":
				# QA capture helper: light all seven lanterns so the finale
				# certificate can be captured without playing the lessons.
				G.unlock_all()
			elif a.begins_with("--celebrate="):
				# QA capture helper: return to the hill as if this exhibit was
				# just finished, so the light-up beat can be photographed.
				var cid := a.get_slice("=", 1)
				G.visited[cid] = true
				G.last_completed = cid
			elif a.begins_with("--lang="):
				G.lang = a.get_slice("=", 1)
				_build_ui()
			elif not a.begins_with("--"):
				scene_key = str(a)
	var routes := {
		"lab": "res://scenes/Lab.tscn", "moon": "res://scenes/MoonLab.tscn",
		"stars": "res://scenes/StarLab.tscn", "scale": "res://scenes/ScaleLab.tscn",
		"seasons": "res://scenes/SeasonLab.tscn", "flares": "res://scenes/SolarLab.tscn",
		"blackhole": "res://scenes/BlackHoleLab.tscn", "quiz": "res://scenes/QuizLab.tscn",
		"eclipse": "res://scenes/EclipseLab.tscn", "shadows": "res://scenes/DayShadowLab.tscn",
		"atlas": "res://scenes/Atlas.tscn", "finale": "res://scenes/Finale.tscn",
		"seminar": "res://scenes/Seminar.tscn", "present": "res://scenes/Seminar.tscn",
	}
	if scene_key == "guide":
		G.pending_guide = true
		Router.quick_go("res://scenes/Lab.tscn")
		return
	if routes.has(scene_key) and ResourceLoader.exists(routes[scene_key]):
		Router.quick_go(routes[scene_key])


func _query_value(query: String, key: String) -> String:
	for pair in query.trim_prefix("?").split("&"):
		var kv := pair.split("=")
		if kv.size() == 2 and kv[0] == key:
			return kv[1]
	return ""


func _build_world() -> void:
	var cam := Camera3D.new()
	cam.name = "BootCamera"
	cam.fov = 58.0
	if UI.is_portrait():
		cam.position = Vector3(0, 10.5, 32.0)
		cam.fov = 72.0
	else:
		cam.position = Vector3(0, 7.6, 22.5)
		cam.fov = 58.0
	cam.look_at(Vector3(0, 3.4, -2.0), Vector3.UP)
	cam.current = true
	add_child(cam)

	sky = SkyDome.new()
	sky.name = "Sky"
	sky.latitude_deg = 13.0
	sky.sidereal_deg = 112.0
	add_child(sky)
	sky.set_modern_lines(false)
	sky.set_nakshatra_lines(false)
	# The title is read first; keep the sky rich but let the type win.
	sky.set_star_scale(1.28)
	sky.set_star_intensity(1.12)
	if sky.env and sky.env.environment:
		sky.env.environment.ambient_light_energy = 0.66

	# The same hand-built hill that carries the hub, so the title opens on the
	# observatory the game is about instead of a flat black ground plane.
	hill = SkyHill.new()
	hill.name = "SkyHill"
	add_child(hill)
	hill.build(false)

	var meteors := ShootingStarField.new()
	meteors.name = "Meteors"
	add_child(meteors)

	# A whisper of gold dust in the air, so the title breathes.
	var dust := CPUParticles3D.new()
	dust.amount = 26
	dust.lifetime = 14.0
	dust.preprocess = 6.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(10, 5, 5)
	dust.position = Vector3(0, 4.0, 8.0)
	dust.direction = Vector3(0, 1, 0)
	dust.spread = 55.0
	dust.gravity = Vector3(0, 0.02, 0)
	dust.initial_velocity_min = 0.01
	dust.initial_velocity_max = 0.06
	dust.scale_amount_min = 0.02
	dust.scale_amount_max = 0.06
	dust.color = Color(1.0, 0.78, 0.46, 0.55)
	var dq := QuadMesh.new()
	dq.size = Vector2(1, 1)
	dust.mesh = dq
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dmat.albedo_texture = load("res://assets/fx/glow.png")
	dmat.vertex_color_use_as_albedo = true
	dmat.disable_receive_shadows = true
	dust.material_override = dmat
	add_child(dust)


func _process(delta: float) -> void:
	if G.reduced_motion:
		return
	_t += delta
	if sky:
		sky.sidereal_deg = fmod(sky.sidereal_deg + delta * 0.35, 360.0)
		sky.set_sidereal(sky.sidereal_deg)


func _build_ui() -> void:
	if ui_root:
		ui_root.queue_free()
	ui_root = Control.new()
	ui_root.name = "UI"
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = UI.theme()
	if hill:
		hill.set_sign_visible(false)
	add_child(ui_root)

	var vignette := ColorRect.new()
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.material = ShaderMaterial.new()
	vignette.material.shader = load("res://shaders/vignette.gdshader")
	ui_root.add_child(vignette)
	var dim := ColorRect.new()
	dim.color = Color(0.030, 0.028, 0.024, 0.26)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(dim)
	ui_root.add_child(UI.scrim(true, 148, 0.50))
	ui_root.add_child(UI.scrim(false, 190, 0.70))

	content_root = Control.new()
	content_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(content_root)

	var bar := _top_bar()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 26
	bar.offset_right = -44
	bar.offset_top = 44 if UI.is_compact() else 30
	content_root.add_child(bar)

	var foot := _footer()
	foot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	foot.offset_left = 30
	foot.offset_right = -30
	foot.offset_top = -72
	foot.offset_bottom = -24
	content_root.add_child(foot)

	var text_holder := CenterContainer.new()
	text_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text_holder.offset_bottom = -140 if not UI.is_compact() else -90
	text_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(text_holder)
	var col := UI.vbox(11)
	text_holder.add_child(col)
	_title_stack(col, 56 if not UI.is_compact() else 40)

	ui_root.add_child(UI.grain(0.025))
	UI.fade_in(content_root, 0.05, 0.85)


func _top_bar() -> Control:
	var row := UI.hbox(20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(UI.brand_mark(24))

	row.add_child(UI.spacer())
	var lang := UI.language_button(13)
	lang.custom_minimum_size = Vector2(0, 34)
	row.add_child(lang)

	var dot := UI.label("·", 13, Color(G.MUTED, 0.55))
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(dot)

	var snd := UI.link_button(
		G.t("Sound on", "ಧ್ವನಿ ಆನ್") if G.sound_on else G.t("Sound off", "ಧ್ವನಿ ಆಫ್"),
		13
	)
	snd.pressed.connect(func():
		G.sound_on = not G.sound_on
		G.save_game()
		Sfx.apply_sound_setting()
		Sfx.play("click")
		_rebuild())
	row.add_child(snd)
	return row


func _title_stack(parent: VBoxContainer, title_size: int) -> void:
	var compact := UI.is_compact()

	# An engraved station line, like the header of an observatory plate.
	var kicker := UI.tracked(
		G.t("CHANDRAGIRI  ·  OBSERVATORY  ·  13° N", "ಚಂದ್ರಗಿರಿ  ·  ವೀಕ್ಷಣಾಲಯ  ·  13° ಉ"),
		10 if not compact else 9,
		Color(G.GOLD, 0.86),
		3 if not compact else 2
	)
	kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(kicker)

	parent.add_child(_title_rule())

	var title := UI.wordmark(G.t("Nakshatra", "ನಕ್ಷತ್ರ"), title_size, G.CREAM)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	parent.add_child(title)

	var kannada := UI.label(G.t("ನಕ್ಷತ್ರ  ·  ಆಕಾಶ ನೇಯುವವರು", "Nakshatra  ·  The Sky Weavers"), 16, Color(G.CREAM, 0.74), "kannada")
	kannada.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(kannada)

	var line := UI.label(
		G.t("An interactive sky observatory for Class 4 & curious minds.", "4ನೇ ತರಗತಿ ಮತ್ತು ಆಕಾಶ ಪ್ರೇಮಿಗಳಿಗಾಗಿ ಸರಳ ಆಕಾಶ ಪ್ರಯೋಗಾಲಯ."),
		17 if not compact else 14,
		Color(Design.CREAM, 0.80),
		"body_med"
	)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size = Vector2(minf(500.0, UI.viewport_size().x - 48.0), 0)
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(line)

	var breathe := Control.new()
	breathe.custom_minimum_size = Vector2(0, 6 if compact else 12)
	breathe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(breathe)

	var begin := UI.button(G.t("Begin the night", "ಆಕಾಶ ನೋಡೋಣ"), true, 20)
	begin.custom_minimum_size = Vector2(268, 52)
	begin.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	begin.pressed.connect(func():
		Sfx.play("lantern")
		Router.go("res://scenes/Lab.tscn"))
	parent.add_child(begin)

	var links := UI.hbox(8 if compact else 14)
	links.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(links)
	var lsize := 10 if compact else 12
	for item in [
		[G.t("Sun & Shadows", "ಸೂರ್ಯ ಮತ್ತು ನೆರಳು"), "res://scenes/DayShadowLab.tscn"],
		[G.t("Sky Atlas", "ನಕ್ಷತ್ರ ನಕ್ಷೆ"), "res://scenes/Atlas.tscn"],
		[G.t("Seminar", "ಪಾಠದ ಸ್ಲೈಡ್"), "res://scenes/Seminar.tscn"],
	]:
		var link := UI.link_button(str(item[0]), lsize, Color(Design.CREAM, 0.92))
		link.add_theme_color_override("font_shadow_color", Color(0.030, 0.028, 0.024, 0.9))
		link.add_theme_constant_override("shadow_offset_x", 0)
		link.add_theme_constant_override("shadow_offset_y", 1)
		var path := str(item[1])
		link.pressed.connect(func():
			Sfx.play("click")
			Router.go(path))
		links.add_child(link)
		var sep := UI.label("·", lsize, Color(G.MUTED, 0.55))
		sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		links.add_child(sep)
	var story := UI.link_button(G.t("The Story", "ಕಥೆ"), lsize, Color(Design.CREAM, 0.92))
	story.add_theme_color_override("font_shadow_color", Color(0.030, 0.028, 0.024, 0.9))
	story.add_theme_constant_override("shadow_offset_x", 0)
	story.add_theme_constant_override("shadow_offset_y", 1)
	story.pressed.connect(func():
		Sfx.play("click")
		_show_story())
	links.add_child(story)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 8 if compact else 14)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(gap)
	var note := UI.tracked(
		G.t("SEVEN EXHIBITS  ·  ABOUT 45 MINUTES  ·  WORKS OFFLINE", "ಏಳು ಪ್ರದರ್ಶನ  ·  ಸುಮಾರು 45 ನಿಮಿಷ  ·  ಆಫ್‌ಲೈನ್"),
		8 if not compact else 7,
		Color(G.MUTED, 0.88),
		2
	)
	note.add_theme_color_override("font_shadow_color", Color(0.030, 0.028, 0.024, 0.95))
	note.add_theme_constant_override("shadow_offset_x", 0)
	note.add_theme_constant_override("shadow_offset_y", 1)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_OFF
	note.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(note)


func _title_rule() -> Control:
	# A hairline rule with a single lit pip, centred under the station line.
	var row := UI.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UI.rule(Color(G.GOLD, 0.34), 1)
	l.custom_minimum_size = Vector2(64 if not UI.is_compact() else 40, 1)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	var pip := StarPip.new()
	pip.setup(true, G.GOLD, 9.0)
	pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pip)
	var r := UI.rule(Color(G.GOLD, 0.34), 1)
	r.custom_minimum_size = Vector2(64 if not UI.is_compact() else 40, 1)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(r)
	return row


func _add_postcard(parent: Control, size: Vector2, rotate: bool) -> void:
	var tex: Texture2D = null
	if ResourceLoader.exists("res://assets/art/plates/plate_title.webp"):
		tex = load("res://assets/art/plates/plate_title.webp")
	var plate := UI.image_plate(tex, maxf(90.0, size.y - 24.0), "PLATE I  ·  THE LANTERN HILL  ·  13° N", -1.2 if rotate else 0.0)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent is Control and not (parent is VBoxContainer):
		plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		plate.offset_left = 6
		plate.offset_right = -6
		plate.offset_top = 4
		plate.offset_bottom = -4
	parent.add_child(plate)
	# A slow, barely-there sway: the plate is handled paper, not a billboard.
	plate.pivot_offset = Vector2(size.x * 0.5, size.y * 0.5)
	var base_rot := plate.rotation
	var tw := plate.create_tween().set_loops()
	tw.tween_property(plate, "rotation", base_rot + deg_to_rad(0.55), 5.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(plate, "rotation", base_rot - deg_to_rad(0.55), 5.2).set_trans(Tween.TRANS_SINE)


func _footer() -> Control:
	var wrap := UI.vbox(9)
	var row := UI.hbox(6)
	var teacher := UI.link_button(G.t("FOR TEACHERS", "ಶಿಕ್ಷಕರಿಗೆ"), 9)
	teacher.pressed.connect(func():
		Sfx.play("click")
		_show_teacher())
	row.add_child(teacher)
	var dot1 := UI.label("·", 11, Color(G.MUTED, 0.5))
	dot1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(dot1)
	var guide := UI.link_button(G.t("FIELD GUIDE", "ಪದಕೋಶ"), 9)
	guide.pressed.connect(func():
		Sfx.play("click")
		G.show_field_guide())
	row.add_child(guide)
	var dot2 := UI.label("·", 11, Color(G.MUTED, 0.5))
	dot2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(dot2)
	var credits := UI.link_button(G.t("CREDITS", "ಮಾಹಿತಿ"), 9)
	credits.pressed.connect(func():
		Sfx.play("click")
		_show_credits())
	row.add_child(credits)
	row.add_child(UI.spacer())
	var note := UI.tracked("CHANDRAGIRI  ·  13° N  ·  V " + G.VERSION, 8, Color(G.MUTED, 0.6), 2)
	note.autowrap_mode = TextServer.AUTOWRAP_OFF
	note.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(note)
	wrap.add_child(UI.rule(Color(G.GOLD, 0.14), 1))
	wrap.add_child(row)
	return wrap


func _rebuild() -> void:
	if _rebuilding:
		return
	_rebuilding = true
	await get_tree().process_frame
	_build_ui()
	_rebuilding = false


func _on_resize() -> void:
	var p := UI.is_portrait()
	var c := UI.is_compact()
	if p != _portrait or c != _compact:
		_portrait = p
		_compact = c
		_rebuild()


func _on_language_changed() -> void:
	_rebuild()


func _show_story() -> void:
	var paras: Array = G.content.get("story", [])
	var body := UI.vbox(12)
	body.add_child(UI.label("A story you can skip — the sky lab is always open.", 13, G.INK_SOFT))
	body.add_child(UI.rule(Color(G.INK, 0.18), 1))
	for p in paras:
		body.add_child(UI.label(str(p), 16, G.INK))
	body.add_child(UI.rule(Color(G.INK, 0.18), 1))
	var go := UI.ink_button("Explore the lab   ›", true, 16)
	go.pressed.connect(func():
		_clear_overlay()
		Router.go("res://scenes/Lab.tscn"))
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal("The Lantern Festival", body, "res://assets/art/story_festival.webp", "PLATE II  ·  THE FESTIVAL ON THE HILL", go)


func _show_teacher() -> void:
	var body := UI.vbox(12)
	body.add_child(UI.label("A note you can read in a minute.", 13, G.INK_SOFT))
	body.add_child(UI.rule(Color(G.INK, 0.18), 1))
	body.add_child(UI.label(str(G.content.get("teacher_note", "")), 16, G.INK))
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 6)
	body.add_child(chips)
	for topic in ["Moon phases", "Nakshatras", "Scale", "Seasons", "Assessment"]:
		chips.add_child(UI.pill(topic, G.INK_SOFT, 12))
	body.add_child(UI.label("Suggested flow: five minutes of free exploration › the Sky Riddles as a pre-test › two exhibits › the same riddles as a post-test › a five-minute sky walk outside.", 14, G.INK_SOFT))
	body.add_child(UI.rule(Color(G.INK, 0.18), 1))
	var row := UI.hbox(10)
	var close := UI.ink_button("Close", true, 15)
	close.pressed.connect(_clear_overlay)
	row.add_child(close)
	var reset := UI.ink_button("Reset all progress", false, 13)
	reset.pressed.connect(_confirm_reset)
	row.add_child(reset)
	_modal("For teachers", body, "", "", row)


func _confirm_reset() -> void:
	var dlg := ConfirmationDialog.new()
	dlg.dialog_text = "Clear every lantern, quiz score and saved setting on this device?"
	dlg.title = "Reset progress?"
	dlg.ok_button_text = "Reset"
	dlg.cancel_button_text = "Keep"
	dlg.confirmed.connect(func():
		G.reset_progress()
		Sfx.play("whoosh")
		_clear_overlay())
	ui_root.add_child(dlg)
	dlg.popup_centered()


func _show_credits() -> void:
	var body := UI.vbox(11)
	body.add_child(UI.label("Made with care for curious sky-watchers.", 13, G.INK_SOFT))
	body.add_child(UI.rule(Color(G.INK, 0.18), 1))
	body.add_child(UI.rich("[b]Sky data[/b]\nHYG Database v3 (David Nash, astronexus.com), CC BY-SA 4.0. Constellation and nakshatra line data from Stellarium skycultures (GPL v2), used with gratitude.", 14, G.INK_SOFT))
	body.add_child(UI.rich("[b]Illustrations[/b]\nOriginal papercut-style art made for this project. No stock images, no external assets.", 14, G.INK_SOFT))
	body.add_child(UI.rich("[b]Type[/b]\nAnton, Cormorant Garamond, Noto Sans and Noto Sans Kannada — SIL Open Font License.", 14, G.INK_SOFT))
	body.add_child(UI.rich("[b]Everything else[/b]\nCode, design, star shaders and audio are original and offline. Schools may copy and share the game freely.", 14, G.INK_SOFT))
	body.add_child(UI.label("A note on scale: planet sizes and distances are exaggerated or compressed so they can share a screen. The numbers are real; the drawing is a diagram.", 13, G.INK_SOFT))
	body.add_child(UI.rule(Color(G.INK, 0.18), 1))
	var close := UI.ink_button("Close", true, 15)
	close.pressed.connect(_clear_overlay)
	close.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal("Credits & sources", body, "res://assets/art/plates/plate_atlas.webp", "PLATE III  ·  THE SKY ATLAS", close)


func _modal(title: String, body: Control, art_path: String = "", caption: String = "", footer: Control = null) -> void:
	_clear_overlay()
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.theme = UI.theme()
	ui_root.add_child(overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.030, 0.028, 0.024, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			_clear_overlay())
	overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 16
	center.offset_right = -16
	center.offset_top = 16
	center.offset_bottom = -16
	overlay.add_child(center)

	var sheet := UI.paper(UI.pad())
	sheet.custom_minimum_size = Vector2(minf(660, UI.viewport_size().x - 32), 0)
	sheet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	center.add_child(sheet)

	var v := UI.vbox(12)
	sheet.add_child(v)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var top := UI.hbox(10)
	v.add_child(top)
	var kicker := UI.micro("NAKSHATRA  ·  A NOTE", Color("8a6a3c"), 9)
	kicker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(kicker)
	top.add_child(UI.spacer())
	var lang := UI.language_button(10)
	lang.add_theme_color_override("font_color", G.INK)
	lang.add_theme_color_override("font_hover_color", G.INK_SOFT)
	top.add_child(lang)
	var x := UI.link_button("CLOSE  ×", 10, G.INK)
	x.pressed.connect(_clear_overlay)
	top.add_child(x)

	v.add_child(UI.heading(title, 30, G.INK))
	v.add_child(UI.rule(Color(G.INK, 0.25), 1))

	if art_path != "" and ResourceLoader.exists(art_path):
		var art := TextureRect.new()
		art.texture = load(art_path)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.custom_minimum_size = Vector2(0, 132 if UI.viewport_size().y >= 680 else 96)
		art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(art)
		if caption != "":
			v.add_child(UI.micro(caption, Color("8a6a3c"), 8))

	var scroll := UI.scroll()
	scroll.custom_minimum_size = Vector2(0, clampf(UI.viewport_size().y - 440.0, 180.0, 360.0))
	var tail := Control.new()
	tail.custom_minimum_size = Vector2(0, 10)
	body.add_child(tail)
	scroll.add_child(body)
	v.add_child(scroll)
	if footer:
		v.add_child(footer)
	UI.fade_in(overlay, 0.0, 0.25)


func _clear_overlay() -> void:
	if overlay:
		overlay.queue_free()
		overlay = null


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if overlay:
			get_viewport().set_input_as_handled()
			_clear_overlay()

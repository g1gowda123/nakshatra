class_name UI
extends RefCounted
## The Nakshatra visual language: a printed sky almanac.
## Ink-dark ground, paper cream, leaf gold hairlines, one vermilion accent.
## All type is Cormorant Garamond (display) + Noto Sans (text); the UI is
## built from rules and plates, not glowing pills.

const FONT_WORDMARK_PATH := "res://assets/fonts/Michroma-Regular.ttf"
const FONT_DISPLAY_PATH := "res://assets/fonts/CormorantGaramond-Variable.ttf"
const FONT_EDITORIAL_PATH := "res://assets/fonts/Rajdhani-Bold.ttf"
const FONT_MONO_PATH := "res://assets/fonts/SpaceMono-Regular.ttf"
const FONT_SERIF_PATH := "res://assets/fonts/CormorantGaramond-Variable.ttf"
const FONT_BODY_PATH := "res://assets/fonts/NotoSans-Regular.ttf"
const FONT_BODY_MED_PATH := "res://assets/fonts/NotoSans-Medium.ttf"
const FONT_KANNADA_PATH := "res://assets/fonts/NotoSansKannada-Regular.ttf"
const GRAIN_PATH := "res://assets/fx/grain.png"

static var _theme: Theme
static var _display: Font
static var _wordmark: Font
static var _editorial: Font
static var _mono: Font
static var _serif: Font
static var _body: Font
static var _body_med: Font
static var _kannada: Font
static var _grabber: Texture2D


static func _load_font(path: String) -> Font:
	if not ResourceLoader.exists(path):
		return ThemeDB.fallback_font
	var f := load(path) as Font
	if f is FontFile:
		var ff := f as FontFile
		ff.multichannel_signed_distance_field = false
		ff.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		if path != FONT_KANNADA_PATH:
			ff.fallbacks = [kannada_font()]
	return f


static func _variant(base: Font, weight: int, tracking: int = 0) -> Font:
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_opentype = {"wght": weight}
	fv.spacing_glyph = tracking
	return fv


static func display_font() -> Font:
	if _display == null:
		_display = _variant(_load_font(FONT_DISPLAY_PATH), 600)
	return _display


static func wordmark_font() -> Font:
	if _wordmark == null:
		_wordmark = _variant(_load_font(FONT_WORDMARK_PATH), 500, 2)
	return _wordmark


static func size_role(role: String) -> int:
	var base := int(Design.TYPE_ROLES.get(role, Design.TYPE_ROLES["body"]))
	if is_compact():
		match role:
			"display":
				return int(base * 0.68)
			"title":
				return int(base * 0.72)
			"h1":
				return int(base * 0.80)
			"h2":
				return int(base * 0.86)
	var return_size := base
	return return_size


static func mono_font() -> Font:
	if _mono == null:
		_mono = _load_font(FONT_MONO_PATH)
	return _mono


static func editorial_font() -> Font:
	if _editorial == null:
		_editorial = _variant(_load_font(FONT_EDITORIAL_PATH), 600)
	return _editorial


static func serif_font() -> Font:
	if _serif == null:
		_serif = _variant(_load_font(FONT_SERIF_PATH), 600)
	return _serif


static func body_font() -> Font:
	if _body == null:
		_body = _load_font(FONT_BODY_PATH)
	return _body


static func body_med_font() -> Font:
	if _body_med == null:
		_body_med = _load_font(FONT_BODY_MED_PATH)
	return _body_med


static func kannada_font() -> Font:
	if _kannada == null:
		_kannada = _load_font(FONT_KANNADA_PATH)
	return _kannada


static func tracked_font(size_kind: String, tracking: int) -> Font:
	match size_kind:
		"serif":
			return _variant(serif_font(), 600, tracking)
		"display":
			return _variant(display_font(), 500, tracking)
		"mono":
			return _variant(mono_font(), 500, tracking)
		_:
			return _variant(body_med_font(), 500, tracking)


static func _grabber_texture() -> Texture2D:
	if _grabber:
		return _grabber
	var img := Image.create(18, 18, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 18:
		for x in 18:
			var d := Vector2(x - 8.5, y - 8.5).length()
			if d <= 5.0:
				img.set_pixel(x, y, G.GOLD)
			elif d <= 6.4:
				img.set_pixel(x, y, Color(G.GOLD, 0.35))
	_grabber = ImageTexture.create_from_image(img)
	return _grabber


static func theme() -> Theme:
	if _theme:
		return _theme
	var th := Theme.new()
	th.default_font = body_font()
	th.default_font_size = 17
	th.set_color("font_color", "Label", Design.CREAM)
	th.set_color("font_color", "RichTextLabel", Design.CREAM)
	th.set_color("default_color", "RichTextLabel", Design.CREAM)
	th.set_constant("line_spacing", "Label", 5)
	th.set_constant("line_spacing", "RichTextLabel", 5)
	th.set_font("font", "Label", body_font())

	# Slider: a recessed track with a phosphor bead.
	var track := StyleBoxFlat.new()
	track.bg_color = Color(Design.BEZEL, 0.55)
	track.set_corner_radius_all(Design.CORNER_RADIUS)
	track.content_margin_top = 2
	track.content_margin_bottom = 2
	th.set_stylebox("slider", "HSlider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(Design.PHOSPHOR, 0.38)
	fill.set_corner_radius_all(Design.CORNER_RADIUS)
	fill.content_margin_top = 2
	fill.content_margin_bottom = 2
	th.set_stylebox("grabber_area", "HSlider", fill)
	th.set_stylebox("grabber_area_highlight", "HSlider", fill)
	th.set_icon("grabber", "HSlider", _grabber_texture())
	th.set_icon("grabber_highlight", "HSlider", _grabber_texture())
	th.set_icon("grabber_disabled", "HSlider", _grabber_texture())

	# Scrollbars: quiet mechanical rails.
	for bar in ["VScrollBar", "HScrollBar"]:
		var a := StyleBoxFlat.new()
		a.bg_color = Color(Design.BEZEL, 0.35)
		a.content_margin_left = 2
		a.content_margin_right = 2
		th.set_stylebox("scroll", bar, a)
		var b := StyleBoxFlat.new()
		b.bg_color = Color(Design.GOLD, 0.34)
		b.set_corner_radius_all(Design.CORNER_RADIUS)
		th.set_stylebox("grabber", bar, b)
		var c := StyleBoxFlat.new()
		c.bg_color = Color(Design.PHOSPHOR, 0.52)
		c.set_corner_radius_all(Design.CORNER_RADIUS)
		th.set_stylebox("grabber_highlight", bar, c)
		th.set_stylebox("grabber_pressed", bar, c)
		th.set_constant("minimum_grabber_size", bar, 28)
	_theme = th
	return th


static func viewport_size() -> Vector2:
	var loop := Engine.get_main_loop() as SceneTree
	if loop and loop.root:
		return loop.root.get_visible_rect().size
	return Vector2(1280, 720)


static func is_portrait() -> bool:
	var s := viewport_size()
	return s.y > s.x


static func is_compact() -> bool:
	var s := viewport_size()
	return s.x < 780.0 or s.y < 560.0


static func pad() -> int:
	var s := viewport_size()
	if s.x < 780.0:
		return 18
	return 34


static func vbox(sep: int = 10) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", sep)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	return b


static func hbox(sep: int = 12) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", sep)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	return b


static func spacer(expand_h: bool = true, expand_v: bool = false) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if expand_h:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if expand_v:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


static func has_kannada(text: String) -> bool:
	for i in text.length():
		var cp := text.unicode_at(i)
		if cp >= 0x0C80 and cp <= 0x0CFF:
			return true
	return false


static func label(text: String, size: int = 18, color: Color = Design.CREAM, font_kind: String = "body") -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if has_kannada(text) and font_kind in ["display", "serif", "mono", "body_med"]:
		l.add_theme_font_override("font", body_med_font())
	else:
		match font_kind:
			"display":
				l.add_theme_font_override("font", display_font())
			"serif":
				l.add_theme_font_override("font", serif_font())
			"body_med":
				l.add_theme_font_override("font", body_med_font())
			"kannada":
				l.add_theme_font_override("font", kannada_font())
			"mono":
				l.add_theme_font_override("font", mono_font())
				l.add_theme_constant_override("line_spacing", 4)
				l.custom_minimum_size.y = int(float(size) * 1.6)
			_:
				l.add_theme_font_override("font", body_font())
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func micro(text: String, color: Color = Design.PHOSPHOR, size: int = 11) -> Label:
	var has_kn := has_kannada(text)
	var l := label(text if has_kn else text.to_upper(), size, color, "body_med" if has_kn else "mono")
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	if not has_kn:
		l.add_theme_font_override("font", tracked_font("mono", 1))
	return l


static func tracked(text: String, size: int, color: Color, tracking: int) -> Label:
	var has_kn := has_kannada(text)
	var l := label(text, size, color, "body_med" if has_kn else "mono")
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	if not has_kn:
		l.add_theme_font_override("font", tracked_font("mono", tracking))
	return l


static func rich(text: String, size: int = 18, color: Color = G.CREAM) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.text = text
	r.fit_content = true
	r.scroll_active = false
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_font_size_override("italics_font_size", size)
	r.add_theme_color_override("default_color", color)
	r.add_theme_font_override("normal_font", body_font())
	r.add_theme_font_override("bold_font", body_med_font())
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func heading(text: String, size: int = 40, color: Color = Design.CREAM) -> Label:
	var l := label(text, size, color, "display")
	l.add_theme_constant_override("line_spacing", 0)
	return l


static func display(text: String, size: int = 64, color: Color = Design.CREAM) -> Label:
	var l := label(text, size, color, "display")
	l.add_theme_constant_override("line_spacing", -2)
	return l


static func wordmark(text: String, size: int = 64, color: Color = Design.CREAM) -> Label:
	var l := label(text, size, color, "body_med")
	l.add_theme_font_override("font", wordmark_font())
	l.add_theme_constant_override("line_spacing", 0)
	return l


static func attach_dither(host: Node, levels: float = 2.0, pixel: float = 2.0) -> void:
	var d: ColorRect = host.get_node_or_null("WorldDither")
	if d == null:
		d = ColorRect.new()
		d.name = "WorldDither"
		d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(d)
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/dither_screen.gdshader")
	m.set_shader_parameter("light", G.CREAM)
	m.set_shader_parameter("dark", Color("050505"))
	m.set_shader_parameter("levels", levels)
	m.set_shader_parameter("pixel_size", pixel)
	d.material = m
	host.move_child(d, 0)


static func scanlines() -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/scanline.gdshader")
	r.material = m
	return r


static func glitch_material(amount: float = 0.3) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/glitch_text.gdshader")
	m.set_shader_parameter("amount", amount)
	return m


static func dither_image_material(levels: float = 2.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/dither_image.gdshader")
	m.set_shader_parameter("levels", levels)
	m.set_shader_parameter("light", G.CREAM)
	m.set_shader_parameter("dark", Color("050505"))
	return m


static func rule(color: Color = Color(Design.GOLD, 0.26), height: int = 1) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.custom_minimum_size = Vector2(0, height)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func divider() -> ColorRect:
	return rule()


static func panel(pad: int = 20, alpha: float = 0.92) -> PanelContainer:
	if _theme == null:
		theme()
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(Design.PANEL.r, Design.PANEL.g, Design.PANEL.b, alpha)
	sb.border_color = Design.BEZEL_EDGE
	sb.set_border_width_all(Design.BORDER_WIDTH)
	sb.set_corner_radius_all(Design.PANEL_RADIUS)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	sb.shadow_color = Color(0, 0, 0, 0.42)
	sb.shadow_size = Design.SHADOW_SIZE
	sb.shadow_offset = Design.SHADOW_OFFSET
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p


static func paper(pad: int = 22) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Design.PAPER
	sb.border_color = Design.INK
	sb.set_border_width_all(Design.BORDER_WIDTH)
	sb.set_corner_radius_all(Design.PANEL_RADIUS)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	sb.shadow_color = Color(0, 0, 0, 0.38)
	sb.shadow_size = Design.SHADOW_SIZE
	sb.shadow_offset = Design.SHADOW_OFFSET
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p


static func plate_bg(alpha: float = 0.92) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.075, 0.068, 0.058, alpha)
	sb.border_color = Color(Design.GOLD, 0.34)
	sb.set_border_width_all(Design.BORDER_WIDTH)
	sb.set_corner_radius_all(Design.CORNER_RADIUS)
	sb.shadow_color = Color(0, 0, 0, 0.42)
	sb.shadow_size = Design.SHADOW_SIZE
	sb.shadow_offset = Design.SHADOW_OFFSET
	return sb


static func focus_ring() -> StyleBoxFlat:
	## A visible keyboard focus ring. Buttons used to opt out of focus entirely,
	## which made the whole game unreachable with Tab on a laptop.
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = Color(Design.PHOSPHOR, 0.9)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(Design.BUTTON_RADIUS + 2)
	return sb


static func button(text: String, primary: bool = false, size: int = 19) -> Button:
	var b: Button = preload("res://scripts/MechanicalButton.gd").new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", maxi(15, size - 1))
	b.add_theme_font_override("font", body_med_font())
	b.custom_minimum_size = Vector2(0, 50 if is_compact() else 54)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var radius := Design.BUTTON_RADIUS_LG
	var normal := StyleBoxFlat.new()
	if primary:
		normal.bg_color = Design.GOLD
		normal.border_color = Design.BRASS_DEEP
	else:
		normal.bg_color = Color(Design.PANEL.r, Design.PANEL.g, Design.PANEL.b, 0.95)
		normal.border_color = Color(Design.CREAM, 0.20)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(radius)
	normal.content_margin_left = 18 if is_compact() else 30
	normal.content_margin_right = 18 if is_compact() else 30
	normal.content_margin_top = 12 if is_compact() else 14
	normal.content_margin_bottom = 12 if is_compact() else 14
	normal.shadow_color = Color(0, 0, 0, 0.42)
	normal.shadow_size = Design.SHADOW_SIZE
	normal.shadow_offset = Design.SHADOW_OFFSET

	var hover := normal.duplicate() as StyleBoxFlat
	if primary:
		hover.bg_color = Color("ffc07a")
		hover.border_color = Design.GOLD_SOFT
	else:
		hover.bg_color = Color(Design.GOLD, 0.16)
		hover.border_color = Color(Design.GOLD, 0.72)
	hover.shadow_color = Color(Design.GOLD, 0.18)
	hover.shadow_size = Design.SHADOW_SIZE + 4
	hover.shadow_offset = Design.SHADOW_OFFSET + Vector2(0, 1)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Design.GOLD_SOFT if primary else Color(Design.GOLD, 0.26)
	pressed.border_color = Design.GOLD_SOFT
	pressed.shadow_size = 3
	pressed.shadow_offset = Vector2(0, 1)

	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(Design.BEZEL, 0.55)
	disabled.border_color = Color(Design.CREAM, 0.14)
	disabled.shadow_size = 0

	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", focus_ring())
	b.add_theme_color_override("font_color", Design.INK if primary else Design.CREAM)
	b.add_theme_color_override("font_hover_color", Design.INK if primary else Design.CREAM)
	b.add_theme_color_override("font_pressed_color", Design.INK if primary else Design.CREAM)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.26))
	juice_button(b)
	return b


static func ink_button(text: String, primary: bool = true, size: int = 16) -> Button:
	var b: Button = preload("res://scripts/MechanicalButton.gd").new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", maxi(14, size - 1))
	b.add_theme_font_override("font", body_med_font())
	b.custom_minimum_size = Vector2(0, 46)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	normal.bg_color = Design.INK if primary else Color(Design.PAPER_DEEP, 0.55)
	normal.border_color = Design.INK if primary else Color(Design.BRASS, 0.55)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(Design.BUTTON_RADIUS)
	normal.content_margin_left = 22
	normal.content_margin_right = 22
	normal.content_margin_top = 11
	normal.content_margin_bottom = 11
	normal.shadow_color = Color(Design.INK, 0.32)
	normal.shadow_size = 5
	normal.shadow_offset = Vector2(0, 3)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Design.BRASS_DEEP if primary else Design.GOLD
	hover.border_color = Design.INK
	hover.shadow_color = Color(Design.INK, 0.42)
	hover.shadow_size = 8
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("0d0b09") if primary else Color(Design.CREAM, 0.78)
	pressed.shadow_size = 2
	pressed.shadow_offset = Vector2(0, 1)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", focus_ring())
	b.add_theme_color_override("font_color", Design.PAPER if primary else Design.INK)
	b.add_theme_color_override("font_hover_color", Design.CREAM if primary else Design.INK)
	b.add_theme_color_override("font_pressed_color", Design.CREAM if primary else Design.INK)
	juice_button(b)
	return b


static func ghost_button(text: String, size: int = 17) -> Button:
	var b: Button = preload("res://scripts/MechanicalButton.gd").new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", maxi(13, size - 2))
	b.add_theme_font_override("font", body_med_font() if has_kannada(text) else mono_font())
	b.custom_minimum_size = Vector2(0, 46 if is_compact() else 42)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(Design.BEZEL, 0.42)
	sb.border_color = Color(Design.CREAM, 0.28)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(Design.BUTTON_RADIUS)
	sb.content_margin_left = 12 if is_compact() else 17
	sb.content_margin_right = 12 if is_compact() else 17
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	var hover := sb.duplicate() as StyleBoxFlat
	hover.bg_color = Color(Design.GOLD, 0.94)
	hover.border_color = Design.INK
	hover.shadow_color = Color(0, 0, 0, 0.42)
	hover.shadow_size = Design.SHADOW_SIZE
	hover.shadow_offset = Design.SHADOW_OFFSET
	var pressed := sb.duplicate() as StyleBoxFlat
	pressed.bg_color = Design.GOLD_SOFT
	pressed.border_color = Design.INK
	pressed.shadow_size = 2
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", focus_ring())
	b.add_theme_color_override("font_color", Design.CREAM)
	b.add_theme_color_override("font_hover_color", Design.INK)
	b.add_theme_color_override("font_pressed_color", Design.INK)
	juice_button(b)
	return b


static func link_button(text: String, size: int = 11, color: Color = Design.CREAM) -> Button:
	var b: Button = preload("res://scripts/MechanicalButton.gd").new()
	b.plain = true
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_font_override("font", body_med_font() if has_kannada(text) else tracked_font("mono", 1))
	b.add_theme_color_override("font_color", Color(color, 0.90))
	b.add_theme_color_override("font_hover_color", Design.GOLD)
	b.add_theme_color_override("font_pressed_color", Design.GOLD_SOFT)
	var glyph_only := text.strip_edges().length() <= 2
	b.custom_minimum_size = Vector2(40, 40) if glyph_only else (Vector2(44, 38) if is_compact() else Vector2(0, 32))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var pad_x := 8 if glyph_only else (11 if is_compact() else 14)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0.0)
	normal.border_color = Color(0, 0, 0, 0.0)
	normal.set_corner_radius_all(Design.PILL_RADIUS)
	normal.content_margin_left = pad_x
	normal.content_margin_right = pad_x
	normal.content_margin_top = 6
	normal.content_margin_bottom = 6
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(Design.GOLD, 0.14)
	hover.border_color = Color(Design.GOLD, 0.34)
	hover.set_border_width_all(1)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(Design.GOLD, 0.24)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", focus_ring())
	return b


static func back_button() -> Button:
	var b := ghost_button("‹", 20)
	b.custom_minimum_size = Vector2(40, 40)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b


## The single source of truth for the language switch. Every screen should use
## this so the control looks and behaves the same everywhere.
static func language_button(size: int = 11) -> Button:
	var b := link_button("EN  ·  ಕನ್ನಡ", size, Color(Design.CREAM, 0.88))
	b.tooltip_text = "English / ಕನ್ನಡ  ·  press L"
	b.pressed.connect(func():
		Sfx.play("click")
		G.toggle_lang())
	return b


static func pill(text: String, color: Color = Design.PHOSPHOR, size: int = 14) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(color, 0.10)
	sb.border_color = Color(color, 0.46)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(Design.PILL_RADIUS)
	sb.content_margin_left = 11
	sb.content_margin_right = 11
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	p.add_theme_stylebox_override("panel", sb)
	var pl := micro(text, color, maxi(9, size - 3))
	pl.autowrap_mode = TextServer.AUTOWRAP_OFF
	p.add_child(pl)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func kstars(n: int, total: int = 5, size: int = 18) -> HBoxContainer:
	var h := hbox(3)
	for i in total:
		var p := StarPip.new()
		p.setup(i < n, G.GOLD if i < n else Color(G.GOLD, 0.5), float(size))
		h.add_child(p)
	return h


static func pip_row(states: Array, size: float = 13.0, current_color: Color = G.VERMILION) -> HBoxContainer:
	var h := hbox(5)
	for st in states:
		var p := StarPip.new()
		var v := int(st)
		var col := G.GOLD if v == 2 else (current_color if v == 1 else Color(G.GOLD, 0.5))
		p.setup(v > 0, col, size)
		h.add_child(p)
	return h


## Seven small diamonds that read as lanterns being lit.
static func progress_pips(done: int, total: int = 7, px: float = 9.0) -> HBoxContainer:
	var h := hbox(5)
	for i in total:
		var p := ProgressPip.new()
		p.setup(i < done, i == done, G.GOLD, px)
		h.add_child(p)
	return h


static func brand_mark(px: float = 26.0) -> Control:
	var m := BrandMark.new()
	m.custom_minimum_size = Vector2(px, px)
	m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return m


static func app_bar(title: String, subtitle: String = "", back_route: String = "res://scenes/Lab.tscn", actions: Array = [], progress: Vector2i = Vector2i(-1, -1), back_label: String = "The Sky Lab", status: Label = null) -> Control:
	var compact := UI.is_compact()
	var wrap := vbox(9)
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Keep the first control clear of a phone status bar.
	var top_pad := Control.new()
	top_pad.custom_minimum_size = Vector2(0, 14 if compact else 0)
	top_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(top_pad)

	var row := hbox(14 if not compact else 8)
	wrap.add_child(row)

	var back_text := G.tr_ui(back_label) if back_label != "" else ""
	var back := link_button("‹" if compact else "‹" + ("   " + back_text if back_text != "" else ""), 11)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back.custom_minimum_size = Vector2(40, 40) if compact else Vector2(0, 32)
	if back_route != "":
		back.pressed.connect(func():
			Sfx.play("click")
			Router.go(back_route))
	row.add_child(back)

	var sep := ColorRect.new()
	sep.color = Color(G.GOLD, 0.22)
	sep.custom_minimum_size = Vector2(1, 26)
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(sep)

	var tv := vbox(0)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(tv)
	var t := heading(title, 16 if compact else 24)
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	t.clip_text = true
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.custom_minimum_size = Vector2(0, 0)
	tv.add_child(t)
	if subtitle != "" and not compact:
		tv.add_child(micro(subtitle, Color(G.MUTED, 0.95), 9))

	if progress.x >= 0:
		var pv := hbox(6)
		pv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var pv_wrap := PanelContainer.new()
		var psb := StyleBoxFlat.new()
		psb.bg_color = Color(0.030, 0.028, 0.024, 0.62)
		psb.border_color = Color(G.GOLD, 0.18)
		psb.set_border_width_all(1)
		psb.set_corner_radius_all(2)
		psb.content_margin_left = 7
		psb.content_margin_right = 7
		psb.content_margin_top = 3
		psb.content_margin_bottom = 3
		pv_wrap.add_theme_stylebox_override("panel", psb)
		pv_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pv_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pv_wrap.add_child(pv)
		row.add_child(pv_wrap)
		var pips := hbox(4)
		pips.add_theme_constant_override("separation", 4)
		pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not compact:
			for i in progress.y:
				var pip := ProgressPip.new()
				pip.setup(i < progress.x, i == progress.x, G.GOLD, 8.0)
				pips.add_child(pip)
			pv.add_child(pips)
		var pl := micro("%d/%d" % [progress.x, progress.y], Color(G.GOLD, 0.9), 8)
		pl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pv.add_child(pl)

	if status != null and not compact:
		status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(status)

	# When a slide opens a live exhibit, the walk back must be one key, not a
	# trip through the hub. Backspace does the same from anywhere in a lab.
	if G.seminar_return:
		var deck := link_button("PRESENT  ·  DECK", 11)
		deck.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		deck.custom_minimum_size = Vector2(44 if compact else 0, 44 if compact else 32)
		deck.add_theme_color_override("font_color", G.GOLD)
		deck.pressed.connect(func(): Router.go("res://scenes/Seminar.tscn"))
		row.add_child(deck)

	for a in actions:
		var d: Dictionary = a
		var act_text := G.tr_ui(str(d.get("text", "")))
		var b := link_button(act_text, 10 if compact else 11)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.custom_minimum_size = Vector2(0, 36 if compact else 32)
		if d.has("fn"):
			b.pressed.connect(d["fn"])
		row.add_child(b)

	var lang_btn := language_button(11 if not compact else 10)
	lang_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lang_btn.custom_minimum_size = Vector2(0, 36 if compact else 32)
	row.add_child(lang_btn)

	var edge := Control.new()
	edge.custom_minimum_size = Vector2(8, 0)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(edge)

	wrap.add_child(rule(Color(Design.PHOSPHOR, 0.22), 1))
	return wrap


## A full-screen cassette bezel: a warm outer shell and one phosphor hairline.
static func print_frame(inset: int = 14) -> Control:
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.offset_left = inset
	c.offset_top = inset
	c.offset_right = -inset
	c.offset_bottom = -inset
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var outer := Panel.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = Design.BEZEL_EDGE
	sb.set_border_width_all(Design.BORDER_WIDTH)
	sb.set_corner_radius_all(Design.BEZEL_CORNER)
	outer.add_theme_stylebox_override("panel", sb)
	c.add_child(outer)
	var inner := Panel.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 3
	inner.offset_top = 3
	inner.offset_right = -3
	inner.offset_bottom = -3
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb2 := StyleBoxFlat.new()
	sb2.bg_color = Color(0, 0, 0, 0)
	sb2.border_color = Color(Design.PHOSPHOR, 0.20)
	sb2.set_border_width_all(1)
	sb2.set_corner_radius_all(Design.CORNER_RADIUS)
	inner.add_theme_stylebox_override("panel", sb2)
	c.add_child(inner)
	return c


static func grain(alpha: float = 0.05) -> Control:
	if not ResourceLoader.exists(GRAIN_PATH):
		return Control.new()
	var t := TextureRect.new()
	t.texture = load(GRAIN_PATH)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate = Color(1, 1, 1, alpha)
	return t


static func scrim(from_top: bool = true, height: int = 150, strength: float = 0.88) -> Control:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([
		Color(0.030, 0.028, 0.024, strength),
		Color(0.030, 0.028, 0.024, strength * 0.45),
		Color(0.030, 0.028, 0.024, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 4
	tex.height = 64
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if from_top else Control.PRESET_BOTTOM_WIDE)
	if from_top:
		tr.offset_bottom = height
	else:
		tr.offset_top = -height
		if not from_top:
			tr.flip_v = true
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


static func fade_in(node: CanvasItem, delay: float = 0.0, dur: float = 0.5) -> void:
	node.modulate.a = 0.0
	var tw := node.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(node, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_SINE)


static func full_rect(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


static func scroll() -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return s


static func margin(l: int, t: int, r: int, b: int) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", l)
	m.add_theme_constant_override("margin_top", t)
	m.add_theme_constant_override("margin_right", r)
	m.add_theme_constant_override("margin_bottom", b)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return m


static func _juice_to(b: Control, target: Vector2, rot: float, dur: float) -> void:
	if G.reduced_motion:
		return
	if b.size.x > 1.0:
		b.pivot_offset = b.size * 0.5
	if b.has_meta("_juice_tw"):
		var old = b.get_meta("_juice_tw")
		if old is Tween:
			old.kill()
	var tw := b.create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "scale", target, dur)
	tw.tween_property(b, "rotation", rot, dur)
	b.set_meta("_juice_tw", tw)


static func juice_button(b: Button) -> void:
	## Every control answers the hand: hover lifts, press squashes, release
	## springs back. This is the cheapest way to make the whole surface feel alive.
	if b.has_meta("_juiced"):
		return
	b.set_meta("_juiced", true)
	b.mouse_entered.connect(func():
		_juice_to(b, Vector2(1.035, 1.035), deg_to_rad(-0.6), 0.14)
		Sfx.play("tick", -28.0, randf_range(0.92, 1.12)))
	b.mouse_exited.connect(func(): _juice_to(b, Vector2.ONE, 0.0, 0.18))
	b.button_down.connect(func(): _juice_to(b, Vector2(0.95, 0.95), deg_to_rad(0.4), 0.06))
	b.button_up.connect(func():
		_juice_to(b, Vector2(1.03, 1.03), deg_to_rad(-0.3), 0.12)
		if not G.reduced_motion:
			Juice.burst(b.get_global_mouse_position(), G.GOLD))
	b.focus_entered.connect(func(): _juice_to(b, Vector2(1.02, 1.02), 0.0, 0.12))
	b.focus_exited.connect(func(): _juice_to(b, Vector2.ONE, 0.0, 0.14))


static func marquee(text: String, color: Color = G.GOLD, size: int = 14) -> Control:
	var m: Control = preload("res://scripts/Marquee.gd").new()
	m.setup(text, color, size)
	return m


static func sticker(text: String, bg: Color = G.VERMILION, fg: Color = G.CREAM, rot: float = -2.0) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Design.INK
	sb.set_border_width_all(Design.BORDER_WIDTH)
	sb.set_corner_radius_all(Design.CORNER_RADIUS)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	sb.shadow_color = Color(0, 0, 0, 0.48)
	sb.shadow_size = Design.SHADOW_SIZE
	sb.shadow_offset = Design.SHADOW_OFFSET
	p.add_theme_stylebox_override("panel", sb)
	var l := label(text.to_upper(), 12, fg, "display")
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.rotation = deg_to_rad(rot)
	p.resized.connect(func(): p.pivot_offset = p.size * 0.5)
	return p


static func slash(color: Color = G.VERMILION, height: int = 12) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.custom_minimum_size = Vector2(0, height)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## A framed image plate: cream mat, hairline, image window, optional caption.
static func image_plate(tex: Texture2D, height: float, caption: String = "", rotate_deg: float = 0.0) -> Control:
	var wrap := vbox(7)
	var frame := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Design.PAPER
	sb.border_color = Design.INK
	sb.set_border_width_all(Design.BORDER_WIDTH)
	sb.set_corner_radius_all(Design.CORNER_RADIUS)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = Design.SHADOW_SIZE
	sb.shadow_offset = Design.SHADOW_OFFSET
	frame.add_theme_stylebox_override("panel", sb)
	frame.custom_minimum_size = Vector2(0, height)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(frame)

	var img := TextureRect.new()
	img.texture = tex
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	img.offset_left = 9
	img.offset_top = 9
	img.offset_right = -9
	img.offset_bottom = -9
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(img)
	if rotate_deg != 0.0:
		frame.pivot_offset = Vector2(0, height * 0.5)
		frame.rotation = deg_to_rad(rotate_deg)
	if caption != "":
		var cap := micro(caption, Color(G.MUTED, 0.95), 9)
		cap.autowrap_mode = TextServer.AUTOWRAP_OFF
		cap.clip_text = true
		cap.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cap.custom_minimum_size = Vector2(0, 0)
		wrap.add_child(cap)
	return wrap

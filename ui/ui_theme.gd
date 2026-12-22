class_name UITheme
extends RefCounted

## Shared design tokens and programmatic UI StyleBox builders for GRAVITY FLIP (NextBuildX).
## Keeps every screen visually cohesive without relying on default Godot theme styles.

const BG_DEEP := Color("#070b1f")
const BG_PANEL := Color("#0e1535")
const BG_PANEL_DARK := Color("#090e26")
const BG_GLASS := Color(0.055, 0.082, 0.21, 0.90)

const CYAN := Color("#00e5ff")
const CYAN_SOFT := Color("#6ef2ff")
const BLUE := Color("#3b82f6")
const PURPLE := Color("#8b5cf6")
const MAGENTA := Color("#f43f8e")
const HAZARD_RED := Color("#ff3b6b")
const GOLD := Color("#ffd166")
const GOLD_BRIGHT := Color("#ffe58a")
const SUCCESS := Color("#2dd4bf")

const TEXT_WHITE := Color("#f4f8ff")
const TEXT_MUTED := Color("#8ea3cc")
const TEXT_DIM := Color("#5b6d94")

# Professional Android Dashboard design system tokens (GRAVITY FLIP 4.0)
const DASH_BG := Color("#070D1B")
const DASH_SEC := Color("#101A30")
const DASH_CARD := Color("#111D35")
const DASH_CARD_HOV := Color("#162544")
const DASH_BORDER := Color("#263B5D")
const DASH_CYAN := Color("#00BCEB")
const DASH_TEXT := Color("#F4F7FC")
const DASH_MUTED := Color("#9BAAC3")
const DASH_GOLD := Color("#E5B84B")
const DASH_GREEN := Color("#22C55E")
const DASH_RED := Color("#EF4444")

static func make_dash_card(bg: Color = DASH_CARD, border: Color = DASH_BORDER, radius: int = 16, bw: int = 1, pad_x: int = 14, pad_y: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 1.2
	return sb

static func style_dash_button(btn: Button, bg: Color = DASH_CARD, hover_bg: Color = DASH_CARD_HOV, border: Color = DASH_BORDER, radius: int = 12, text_col: Color = DASH_TEXT) -> void:
	var n := make_dash_card(bg, border, radius, 1, 10, 6)
	var h := make_dash_card(hover_bg, border.lightened(0.18), radius, 1, 10, 6)
	var d := make_dash_card(Color("#0B1324"), Color("#1A2945"), radius, 1, 10, 6)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("disabled", d)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col.lightened(0.12))
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_disabled_color", Color("#64748B"))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	attach_button_juice(btn)

static func apply_dash_primary_button(btn: Button) -> void:
	var n := make_dash_card(DASH_CYAN, Color("#4DD8FA"), 14, 0, 14, 10)
	n.shadow_color = Color(0.0, 0.74, 0.92, 0.25)
	n.shadow_size = 8
	n.shadow_offset = Vector2(0, 3)
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = Color("#1ACBF5")
	var p := n.duplicate() as StyleBoxFlat
	p.bg_color = Color("#009BC2")
	var d := make_dash_card(Color("#15243D"), Color("#263B5D"), 14, 1, 14, 10)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("disabled", d)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color("#041321"))
	btn.add_theme_color_override("font_hover_color", Color("#041321"))
	btn.add_theme_color_override("font_pressed_color", Color("#041321"))
	btn.add_theme_color_override("font_disabled_color", Color("#64748B"))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	attach_button_juice(btn)

static func get_ui_scale_delta() -> int:
	return 2 if float(SaveManager.data.get("ui_text_scale", 1.0)) > 1.04 else 0

# ==============================================================================
# PLAYFUL KID-FRIENDLY ARCADE DESIGN SYSTEM (Fredoka Rounded + Toy Candy UI!)
# ==============================================================================
const FUN_SKY_TOP := Color("#19B5FF")
const FUN_SKY_MID := Color("#3E84FF")
const FUN_SKY_BOT := Color("#6D5CFF")
const FUN_NAVY := Color("#1B2452")
const FUN_TEXT_DARK := Color("#0E1738")
const FUN_TEXT_SOFT := Color("#2D3F6B")
const FUN_WHITE := Color("#FFFFFF")
const FUN_CREAM := Color("#F4F9FF")
const FUN_GREEN := Color("#23D96B")
const FUN_GREEN_DARK := Color("#139E4A")
const FUN_BLUE := Color("#2EB8FF")
const FUN_BLUE_DARK := Color("#1482C7")
const FUN_PINK := Color("#FF5FA2")
const FUN_PINK_DARK := Color("#C93072")
const FUN_YELLOW := Color("#FFCC33")
const FUN_YELLOW_DARK := Color("#CF9300")
const FUN_PURPLE := Color("#9E6BFF")
const FUN_PURPLE_DARK := Color("#6A38CC")
const FUN_CYAN := Color("#20D4CE")
const FUN_CYAN_DARK := Color("#0E9A96")
const FUN_ORANGE := Color("#FF8C42")
const FUN_ORANGE_DARK := Color("#C95B16")
const FUN_RED := Color("#FF4E6D")
const FUN_RED_DARK := Color("#BF2241")

static var _nunito_semi: FontFile = null
static var _nunito_bold: FontFile = null
static var _nunito_extra: FontFile = null

static func get_font_semibold() -> Font:
	if _nunito_semi == null and ResourceLoader.exists("res://assets/fonts/Nunito-SemiBold.ttf"):
		_nunito_semi = load("res://assets/fonts/Nunito-SemiBold.ttf") as FontFile
	return _nunito_semi if _nunito_semi != null else ThemeDB.fallback_font

static func get_font_bold() -> Font:
	if _nunito_bold == null and ResourceLoader.exists("res://assets/fonts/Nunito-Bold.ttf"):
		_nunito_bold = load("res://assets/fonts/Nunito-Bold.ttf") as FontFile
	return _nunito_bold if _nunito_bold != null else ThemeDB.fallback_font

static func get_font_extrabold() -> Font:
	if _nunito_extra == null and ResourceLoader.exists("res://assets/fonts/Nunito-ExtraBold.ttf"):
		_nunito_extra = load("res://assets/fonts/Nunito-ExtraBold.ttf") as FontFile
	return _nunito_extra if _nunito_extra != null else get_font_bold()

static func get_fun_font(bold: bool = true) -> Font:
	return get_font_bold() if bold else get_font_semibold()

static func apply_fun_font(ctrl: Control, font_size: int, color: Color = FUN_TEXT_DARK, bold: bool = true, shadow_col: Color = Color.TRANSPARENT, shadow_sz: int = 0) -> void:
	var f := get_font_bold() if bold else get_font_semibold()
	ctrl.add_theme_font_override("font", f)
	ctrl.add_theme_font_size_override("font_size", font_size)
	ctrl.add_theme_color_override("font_color", color)
	ctrl.add_theme_constant_override("outline_size", 0)
	if shadow_sz > 0 and shadow_col.a > 0.0:
		ctrl.add_theme_color_override("font_shadow_color", Color(shadow_col.r, shadow_col.g, shadow_col.b, 0.55))
		ctrl.add_theme_constant_override("shadow_offset_x", 0)
		ctrl.add_theme_constant_override("shadow_offset_y", 2)
	else:
		ctrl.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)

static func apply_extrabold_font(ctrl: Control, font_size: int, color: Color = FUN_TEXT_DARK, shadow_col: Color = Color.TRANSPARENT, shadow_sz: int = 0) -> void:
	ctrl.add_theme_font_override("font", get_font_extrabold())
	ctrl.add_theme_font_size_override("font_size", font_size)
	ctrl.add_theme_color_override("font_color", color)
	ctrl.add_theme_constant_override("outline_size", 0)
	if shadow_sz > 0 and shadow_col.a > 0.0:
		ctrl.add_theme_color_override("font_shadow_color", Color(shadow_col.r, shadow_col.g, shadow_col.b, 0.58))
		ctrl.add_theme_constant_override("shadow_offset_x", 0)
		ctrl.add_theme_constant_override("shadow_offset_y", 3)
	else:
		ctrl.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)

static func make_toy_card(bg: Color = FUN_WHITE, border: Color = FUN_NAVY, radius: int = 22, bw: int = 3, bottom_bw: int = 6, pad_x: int = 16, pad_y: int = 14) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.border_width_bottom = bottom_bw
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.06, 0.09, 0.25, 0.22)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y + maxi(0, bottom_bw - bw)
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 1.4
	return sb

static func style_toy_button(btn: Button, fill: Color, bottom_col: Color, text_col: Color = Color.WHITE, radius: int = 20, outline_sz: int = 0) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = fill
	n.border_color = bottom_col
	n.set_border_width_all(2)
	n.border_width_bottom = 6
	n.set_corner_radius_all(radius)
	n.shadow_color = Color(0.05, 0.08, 0.24, 0.24)
	n.shadow_size = 8
	n.shadow_offset = Vector2(0, 4)
	n.content_margin_left = 14
	n.content_margin_right = 14
	n.content_margin_top = 8
	n.content_margin_bottom = 12
	n.anti_aliasing = true
	n.anti_aliasing_size = 1.3

	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = fill.lightened(0.09)
	var p := n.duplicate() as StyleBoxFlat
	p.bg_color = fill.darkened(0.05)
	p.border_width_bottom = 3
	var d := n.duplicate() as StyleBoxFlat
	d.bg_color = Color("#CBD5E1")
	d.border_color = Color("#94A3B8")

	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("disabled", d)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_font_override("font", get_font_extrabold())
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_disabled_color", Color("#475569"))
	btn.add_theme_constant_override("outline_size", 0)
	btn.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	attach_button_juice(btn)

static func make_panel_style(
	bg_color: Color = BG_GLASS,
	border_color: Color = Color(0.0, 0.9, 1.0, 0.35),
	radius: int = 20,
	border_width: int = 2,
	shadow_alpha: float = 0.45
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.0, 0.0, 0.06, shadow_alpha)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 1.2
	return sb

static func make_button_style(
	bg_color: Color,
	border_color: Color,
	radius: int = 16,
	border_width: int = 2,
	shadow_color: Color = Color(0.0, 0.0, 0.0, 0.35),
	shadow_size: int = 8
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.border_width_bottom = border_width + 3
	sb.set_corner_radius_all(radius)
	sb.shadow_color = shadow_color
	sb.shadow_size = shadow_size
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 14
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 1.2
	return sb

static func apply_primary_button(btn: Button, accent: Color = CYAN) -> void:
	var dark_fill := accent.darkened(0.68)
	var mid_fill := accent.darkened(0.55)
	var glow := Color(accent.r, accent.g, accent.b, 0.32)
	btn.add_theme_stylebox_override("normal", make_button_style(mid_fill, accent, 20, 2, glow, 14))
	btn.add_theme_stylebox_override("hover", make_button_style(mid_fill.lightened(0.12), accent.lightened(0.2), 20, 2, Color(accent.r, accent.g, accent.b, 0.45), 18))
	btn.add_theme_stylebox_override("pressed", make_button_style(dark_fill, accent, 20, 2, glow, 6))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", TEXT_WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", CYAN_SOFT)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	attach_button_juice(btn)

static func apply_hero_play_button(btn: Button) -> void:
	var normal := make_button_style(Color("#00a8d6"), Color("#99f8ff"), 26, 3, Color(0.0, 0.9, 1.0, 0.50), 22)
	normal.border_width_bottom = 6
	normal.border_color = Color("#006d9e")
	var hover := make_button_style(Color("#00c4f0"), Color("#ffffff"), 26, 3, Color(0.0, 0.95, 1.0, 0.65), 26)
	hover.border_width_bottom = 6
	hover.border_color = Color("#0082b8")
	var pressed := make_button_style(Color("#008cb8"), Color("#7ceeff"), 26, 3, Color(0.0, 0.9, 1.0, 0.35), 10)
	pressed.border_width_bottom = 3
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color("#031326"))
	btn.add_theme_color_override("font_hover_color", Color("#020c18"))
	btn.add_theme_color_override("font_pressed_color", Color("#031326"))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	attach_button_juice(btn)

static func apply_secondary_button(btn: Button, border_accent: Color = Color(0.55, 0.68, 0.96, 0.55)) -> void:
	btn.add_theme_stylebox_override("normal", make_button_style(Color("#121b42"), border_accent, 18, 2, Color(0, 0, 0, 0.35), 8))
	btn.add_theme_stylebox_override("hover", make_button_style(Color("#1a2759"), border_accent.lightened(0.25), 18, 2, Color(0.2, 0.6, 1.0, 0.25), 12))
	btn.add_theme_stylebox_override("pressed", make_button_style(Color("#0c1330"), border_accent, 18, 2, Color(0, 0, 0, 0.25), 4))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("disabled", make_button_style(Color("#0b1024"), Color(0.3, 0.35, 0.5, 0.35), 18, 2, Color(0, 0, 0, 0.15), 2))
	btn.add_theme_color_override("font_color", TEXT_WHITE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", CYAN_SOFT)
	btn.add_theme_color_override("font_disabled_color", TEXT_DIM)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	attach_button_juice(btn)

static func apply_icon_button(btn: Button, border_accent: Color = CYAN) -> void:
	var n := make_button_style(Color(0.06, 0.10, 0.24, 0.85), Color(border_accent.r, border_accent.g, border_accent.b, 0.65), 14, 2, Color(0, 0, 0, 0.35), 6)
	n.content_margin_left = 8
	n.content_margin_right = 8
	n.content_margin_top = 6
	n.content_margin_bottom = 8
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.11, 0.18, 0.40, 0.92)
	h.border_color = border_accent
	var p := n.duplicate() as StyleBoxFlat
	p.bg_color = Color(0.04, 0.07, 0.18, 0.95)
	p.border_width_bottom = 2
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", TEXT_WHITE)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	attach_button_juice(btn)

static func attach_button_juice(btn: Button) -> void:
	if btn.has_meta("juiced"):
		return
	btn.set_meta("juiced", true)
	btn.resized.connect(func(): btn.pivot_offset = btn.size * 0.5)
	btn.pivot_offset = btn.size * 0.5
	btn.button_down.connect(func():
		if bool(SaveManager.data.get("reduced_motion", false)):
			return
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(btn, "scale", Vector2(0.94, 0.94), 0.06).set_ease(Tween.EASE_OUT)
	)
	btn.button_up.connect(func():
		if bool(SaveManager.data.get("reduced_motion", false)):
			return
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	)
	btn.pressed.connect(func():
		if not btn.disabled:
			AudioManager.play_sfx("click", 0.04, 0.75)
	)

static func draw_star_polygon(canvas: CanvasItem, center: Vector2, outer_r: float, inner_r: float, color: Color, outline: Color = Color.TRANSPARENT, width: float = 0.0) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var angle := -PI * 0.5 + float(i) * PI / 5.0
		var r := outer_r if (i % 2 == 0) else inner_r
		pts.append(center + Vector2(cos(angle), sin(angle)) * r)
	canvas.draw_colored_polygon(pts, color)
	if width > 0.0 and outline.a > 0.0:
		pts.append(pts[0])
		canvas.draw_polyline(pts, outline, width, true)

static func get_safe_top_offset() -> float:
	# Keeps top HUD/pills clear of notches & punch-hole cameras on mobile devices.
	if not (OS.has_feature("mobile") or OS.has_feature("android")):
		return 0.0
	var safe := DisplayServer.get_display_safe_area()
	var win_size := DisplayServer.window_get_size()
	if win_size.y <= 0:
		return 0.0
	var logical_top := float(safe.position.y) * (960.0 / float(win_size.y))
	return clampf(logical_top, 0.0, 48.0)

static func get_safe_bottom_offset() -> float:
	if not (OS.has_feature("mobile") or OS.has_feature("android")):
		return 0.0
	var safe := DisplayServer.get_display_safe_area()
	var win_size := DisplayServer.window_get_size()
	if win_size.y <= 0:
		return 0.0
	var bottom_px := float(win_size.y - (safe.position.y + safe.size.y))
	var logical_bot := maxf(0.0, bottom_px) * (960.0 / float(win_size.y))
	return clampf(logical_bot, 0.0, 44.0)

extends Control

## Official NextBuildX opening splash screen for GRAVITY FLIP.
## Displays the exact provided NextBuildX artwork ("PLAY • EXPLORE • ENJOY")
## centered proportionally on pure black with a subtle animated green glow,
## smooth fade-in, ~2.0s display, and flicker-free fade-out into the Main Menu.

const LOGO_TEX := preload("res://assets/branding/nextbuildx_splash_logo.jpg")

var _glow: _GreenGlow
var _logo_rect: TextureRect
var _leaving: bool = false

func _ready() -> void:
	_build_ui()
	_run_sequence()

func _build_ui() -> void:
	# Pure black full-screen background matches the logo corners & boot splash color seamlessly.
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Responsive margin keeps the square logo cleanly padded on every phone & desktop aspect.
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)

	_logo_rect = TextureRect.new()
	_logo_rect.texture = LOGO_TEX
	_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_logo_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_logo_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo_rect.modulate.a = 0.0
	margin.add_child(_logo_rect)

	# Soft feathered additive radial glow on the floor rings (zero hard edges, zero shader cost)
	var floor_glow := _make_soft_glow_node()
	add_child(floor_glow)

	# Additive emerald ring overlay pulses subtly along the NX circle with zero seams.
	_glow = _GreenGlow.new()
	_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.floor_glow = floor_glow
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = add_mat
	add_child(_glow)

func _make_soft_glow_node() -> TextureRect:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([
		Color(0.0, 1.0, 0.62, 0.22),
		Color(0.0, 0.85, 0.50, 0.06),
		Color(0.0, 0.85, 0.50, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128

	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.modulate.a = 0.0
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	rect.material = add_mat
	return rect

func _run_sequence() -> void:
	var reduced := bool(SaveManager.data.get("reduced_motion", false))
	_logo_rect.modulate.a = 0.0
	_glow.modulate.a = 0.0

	if not reduced:
		_logo_rect.scale = Vector2(0.95, 0.95)
		_logo_rect.resized.connect(func(): _logo_rect.pivot_offset = _logo_rect.size * 0.5)
		_logo_rect.pivot_offset = _logo_rect.size * 0.5

	# Smooth fade-in
	var tw_in := create_tween()
	tw_in.set_parallel(true)
	tw_in.tween_property(_logo_rect, "modulate:a", 1.0, 0.42).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw_in.tween_property(_glow, "modulate:a", 1.0, 0.55).set_ease(Tween.EASE_OUT)
	if _glow.floor_glow:
		tw_in.tween_property(_glow.floor_glow, "modulate:a", 1.0, 0.55).set_ease(Tween.EASE_OUT)
	if not reduced:
		tw_in.tween_property(_logo_rect, "scale", Vector2.ONE, 0.48).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await tw_in.finished

	if _leaving:
		return

	# Keep logo clearly visible for ~2.0 seconds
	await get_tree().create_timer(1.95).timeout
	_go_next()

func _unhandled_input(event: InputEvent) -> void:
	if _leaving:
		return
	if event is InputEventScreenTouch and event.pressed:
		_go_next()
	elif event is InputEventKey and event.pressed:
		_go_next()

func _go_next() -> void:
	if _leaving:
		return
	_leaving = true
	var tw_out := create_tween()
	tw_out.set_parallel(true)
	tw_out.tween_property(_logo_rect, "modulate:a", 0.0, 0.34).set_ease(Tween.EASE_IN)
	tw_out.tween_property(_glow, "modulate:a", 0.0, 0.34).set_ease(Tween.EASE_IN)
	if _glow.floor_glow:
		tw_out.tween_property(_glow.floor_glow, "modulate:a", 0.0, 0.34).set_ease(Tween.EASE_IN)
	await tw_out.finished
	GameManager.change_scene("res://scenes/main_menu.tscn", 0.16, Color.BLACK)

class _GreenGlow extends Control:
	var floor_glow: TextureRect
	var _t: float = 0.0
	func _ready() -> void:
		resized.connect(_layout_floor_glow)
		call_deferred("_layout_floor_glow")
	func _layout_floor_glow() -> void:
		if floor_glow == null:
			return
		var logo_side := maxf(64.0, minf(size.x - 36.0, size.y - 48.0))
		var c := size * 0.5
		var gw := logo_side * 0.86
		var gh := logo_side * 0.24
		floor_glow.size = Vector2(gw, gh)
		floor_glow.position = Vector2(c.x - gw * 0.5, c.y + logo_side * 0.31 - gh * 0.5)
	func _process(delta: float) -> void:
		if not bool(SaveManager.data.get("reduced_motion", false)):
			_t += delta
			if floor_glow != null and modulate.a > 0.0:
				var pulse := 0.5 + 0.5 * sin(_t * 2.5)
				floor_glow.self_modulate.a = 0.65 + pulse * 0.55
			queue_redraw()
	func _draw() -> void:
		var logo_side := maxf(64.0, minf(size.x - 36.0, size.y - 48.0))
		var c := size * 0.5
		var ring_r := logo_side * 0.42
		var ring_c := c + Vector2(0.0, -logo_side * 0.025)
		var pulse := 0.5 + 0.5 * sin(_t * 2.5)
		# Soft multi-width breathing emerald halo right along the NX ring (zero hard disc edges)
		draw_arc(ring_c, ring_r, 0.0, TAU, 64, Color(0.0, 0.95, 0.55, 0.025 + pulse * 0.04), 16.0, true)
		draw_arc(ring_c, ring_r, 0.0, TAU, 64, Color(0.0, 0.95, 0.58, 0.04 + pulse * 0.065), 8.0, true)
		draw_arc(ring_c, ring_r, 0.0, TAU, 64, Color(0.2, 1.0, 0.68, 0.04 + pulse * 0.06), 2.5, true)

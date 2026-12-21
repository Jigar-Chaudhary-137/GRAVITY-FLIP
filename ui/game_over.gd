class_name GameOverMenu
extends CanvasLayer

## Friendly, encouraging failure overlay with progress indicator and instant Retry.

signal retry_requested
signal menu_requested

const MESSAGES := [
	"SO CLOSE!",
	"NICE TRY!",
	"YOU GOT THIS!",
	"ALMOST THERE!",
	"ONE MORE FLIP!",
]

var _card: PanelContainer
var _title_lbl: Label
var _progress_lbl: Label
var _bar_fill: ColorRect
var _bar_track: Control

func _ready() -> void:
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.025, 0.02, 0.09, 0.74)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(390, 340)
	var style := UITheme.make_panel_style(Color(0.06, 0.08, 0.22, 0.96), Color(1.0, 0.35, 0.56, 0.65), 28, 2, 0.6)
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 30
	style.content_margin_bottom = 28
	_card.add_theme_stylebox_override("panel", style)
	center.add_child(_card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_card.add_child(v)

	_title_lbl = Label.new()
	_title_lbl.text = "SO CLOSE!"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 32)
	_title_lbl.add_theme_color_override("font_color", UITheme.TEXT_WHITE)
	v.add_child(_title_lbl)

	_progress_lbl = Label.new()
	_progress_lbl.text = "REACHED 0%"
	_progress_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_lbl.add_theme_font_size_override("font_size", 16)
	_progress_lbl.add_theme_color_override("font_color", UITheme.CYAN_SOFT)
	v.add_child(_progress_lbl)

	_bar_track = Panel.new()
	_bar_track.custom_minimum_size = Vector2(0, 14)
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(0.10, 0.14, 0.34, 0.9)
	ts.set_corner_radius_all(7)
	_bar_track.add_theme_stylebox_override("panel", ts)
	v.add_child(_bar_track)

	_bar_fill = ColorRect.new()
	_bar_fill.color = UITheme.MAGENTA
	_bar_fill.position = Vector2(2, 2)
	_bar_fill.size = Vector2(0, 10)
	_bar_track.add_child(_bar_fill)

	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 6)
	v.add_child(sp)

	var retry_btn := Button.new()
	retry_btn.text = "RETRY"
	retry_btn.custom_minimum_size = Vector2(0, 60)
	retry_btn.add_theme_font_size_override("font_size", 22)
	UITheme.apply_hero_play_button(retry_btn)
	retry_btn.pressed.connect(func(): retry_requested.emit())
	v.add_child(retry_btn)

	var menu_btn := Button.new()
	menu_btn.text = "MAIN MENU"
	menu_btn.custom_minimum_size = Vector2(0, 50)
	menu_btn.add_theme_font_size_override("font_size", 17)
	UITheme.apply_secondary_button(menu_btn)
	menu_btn.pressed.connect(func(): menu_requested.emit())
	v.add_child(menu_btn)

	var hint := Label.new()
	hint.text = "TIP: Press R to retry instantly"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", UITheme.TEXT_DIM)
	v.add_child(hint)

func show_failure(progress_ratio: float) -> void:
	var pct := clampi(int(round(progress_ratio * 100.0)), 0, 99)
	_title_lbl.text = MESSAGES[randi() % MESSAGES.size()] if pct < 75 else "ALMOST THERE!"
	_progress_lbl.text = "PROGRESS  %d%%" % pct
	show()
	await get_tree().process_frame
	var max_w := _bar_track.size.x - 4.0
	_bar_fill.size.x = 0.0
	var b_tw := create_tween()
	b_tw.tween_property(_bar_fill, "size:x", max_w * clampf(progress_ratio, 0.04, 0.99), 0.35).set_ease(Tween.EASE_OUT)

	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.88, 0.88)
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_card, "scale", Vector2.ONE, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_card, "modulate:a", 1.0, 0.16)

class_name ConfettiBurst
extends Control

## Playful lightweight confetti celebration for Level Complete & Level-Up moments!

const PALETTE := [
	Color("#FFD93D"), Color("#FF5FA2"), Color("#22D96B"),
	Color("#2FB8FF"), Color("#A66CFF"), Color("#FFFFFF"), Color("#FF8C42"),
]

var _pieces: Array[Dictionary] = []
var _active: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func trigger(count: int = 56) -> void:
	if bool(SaveManager.data.get("reduced_motion", false)):
		return
	_pieces.clear()
	var w := size.x if size.x > 10.0 else 540.0
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for _i in range(count):
		var col: Color = PALETTE[rng.randi_range(0, PALETTE.size() - 1)]
		_pieces.append({
			"pos": Vector2(w * rng.randf_range(0.18, 0.82), rng.randf_range(120.0, 220.0)),
			"vel": Vector2(rng.randf_range(-190.0, 190.0), rng.randf_range(-340.0, -90.0)),
			"rot": rng.randf_range(0.0, TAU),
			"spin": rng.randf_range(-7.0, 7.0),
			"w": rng.randf_range(7.0, 13.0),
			"h": rng.randf_range(5.0, 9.0),
			"col": col,
			"life": rng.randf_range(2.2, 3.6),
			"age": 0.0,
		})
	_active = true
	queue_redraw()

func stop_burst() -> void:
	_active = false
	_pieces.clear()
	queue_redraw()

func _process(delta: float) -> void:
	if not _active:
		return
	var i := _pieces.size() - 1
	while i >= 0:
		var p: Dictionary = _pieces[i]
		p["age"] = float(p["age"]) + delta
		if float(p["age"]) >= float(p["life"]):
			_pieces.remove_at(i)
		else:
			var vel: Vector2 = p["vel"]
			vel.y += 420.0 * delta
			vel.x *= (1.0 - minf(delta * 1.1, 0.3))
			p["vel"] = vel
			p["pos"] = (p["pos"] as Vector2) + vel * delta
			p["rot"] = float(p["rot"]) + float(p["spin"]) * delta
		i -= 1
	if _pieces.is_empty():
		_active = false
	queue_redraw()

func _draw() -> void:
	if _pieces.is_empty():
		return
	for p in _pieces:
		var ratio := float(p["age"]) / float(p["life"])
		var alpha := clampf(1.0 - maxf(0.0, ratio - 0.65) / 0.35, 0.0, 1.0)
		var c: Color = p["col"]
		var pos: Vector2 = p["pos"]
		var rot: float = p["rot"]
		var pw: float = p["w"]
		var ph: float = p["h"]
		draw_set_transform(pos, rot, Vector2.ONE)
		draw_rect(Rect2(-pw * 0.5, -ph * 0.5, pw, ph), Color(c.r, c.g, c.b, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

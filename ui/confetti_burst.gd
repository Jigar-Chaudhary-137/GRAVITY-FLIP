class_name ConfettiBurst
extends Control

## Playful lightweight victory celebration renderer for Level Complete & Daily Adventures.
## Supports all 5 Coin Shop Victory Celebrations:
##   default, confetti, dance, fireworks, golden, special.

const PALETTE := [
	Color("#FFD93D"), Color("#FF5FA2"), Color("#22D96B"),
	Color("#2FB8FF"), Color("#A66CFF"), Color("#FFFFFF"), Color("#FF8C42"),
]
const GOLD_PALETTE := [
	Color("#FFD166"), Color("#FFF7D6"), Color("#F59E0B"), Color("#FDE68A"), Color("#FFFFFF"),
]

var _pieces: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _active: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func trigger(count: int = 56, style_override: String = "") -> void:
	if bool(SaveManager.data.get("reduced_motion", false)):
		return
	var style := style_override
	if style.is_empty() and SaveManager != null and CosmeticCatalog != null:
		var it := CosmeticCatalog.get_item(SaveManager.get_equipped_cosmetic("victory"))
		style = str(it.get("style", "default"))
	if style.is_empty():
		style = "default"

	_pieces.clear()
	_rings.clear()
	var w := size.x if size.x > 10.0 else 540.0
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	var use_gold := style in ["golden", "special"]
	var total := count + (36 if style in ["confetti", "special"] else 0)
	for _i in range(total):
		var pal := GOLD_PALETTE if use_gold else PALETTE
		var col: Color = pal[rng.randi_range(0, pal.size() - 1)]
		_pieces.append({
			"pos": Vector2(w * rng.randf_range(0.12, 0.88), rng.randf_range(100.0, 240.0)),
			"vel": Vector2(rng.randf_range(-210.0, 210.0), rng.randf_range(-360.0, -80.0)),
			"rot": rng.randf_range(0.0, TAU),
			"spin": rng.randf_range(-7.5, 7.5),
			"w": rng.randf_range(7.0, 14.0),
			"h": rng.randf_range(5.0, 10.0),
			"col": col,
			"life": rng.randf_range(2.2, 3.8),
			"age": 0.0,
		})

	if style in ["fireworks", "special"]:
		for b in range(4):
			var bc := Vector2(w * rng.randf_range(0.18, 0.82), rng.randf_range(160.0, 420.0))
			var col: Color = PALETTE[rng.randi_range(0, PALETTE.size() - 1)]
			_rings.append({"pos": bc, "col": col, "age": -float(b) * 0.28, "life": 0.95})

	_active = true
	queue_redraw()

func stop_burst() -> void:
	_active = false
	_pieces.clear()
	_rings.clear()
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
	var j := _rings.size() - 1
	while j >= 0:
		var r: Dictionary = _rings[j]
		r["age"] = float(r["age"]) + delta
		if float(r["age"]) >= float(r["life"]):
			_rings.remove_at(j)
		j -= 1
	if _pieces.is_empty() and _rings.is_empty():
		_active = false
	queue_redraw()

func _draw() -> void:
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

	for r in _rings:
		var age := float(r["age"])
		if age < 0.0:
			continue
		var t := age / maxf(0.01, float(r["life"]))
		var col: Color = r["col"]
		var pos: Vector2 = r["pos"]
		var rad := lerpf(10.0, 92.0, t)
		for k in range(10):
			var a := float(k) * (TAU / 10.0)
			var p_end := pos + Vector2(cos(a), sin(a)) * rad
			var p_mid := pos + Vector2(cos(a), sin(a)) * (rad * 0.58)
			draw_line(p_mid, p_end, Color(col.r, col.g, col.b, (1.0 - t) * 0.92), 3.0, true)
			draw_circle(p_end, 3.2 * (1.0 - t), Color(1, 1, 1, (1.0 - t)))

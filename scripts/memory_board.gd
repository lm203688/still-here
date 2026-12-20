extends Control

# Circular memory-anchor board for Echoes: Still Here.
# Draws all everyday objects, their labels, the thread and the tappable regions.
# Input is handled by nearest-node tap so it works identically for touch and mouse.

signal object_tapped(object_id: String, result: Dictionary)

const FONT_REG = preload("res://assets/fonts/Lato-Regular.ttf")
const FONT_BOLD = preload("res://assets/fonts/Lato-Bold.ttf")
const FONT_SEMI = preload("res://assets/fonts/Lato-Semibold.ttf")

var puzzle = null
var level: Dictionary = {}
var high_contrast: bool = false
var reduce_motion: bool = false
var accent: Color = Color("#C9858D")

var _nodes: Array = []
var _u: float = 1.0
var _node_r: float = 24.0
var _ring_r: float = 110.0
var _center: Vector2 = Vector2.ZERO
var _wrong_id: String = ""
var _wrong_t: float = 0.0
var _correct_id: String = ""
var _correct_t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	resized.connect(_on_resized)


func setup(level_data: Dictionary, puzzle_state, hc: bool, rm: bool, chapter_accent: Color) -> void:
	level = level_data
	puzzle = puzzle_state
	high_contrast = hc
	reduce_motion = rm
	accent = Color("#FFE14D") if hc else chapter_accent
	_wrong_id = ""
	_correct_id = ""
	_wrong_t = 0.0
	_correct_t = 0.0
	_layout()
	queue_redraw()


func _on_resized() -> void:
	_layout()
	queue_redraw()


func _layout() -> void:
	_nodes = []
	if level.is_empty() or size.x < 10.0 or size.y < 10.0:
		return
	_u = min(size.x / 340.0, size.y / 340.0)
	_center = Vector2(size.x * 0.5, size.y * 0.5 - 2.0 * _u)
	var ids: Array = level.get("objects", [])
	var n: int = ids.size()
	if n <= 0:
		return
	_node_r = (23.0 if n <= 6 else 21.0) * _u
	_ring_r = min(size.x * 0.5 - 43.0 * _u, size.y * 0.5 - 46.0 * _u)
	_ring_r = maxf(_ring_r, 72.0 * _u)
	var start: float = -PI * 0.5 + 0.10
	for i in range(n):
		var ang: float = start + float(i) * TAU / float(n)
		var pos := _center + Vector2(cos(ang) * _ring_r, sin(ang) * _ring_r * 0.94)
		_nodes.append({
			"id": str(ids[i]),
			"center": pos,
			"hit_r": _node_r + 12.0 * _u,
		})


func node_center(object_id: String) -> Vector2:
	for nd in _nodes:
		if str(nd["id"]) == object_id:
			return nd["center"]
	return _center


func _gui_input(event: InputEvent) -> void:
	var pos := Vector2.ZERO
	var pressed: bool = false
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			pos = mb.position
			pressed = true
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			pos = st.position
			pressed = true
	if not pressed:
		return
	var hit: String = _node_at(pos)
	if hit != "":
		tap_object(hit)
		accept_event()


func _node_at(pos: Vector2) -> String:
	var best: String = ""
	var best_d: float = 999999.0
	for nd in _nodes:
		var d: float = pos.distance_to(nd["center"])
		if d <= float(nd["hit_r"]) and d < best_d:
			best_d = d
			best = str(nd["id"])
	return best


func tap_object(object_id: String) -> Dictionary:
	if puzzle == null or puzzle.mode != "playing":
		return {"result": "ignored"}
	var res: Dictionary = puzzle.tap(object_id)
	var r: String = str(res.get("result", "ignored"))
	if r == "wrong":
		_wrong_id = object_id
		_wrong_t = 0.45 if not reduce_motion else 0.17
	elif r == "correct" or r == "solved":
		_correct_id = object_id
		_correct_t = 0.36 if not reduce_motion else 0.12
		_wrong_id = ""
		_wrong_t = 0.0
	queue_redraw()
	object_tapped.emit(object_id, res)
	return res


func _process(delta: float) -> void:
	if _wrong_t > 0.0 or _correct_t > 0.0:
		_wrong_t = maxf(0.0, _wrong_t - delta)
		_correct_t = maxf(0.0, _correct_t - delta)
		if _wrong_t <= 0.0:
			_wrong_id = ""
		if _correct_t <= 0.0:
			_correct_id = ""
		queue_redraw()


func _draw() -> void:
	if _nodes.is_empty() or puzzle == null:
		return
	var u: float = _u
	var table_r: float = _ring_r + _node_r + 10.0 * u
	var table_col := Color("#0B0B0B") if high_contrast else Color("#F3ECE2")
	var ring_col := Color("#333333") if high_contrast else Color("#E7DBcf")
	var ink_col := Color("#FFFFFF") if high_contrast else Color("#3A3335")
	var muted_col := Color("#D9D9D9") if high_contrast else Color("#8C7D7A")
	var accent_c: Color = accent if not high_contrast else Color("#FFE14D")

	# Table shadow and body.
	draw_circle(_center + Vector2(0, 3.0 * u), table_r, Color(0.28, 0.22, 0.2, 0.10 if not high_contrast else 0.0))
	draw_circle(_center, table_r, table_col)
	draw_arc(_center, table_r, 0.0, TAU, 72, accent_c, 1.4 * u, true)
	draw_arc(_center, table_r - 7.0 * u, 0.0, TAU, 72, ring_col, 1.0 * u, true)
	if not high_contrast:
		for i in range(12):
			var a: float = float(i) * TAU / 12.0 + 0.26
			var p: Vector2 = _center + Vector2(cos(a), sin(a)) * (table_r - 15.0 * u)
			var c: Color = accent.darkened(0.05)
			draw_circle(p, 1.5 * u, Color(c, 0.45))

	# Thread from the central hub through every placed anchor.
	var placed: Array = puzzle.placed
	var pts := PackedVector2Array()
	pts.append(_center)
	for oid in placed:
		pts.append(node_center(str(oid)))
	if pts.size() >= 2:
		draw_polyline(pts, Color(0.25, 0.2, 0.2, 0.12), 5.4 * u, true)
		draw_polyline(pts, accent_c if not high_contrast else Color("#FFE14D"), 2.5 * u, true)

	# Central hub text.
	var hub_r: float = 34.0 * u
	if placed.size() >= puzzle.total_anchors() and puzzle.total_anchors() > 0:
		hub_r = 37.0 * u
	draw_circle(_center + Vector2(0, 2.0 * u), hub_r, Color(0.25, 0.2, 0.2, 0.08))
	draw_circle(_center, hub_r, Color("#131313") if high_contrast else Color("#FFFDF8"))
	draw_arc(_center, hub_r, 0.0, TAU, 48, Color("#FFE14D") if high_contrast else accent_c, 1.4 * u, true)
	var solved: bool = puzzle.mode == "solved"
	var top_txt: String = "HELD" if solved else "%d / %d" % [placed.size(), puzzle.total_anchors()]
	var sub_txt: String = "complete" if solved else "anchors"
	draw_string(FONT_BOLD, _center + Vector2(-hub_r, -1.0 * u), top_txt, HORIZONTAL_ALIGNMENT_CENTER, hub_r * 2.0, int(11.0 * u), ink_col)
	draw_string(FONT_SEMI, _center + Vector2(-hub_r, 12.0 * u), sub_txt, HORIZONTAL_ALIGNMENT_CENTER, hub_r * 2.0, int(7.5 * u), muted_col)

	# Object nodes.
	for nd in _nodes:
		var oid: String = str(nd["id"])
		var c: Vector2 = nd["center"]
		var info: Dictionary = _object_info(oid)
		var is_placed: bool = puzzle.is_placed(oid)
		var off := Vector2.ZERO
		if oid == _wrong_id and _wrong_t > 0.0 and not reduce_motion:
			off.x = sin((0.45 - _wrong_t) * 72.0) * 3.2 * u * (_wrong_t / 0.45)
		var pos: Vector2 = c + off
		var r: float = _node_r
		draw_circle(pos + Vector2(0, 2.0 * u), r + 1.0 * u, Color(0.25, 0.2, 0.2, 0.10 if not high_contrast else 0.0))
		var fill_col: Color = Color("#111111") if high_contrast else (Color("#F8E8E3") if is_placed else Color("#FFFDF8"))
		var border_col: Color = Color("#FFE14D") if high_contrast else (accent_c if is_placed else Color("#DACDC0"))
		draw_circle(pos, r, fill_col)
		draw_arc(pos, r, 0.0, TAU, 36, border_col, (2.7 if is_placed else 1.4) * u, true)

		if oid == _wrong_id and _wrong_t > 0.0:
			var wa: float = clampf(_wrong_t / 0.45, 0.0, 1.0)
			draw_arc(pos, r + 5.0 * u, 0.0, TAU, 32, Color("#C9858D") if not high_contrast else Color("#FF7B8A"), 2.0 * u + 1.0 * u * wa, true)
		if oid == _correct_id and _correct_t > 0.0 and not reduce_motion:
			var ct: float = _correct_t / 0.36
			draw_arc(pos, r + (4.0 + 5.0 * (1.0 - ct)) * u, 0.0, TAU, 32, Color(accent_c, ct * 0.75), 1.8 * u, true)

		var icon_col: Color = Color("#FFFFFF") if high_contrast else Color(str(info["color"]))
		_draw_icon(str(info["kind"]), pos, r * 0.56, icon_col, ink_col, border_col)
		if is_placed:
			var bp: Vector2 = pos + Vector2(r * 0.70, -r * 0.70)
			draw_circle(bp, 7.0 * u, Color("#FFE14D") if high_contrast else accent_c)
			draw_polyline(PackedVector2Array([bp + Vector2(-3.2 * u, 0.0), bp + Vector2(-0.8 * u, 2.6 * u), bp + Vector2(3.5 * u, -2.8 * u)]), Color("#1A1A1A") if high_contrast else Color("#FFFDF8"), 1.8 * u, true)

		var label: String = str(info["name"])
		var label_col: Color = ink_col if (is_placed or high_contrast) else Color("#5A4E4D")
		draw_string(FONT_SEMI, Vector2(pos.x - 44.0 * u, pos.y + r + 13.0 * u), label, HORIZONTAL_ALIGNMENT_CENTER, 88.0 * u, int(8.6 * u), label_col)


func _object_info(oid: String) -> Dictionary:
	# Small local lookup matching Data.OBJECTS without requiring a hard cyclic preload.
	match oid:
		"cup": return {"name": "cup", "kind": "cup", "color": "#C9858D"}
		"kettle": return {"name": "kettle", "kind": "kettle", "color": "#8FA98F"}
		"spoon": return {"name": "spoon", "kind": "spoon", "color": "#B58B6A"}
		"pills": return {"name": "pills", "kind": "pills", "color": "#7FA6A0"}
		"napkin": return {"name": "napkin", "kind": "napkin", "color": "#D8B26E"}
		"window": return {"name": "window", "kind": "window", "color": "#7B9CB3"}
		"shoes": return {"name": "shoes", "kind": "shoe", "color": "#9B6B5A"}
		"coat": return {"name": "coat", "kind": "coat", "color": "#7E8E74"}
		"key": return {"name": "key", "kind": "key", "color": "#C09A4E"}
		"umbrella": return {"name": "umbrella", "kind": "umbrella", "color": "#718C9E"}
		"mirror": return {"name": "mirror", "kind": "mirror", "color": "#A9949A"}
		"lamp": return {"name": "lamp", "kind": "lamp", "color": "#D5A45C"}
		"bowl": return {"name": "bowl", "kind": "bowl", "color": "#7E93A8"}
		"chopsticks": return {"name": "chopsticks", "kind": "chopsticks", "color": "#A87B57"}
		"teapot": return {"name": "teapot", "kind": "teapot", "color": "#889E86"}
		"towel": return {"name": "towel", "kind": "towel", "color": "#C7A1A0"}
		"jar": return {"name": "jar", "kind": "jar", "color": "#C7A764"}
		"timer": return {"name": "timer", "kind": "timer", "color": "#B8876B"}
		"slippers": return {"name": "slippers", "kind": "slipper", "color": "#B58B8B"}
		"bag": return {"name": "bag", "kind": "bag", "color": "#927A62"}
		"letter": return {"name": "letter", "kind": "letter", "color": "#C9A66B"}
		"stamp": return {"name": "stamp", "kind": "stamp", "color": "#83A0A6"}
		"bell": return {"name": "bell", "kind": "bell", "color": "#C19655"}
		"mat": return {"name": "mat", "kind": "mat", "color": "#A58F73"}
		"radio": return {"name": "radio", "kind": "radio", "color": "#7A8C84"}
		"shawl": return {"name": "shawl", "kind": "shawl", "color": "#B5838F"}
		"photo": return {"name": "photo", "kind": "photo", "color": "#9A8A73"}
		"clock": return {"name": "clock", "kind": "clock", "color": "#8D8377"}
		"rose": return {"name": "rose", "kind": "rose", "color": "#C9858D"}
		"curtain": return {"name": "curtain", "kind": "curtain", "color": "#8CA09A"}
		"candle": return {"name": "candle", "kind": "candle", "color": "#D4A95F"}
		"book": return {"name": "book", "kind": "book", "color": "#8B7D6B"}
	return {"name": oid, "kind": "cup", "color": "#8FA98F"}


# ---------------------------------------------------------------------------
# Vector object icons (drawn in local coordinates around c with half-size s)
# ---------------------------------------------------------------------------

func _draw_icon(kind: String, c: Vector2, s: float, col: Color, ink: Color, accent: Color) -> void:
	var w: float = maxf(1.15, s * 0.14)
	var light: Color = Color(1, 1, 1, 0.72)
	var dark: Color = col.darkened(0.28)
	match kind:
		"cup":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.62 * s, -0.35 * s), c + Vector2(0.62 * s, -0.35 * s), c + Vector2(0.45 * s, 0.65 * s), c + Vector2(-0.45 * s, 0.65 * s)]), col)
			draw_arc(c + Vector2(0.57 * s, 0.05 * s), 0.30 * s, -1.35, 1.35, 12, col, w, true)
			draw_line(c + Vector2(-0.72 * s, -0.36 * s), c + Vector2(0.72 * s, -0.36 * s), ink, w, true)
			draw_line(c + Vector2(-0.25 * s, -0.62 * s), c + Vector2(-0.18 * s, -0.82 * s), ink, w, true)
			draw_line(c + Vector2(0.21 * s, -0.62 * s), c + Vector2(0.28 * s, -0.82 * s), ink, w, true)
		"kettle":
			draw_circle(c + Vector2(0.0, 0.14 * s), 0.58 * s, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.48 * s, -0.06 * s), c + Vector2(0.94 * s, -0.48 * s), c + Vector2(0.57 * s, 0.22 * s)]), col)
			draw_arc(c + Vector2(0.0, 0.10 * s), 0.43 * s, PI * 1.05, PI * 1.95, 14, ink, w, true)
			draw_circle(c + Vector2(0.0, -0.47 * s), 0.10 * s, ink)
			draw_arc(c + Vector2(-0.18 * s, -0.05 * s), 0.24 * s, 3.5, 5.0, 8, light, w, true)
		"spoon":
			draw_circle(c + Vector2(-0.30 * s, -0.35 * s), 0.34 * s, col)
			draw_circle(c + Vector2(-0.38 * s, -0.45 * s), 0.10 * s, light)
			draw_line(c + Vector2(-0.08 * s, -0.05 * s), c + Vector2(0.55 * s, 0.78 * s), col, w * 1.45, true)
		"pills":
			var d := Vector2(0.64, -0.42).normalized() * s
			var n := Vector2(-d.y, d.x)
			var p1: Vector2 = c - d
			var p2: Vector2 = c + d
			draw_colored_polygon(PackedVector2Array([p1 + n * 0.34, c + n * 0.34, c - n * 0.34, p1 - n * 0.34]), col)
			draw_colored_polygon(PackedVector2Array([c + n * 0.34, p2 + n * 0.34, p2 - n * 0.34, c - n * 0.34]), col.lightened(0.25))
			draw_line(p1, p2, ink, w, true)
			draw_line(c - n * 0.34, c + n * 0.34, ink, w, true)
		"napkin":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.66 * s, -0.55 * s), c + Vector2(0.55 * s, -0.55 * s), c + Vector2(0.72 * s, 0.60 * s), c + Vector2(-0.72 * s, 0.60 * s)]), col)
			draw_polyline(PackedVector2Array([c + Vector2(-0.66 * s, -0.55 * s), c + Vector2(0.0, 0.05 * s), c + Vector2(0.55 * s, -0.55 * s)]), ink, w, true)
			draw_line(c + Vector2(-0.43 * s, 0.32 * s), c + Vector2(0.43 * s, 0.32 * s), light, w, true)
			draw_line(c + Vector2(-0.49 * s, 0.47 * s), c + Vector2(0.49 * s, 0.47 * s), light, w, true)
		"window":
			draw_rect(Rect2(c + Vector2(-0.55 * s, -0.62 * s), Vector2(1.10 * s, 1.18 * s)), col)
			draw_rect(Rect2(c + Vector2(-0.55 * s, -0.62 * s), Vector2(1.10 * s, 1.18 * s)), ink, false, w)
			draw_line(c + Vector2(0.0, -0.62 * s), c + Vector2(0.0, 0.56 * s), ink, w, true)
			draw_line(c + Vector2(-0.55 * s, -0.03 * s), c + Vector2(0.55 * s, -0.03 * s), ink, w, true)
			draw_circle(c + Vector2(0.27 * s, -0.33 * s), 0.10 * s, light)
		"shoe":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.62 * s, 0.42 * s), c + Vector2(-0.42 * s, -0.25 * s), c + Vector2(0.03 * s, 0.04 * s), c + Vector2(0.35 * s, 0.12 * s), c + Vector2(0.72 * s, 0.34 * s), c + Vector2(0.65 * s, 0.52 * s), c + Vector2(-0.56 * s, 0.52 * s)]), col)
			draw_line(c + Vector2(-0.58 * s, 0.50 * s), c + Vector2(0.68 * s, 0.50 * s), ink, w * 1.2, true)
			draw_line(c + Vector2(-0.30 * s, -0.05 * s), c + Vector2(-0.06 * s, 0.12 * s), light, w, true)
		"coat":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.56 * s, -0.50 * s), c + Vector2(-0.20 * s, -0.66 * s), c + Vector2(0.0, -0.35 * s), c + Vector2(0.20 * s, -0.66 * s), c + Vector2(0.56 * s, -0.50 * s), c + Vector2(0.42 * s, 0.68 * s), c + Vector2(-0.42 * s, 0.68 * s)]), col)
			draw_line(c + Vector2(0.0, -0.35 * s), c + Vector2(0.0, 0.66 * s), ink, w, true)
			draw_circle(c + Vector2(0.13 * s, -0.05 * s), 0.06 * s, ink)
			draw_circle(c + Vector2(0.13 * s, 0.24 * s), 0.06 * s, ink)
		"key":
			draw_arc(c + Vector2(-0.38 * s, 0.0), 0.30 * s, 0.0, TAU, 20, col, w * 1.7, true)
			draw_line(c + Vector2(-0.08 * s, 0.0), c + Vector2(0.72 * s, 0.0), col, w * 1.6, true)
			draw_line(c + Vector2(0.42 * s, 0.0), c + Vector2(0.42 * s, 0.30 * s), col, w * 1.4, true)
			draw_line(c + Vector2(0.64 * s, 0.0), c + Vector2(0.64 * s, 0.38 * s), col, w * 1.4, true)
		"umbrella":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.72 * s, 0.05 * s), c + Vector2(-0.40 * s, -0.52 * s), c + Vector2(0.0, -0.74 * s), c + Vector2(0.40 * s, -0.52 * s), c + Vector2(0.72 * s, 0.05 * s), c + Vector2(0.36 * s, -0.05 * s), c + Vector2(0.0, 0.05 * s), c + Vector2(-0.36 * s, -0.05 * s)]), col)
			draw_line(c + Vector2(0.0, 0.02 * s), c + Vector2(0.0, 0.64 * s), ink, w, true)
			draw_arc(c + Vector2(-0.16 * s, 0.64 * s), 0.16 * s, 0.0, PI, 8, ink, w, true)
			draw_line(c + Vector2(-0.48 * s, 0.03 * s), c + Vector2(0.0, -0.53 * s), light, w, true)
			draw_line(c + Vector2(0.48 * s, 0.03 * s), c + Vector2(0.0, -0.53 * s), light, w, true)
		"mirror":
			_draw_ellipse(c + Vector2(0.0, -0.10 * s), 0.42 * s, 0.62 * s, col)
			_draw_ellipse(c + Vector2(0.0, -0.10 * s), 0.31 * s, 0.50 * s, Color(col.lightened(0.42)))
			draw_arc(c + Vector2(-0.07 * s, -0.20 * s), 0.22 * s, 2.2, 3.7, 8, light, w, true)
			draw_line(c + Vector2(0.0, 0.52 * s), c + Vector2(0.0, 0.80 * s), ink, w, true)
			draw_line(c + Vector2(-0.28 * s, 0.80 * s), c + Vector2(0.28 * s, 0.80 * s), ink, w, true)
		"lamp":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.38 * s, -0.58 * s), c + Vector2(0.38 * s, -0.58 * s), c + Vector2(0.64 * s, 0.04 * s), c + Vector2(-0.64 * s, 0.04 * s)]), col)
			draw_line(c + Vector2(0.0, 0.04 * s), c + Vector2(0.0, 0.66 * s), ink, w * 1.3, true)
			draw_line(c + Vector2(-0.38 * s, 0.68 * s), c + Vector2(0.38 * s, 0.68 * s), ink, w * 1.4, true)
			draw_line(c + Vector2(-0.50 * s, -0.28 * s), c + Vector2(-0.72 * s, -0.40 * s), col, w * 1.2, true)
			draw_line(c + Vector2(0.50 * s, -0.28 * s), c + Vector2(0.72 * s, -0.40 * s), col, w * 1.2, true)
		"bowl":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.68 * s, 0.02 * s), c + Vector2(0.68 * s, 0.02 * s), c + Vector2(0.42 * s, 0.60 * s), c + Vector2(-0.42 * s, 0.60 * s)]), col)
			draw_line(c + Vector2(-0.74 * s, 0.02 * s), c + Vector2(0.74 * s, 0.02 * s), ink, w * 1.2, true)
			draw_line(c + Vector2(-0.22 * s, -0.34 * s), c + Vector2(-0.30 * s, -0.68 * s), col, w, true)
			draw_line(c + Vector2(0.22 * s, -0.34 * s), c + Vector2(0.15 * s, -0.68 * s), col, w, true)
		"chopsticks":
			draw_line(c + Vector2(-0.55 * s, 0.68 * s), c + Vector2(0.30 * s, -0.72 * s), col, w * 1.5, true)
			draw_line(c + Vector2(-0.22 * s, 0.70 * s), c + Vector2(0.56 * s, -0.68 * s), col, w * 1.5, true)
			draw_circle(c + Vector2(-0.34 * s, 0.60 * s), 0.08 * s, ink)
			draw_circle(c + Vector2(0.46 * s, -0.59 * s), 0.06 * s, ink)
		"teapot":
			_draw_ellipse(c + Vector2(0.0, 0.12 * s), 0.55 * s, 0.46 * s, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.44 * s, 0.02 * s), c + Vector2(0.88 * s, -0.24 * s), c + Vector2(0.52 * s, 0.22 * s)]), col)
			draw_arc(c + Vector2(-0.52 * s, 0.14 * s), 0.30 * s, -1.3, 1.3, 10, ink, w, true)
			draw_line(c + Vector2(-0.28 * s, -0.34 * s), c + Vector2(0.28 * s, -0.34 * s), ink, w * 1.2, true)
			draw_circle(c + Vector2(0.0, -0.44 * s), 0.09 * s, ink)
		"towel":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.64 * s, -0.46 * s), c + Vector2(0.56 * s, -0.52 * s), c + Vector2(0.66 * s, 0.54 * s), c + Vector2(-0.56 * s, 0.60 * s)]), col)
			draw_line(c + Vector2(-0.52 * s, 0.22 * s), c + Vector2(0.60 * s, 0.18 * s), light, w * 1.3, true)
			draw_line(c + Vector2(-0.55 * s, 0.40 * s), c + Vector2(0.61 * s, 0.36 * s), light, w, true)
			draw_line(c + Vector2(-0.64 * s, -0.46 * s), c + Vector2(-0.56 * s, 0.60 * s), ink, w, true)
		"jar":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.40 * s, -0.42 * s), c + Vector2(0.40 * s, -0.42 * s), c + Vector2(0.58 * s, 0.62 * s), c + Vector2(-0.58 * s, 0.62 * s)]), col)
			draw_rect(Rect2(c + Vector2(-0.46 * s, -0.68 * s), Vector2(0.92 * s, 0.22 * s)), ink)
			draw_rect(Rect2(c + Vector2(-0.32 * s, -0.08 * s), Vector2(0.64 * s, 0.40 * s)), light)
			draw_line(c + Vector2(-0.20 * s, 0.10 * s), c + Vector2(0.20 * s, 0.10 * s), dark, w, true)
		"timer":
			draw_arc(c + Vector2(0.0, 0.10 * s), 0.54 * s, 0.0, TAU, 28, col, w * 1.9, true)
			draw_circle(c + Vector2(0.0, 0.10 * s), 0.46 * s, Color(1, 1, 1, 0.35))
			draw_line(c + Vector2(0.0, 0.10 * s), c + Vector2(0.0, -0.26 * s), ink, w * 1.4, true)
			draw_line(c + Vector2(0.0, 0.10 * s), c + Vector2(0.26 * s, 0.24 * s), ink, w * 1.2, true)
			draw_line(c + Vector2(-0.18 * s, -0.60 * s), c + Vector2(0.18 * s, -0.60 * s), ink, w * 1.3, true)
			draw_circle(c + Vector2(0.0, 0.10 * s), 0.06 * s, ink)
		"slipper":
			_draw_ellipse(c + Vector2(0.0, 0.18 * s), 0.62 * s, 0.32 * s, col, -0.18)
			draw_arc(c + Vector2(-0.04 * s, 0.05 * s), 0.34 * s, PI * 1.08, PI * 1.92, 12, ink, w * 1.2, true)
			draw_line(c + Vector2(-0.48 * s, 0.34 * s), c + Vector2(0.48 * s, 0.34 * s), light, w, true)
		"bag":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.50 * s, -0.22 * s), c + Vector2(0.50 * s, -0.22 * s), c + Vector2(0.64 * s, 0.62 * s), c + Vector2(-0.64 * s, 0.62 * s)]), col)
			draw_arc(c + Vector2(0.0, -0.22 * s), 0.35 * s, PI, TAU, 12, ink, w * 1.3, true)
			draw_line(c + Vector2(-0.48 * s, 0.22 * s), c + Vector2(0.48 * s, 0.22 * s), light, w, true)
		"letter":
			draw_rect(Rect2(c + Vector2(-0.62 * s, -0.42 * s), Vector2(1.24 * s, 0.84 * s)), col)
			draw_rect(Rect2(c + Vector2(-0.62 * s, -0.42 * s), Vector2(1.24 * s, 0.84 * s)), ink, false, w)
			draw_polyline(PackedVector2Array([c + Vector2(-0.62 * s, -0.42 * s), c + Vector2(0.0, 0.06 * s), c + Vector2(0.62 * s, -0.42 * s)]), ink, w, true)
			draw_line(c + Vector2(-0.30 * s, 0.42 * s), c + Vector2(0.30 * s, 0.42 * s), light, w, true)
		"stamp":
			draw_rect(Rect2(c + Vector2(-0.50 * s, -0.56 * s), Vector2(1.0 * s, 1.12 * s)), col)
			draw_rect(Rect2(c + Vector2(-0.50 * s, -0.56 * s), Vector2(1.0 * s, 1.12 * s)), ink, false, w)
			draw_arc(c + Vector2(0.0, 0.0), 0.28 * s, 0.0, TAU, 18, ink, w, true)
			draw_circle(c + Vector2(0.0, 0.0), 0.10 * s, light)
		"bell":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.28 * s, -0.46 * s), c + Vector2(0.0, -0.62 * s), c + Vector2(0.28 * s, -0.46 * s), c + Vector2(0.46 * s, 0.26 * s), c + Vector2(0.62 * s, 0.44 * s), c + Vector2(-0.62 * s, 0.44 * s), c + Vector2(-0.46 * s, 0.26 * s)]), col)
			draw_circle(c + Vector2(0.0, 0.58 * s), 0.12 * s, ink)
			draw_circle(c + Vector2(0.0, -0.68 * s), 0.08 * s, ink)
			draw_line(c + Vector2(-0.20 * s, -0.22 * s), c + Vector2(-0.26 * s, 0.20 * s), light, w, true)
		"mat":
			draw_rect(Rect2(c + Vector2(-0.68 * s, -0.40 * s), Vector2(1.36 * s, 0.80 * s)), col)
			draw_rect(Rect2(c + Vector2(-0.68 * s, -0.40 * s), Vector2(1.36 * s, 0.80 * s)), ink, false, w)
			for i in range(3):
				var yy: float = (-0.16 + float(i) * 0.20) * s
				draw_line(c + Vector2(-0.52 * s, yy), c + Vector2(0.52 * s, yy), light, w, true)
		"radio":
			draw_rect(Rect2(c + Vector2(-0.62 * s, -0.28 * s), Vector2(1.24 * s, 0.80 * s)), col)
			draw_rect(Rect2(c + Vector2(-0.62 * s, -0.28 * s), Vector2(1.24 * s, 0.80 * s)), ink, false, w)
			draw_circle(c + Vector2(-0.20 * s, 0.12 * s), 0.25 * s, ink)
			draw_circle(c + Vector2(-0.20 * s, 0.12 * s), 0.11 * s, light)
			draw_line(c + Vector2(0.16 * s, -0.05 * s), c + Vector2(0.48 * s, -0.05 * s), ink, w * 1.2, true)
			draw_line(c + Vector2(0.16 * s, 0.14 * s), c + Vector2(0.48 * s, 0.14 * s), ink, w * 1.2, true)
			draw_line(c + Vector2(0.16 * s, 0.33 * s), c + Vector2(0.48 * s, 0.33 * s), ink, w * 1.2, true)
			draw_line(c + Vector2(0.44 * s, -0.28 * s), c + Vector2(0.66 * s, -0.70 * s), ink, w, true)
		"shawl":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.68 * s, -0.20 * s), c + Vector2(0.0, -0.60 * s), c + Vector2(0.68 * s, -0.20 * s), c + Vector2(0.48 * s, 0.56 * s), c + Vector2(0.0, 0.30 * s), c + Vector2(-0.48 * s, 0.56 * s)]), col)
			draw_polyline(PackedVector2Array([c + Vector2(-0.42 * s, 0.35 * s), c + Vector2(-0.50 * s, 0.68 * s)]), ink, w, true)
			draw_polyline(PackedVector2Array([c + Vector2(0.0, 0.20 * s), c + Vector2(0.0, 0.62 * s)]), ink, w, true)
			draw_polyline(PackedVector2Array([c + Vector2(0.42 * s, 0.35 * s), c + Vector2(0.50 * s, 0.68 * s)]), ink, w, true)
			draw_arc(c + Vector2(0.0, -0.10 * s), 0.30 * s, 3.4, 6.0, 8, light, w, true)
		"photo":
			draw_rect(Rect2(c + Vector2(-0.58 * s, -0.52 * s), Vector2(1.16 * s, 1.04 * s)), col)
			draw_rect(Rect2(c + Vector2(-0.45 * s, -0.39 * s), Vector2(0.90 * s, 0.78 * s)), Color("#E8E0D2"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.38 * s, 0.32 * s), c + Vector2(-0.08 * s, -0.06 * s), c + Vector2(0.18 * s, 0.22 * s), c + Vector2(0.38 * s, 0.02 * s), c + Vector2(0.40 * s, 0.34 * s), c + Vector2(-0.38 * s, 0.34 * s)]), Color("#8FA98F"))
			draw_circle(c + Vector2(0.23 * s, -0.20 * s), 0.09 * s, Color("#D5A24F"))
			draw_rect(Rect2(c + Vector2(-0.58 * s, -0.52 * s), Vector2(1.16 * s, 1.04 * s)), ink, false, w)
		"clock":
			draw_arc(c, 0.58 * s, 0.0, TAU, 28, col, w * 2.0, true)
			draw_arc(c, 0.43 * s, 0.0, TAU, 24, Color(col, 0.35), w, true)
			draw_line(c, c + Vector2(0.0, -0.31 * s), ink, w * 1.4, true)
			draw_line(c, c + Vector2(0.24 * s, 0.15 * s), ink, w * 1.4, true)
			draw_circle(c, 0.07 * s, ink)
			for i in range(4):
				var a: float = float(i) * PI * 0.5
				draw_circle(c + Vector2(cos(a), sin(a)) * 0.53 * s, 0.035 * s, ink)
		"rose":
			draw_line(c + Vector2(0.0, 0.30 * s), c + Vector2(-0.08 * s, 0.86 * s), dark, w * 1.4, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.06 * s, 0.54 * s), c + Vector2(-0.46 * s, 0.50 * s), c + Vector2(-0.28 * s, 0.72 * s)]), Color("#7E9479"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.07 * s, 0.66 * s), c + Vector2(0.36 * s, 0.62 * s), c + Vector2(0.26 * s, 0.82 * s)]), Color("#7E9479"))
			for i in range(7):
				var a: float = float(i) * TAU / 7.0
				draw_circle(c + Vector2(0.0, -0.18 * s) + Vector2(cos(a), sin(a) * 0.9) * 0.29 * s, 0.32 * s, col)
			for i in range(4):
				var a2: float = float(i) * TAU / 4.0 + 0.5
				draw_circle(c + Vector2(0.0, -0.18 * s) + Vector2(cos(a2), sin(a2)) * 0.13 * s, 0.24 * s, col.darkened(0.12))
			draw_circle(c + Vector2(0.0, -0.18 * s), 0.12 * s, col.lightened(0.25))
		"curtain":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.66 * s, -0.58 * s), c + Vector2(-0.08 * s, -0.58 * s), c + Vector2(-0.20 * s, 0.60 * s), c + Vector2(-0.66 * s, 0.52 * s)]), col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.66 * s, -0.58 * s), c + Vector2(0.08 * s, -0.58 * s), c + Vector2(0.20 * s, 0.60 * s), c + Vector2(0.66 * s, 0.52 * s)]), col.lightened(0.12))
			draw_line(c + Vector2(-0.70 * s, -0.58 * s), c + Vector2(0.70 * s, -0.58 * s), ink, w * 1.4, true)
			draw_line(c + Vector2(-0.50 * s, -0.44 * s), c + Vector2(-0.57 * s, 0.45 * s), light, w, true)
			draw_line(c + Vector2(0.50 * s, -0.44 * s), c + Vector2(0.57 * s, 0.45 * s), light, w, true)
			draw_line(c + Vector2(-0.18 * s, 0.18 * s), c + Vector2(0.18 * s, 0.18 * s), ink, w * 1.2, true)
		"candle":
			draw_rect(Rect2(c + Vector2(-0.23 * s, -0.06 * s), Vector2(0.46 * s, 0.68 * s)), col)
			draw_line(c + Vector2(-0.23 * s, 0.62 * s), c + Vector2(0.23 * s, 0.62 * s), ink, w, true)
			draw_line(c + Vector2(0.0, -0.06 * s), c + Vector2(0.0, -0.24 * s), ink, w, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -0.70 * s), c + Vector2(0.19 * s, -0.38 * s), c + Vector2(0.0, -0.22 * s), c + Vector2(-0.19 * s, -0.38 * s)]), Color("#E0A64E"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -0.56 * s), c + Vector2(0.08 * s, -0.38 * s), c + Vector2(0.0, -0.30 * s), c + Vector2(-0.08 * s, -0.38 * s)]), Color("#FFF2B8"))
		"book":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -0.42 * s), c + Vector2(-0.68 * s, -0.52 * s), c + Vector2(-0.68 * s, 0.46 * s), c + Vector2(0.0, 0.58 * s)]), col.lightened(0.25))
			draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -0.42 * s), c + Vector2(0.68 * s, -0.52 * s), c + Vector2(0.68 * s, 0.46 * s), c + Vector2(0.0, 0.58 * s)]), col)
			draw_line(c + Vector2(0.0, -0.42 * s), c + Vector2(0.0, 0.58 * s), ink, w * 1.3, true)
			draw_line(c + Vector2(-0.50 * s, -0.26 * s), c + Vector2(-0.16 * s, -0.20 * s), ink, w, true)
			draw_line(c + Vector2(-0.50 * s, -0.04 * s), c + Vector2(-0.16 * s, 0.02 * s), ink, w, true)
			draw_line(c + Vector2(0.16 * s, -0.20 * s), c + Vector2(0.50 * s, -0.26 * s), ink, w, true)
			draw_line(c + Vector2(0.16 * s, 0.02 * s), c + Vector2(0.50 * s, -0.04 * s), ink, w, true)
		_:
			draw_circle(c, 0.5 * s, col)


func _draw_ellipse(c: Vector2, rx: float, ry: float, col: Color, rot: float = 0.0) -> void:
	var pts := PackedVector2Array()
	for i in range(28):
		var a: float = float(i) * TAU / 28.0
		var p := Vector2(cos(a) * rx, sin(a) * ry).rotated(rot)
		pts.append(c + p)
	draw_colored_polygon(pts, col)
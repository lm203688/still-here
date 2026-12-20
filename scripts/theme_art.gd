extends Control

# Deterministic vector rose, thread and three memory beads for the title screen.
# Purely decorative; mouse input passes through.

var high_contrast: bool = false
var reduce_motion: bool = false
var _t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	if reduce_motion:
		return
	_t += delta
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 10.0 or h < 10.0:
		return
	var u: float = min(w / 360.0, h / 640.0)
	var ox: float = (w - 360.0 * u) * 0.5
	var oy: float = (h - 640.0 * u) * 0.5

	if high_contrast:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#000000"))
	else:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#F7F3E9"))
		draw_circle(_p(ox, oy, u, 318, 48), 180.0 * u, Color("#E7EFE5"))
		draw_circle(_p(ox, oy, u, 40, 610), 190.0 * u, Color("#F4E5DF"))
		draw_circle(_p(ox, oy, u, 196, 240), 170.0 * u, Color("#FBF8F1"))

	# Soft curved thread behind the beads.
	var drift: float = 0.0 if reduce_motion else sin(_t * 0.55) * 2.5 * u
	var thread_pts := PackedVector2Array([
		_p(ox, oy, u, 18, 190),
		_p(ox, oy, u, 60, 178) + Vector2(0, drift * 0.4),
		_p(ox, oy, u, 108, 160) + Vector2(0, drift * 0.8),
		_p(ox, oy, u, 158, 149) + Vector2(0, drift),
		_p(ox, oy, u, 206, 156) + Vector2(0, drift * 0.7),
		_p(ox, oy, u, 250, 142) + Vector2(0, drift * 0.3),
	])
	var thread_col := Color("#F6F0DF") if high_contrast else Color("#A9B99E")
	draw_polyline(thread_pts, thread_col, (3.2 if high_contrast else 2.2) * u, true)

	# Rose bloom and stem.
	_draw_rose(_p(ox, oy, u, 277, 91), 43.0 * u, high_contrast, true)

	# Three memory beads resting on the thread.
	var beads: Array = [
		{"pos": _p(ox, oy, u, 108, 160) + Vector2(0, drift * 0.8), "r": 13.0, "c": "#C9858D"},
		{"pos": _p(ox, oy, u, 158, 149) + Vector2(0, drift), "r": 10.0, "c": "#8FA98F"},
		{"pos": _p(ox, oy, u, 206, 156) + Vector2(0, drift * 0.7), "r": 8.0, "c": "#D5A24F"},
	]
	for b in beads:
		var c: Color = Color(str(b["c"]))
		if high_contrast:
			c = Color("#FFE9A8") if str(b["c"]) == "#D5A24F" else (Color("#FFD7DC") if str(b["c"]) == "#C9858D" else Color("#C9F0D6"))
		var pos: Vector2 = b["pos"]
		var r: float = float(b["r"]) * u
		draw_circle(pos + Vector2(0, 1.5 * u), r + 1.5 * u, Color(0.25, 0.2, 0.2, 0.14))
		draw_circle(pos, r, c)
		draw_circle(pos + Vector2(-r * 0.28, -r * 0.3), r * 0.28, Color(1, 1, 1, 0.42))

	# A few gently floating petals / seeds in the open space.
	if not high_contrast:
		for i in range(8):
			var px: float = 42.0 + float(i * 37 % 270)
			var py: float = 34.0 + float((i * 53 + 19) % 115)
			var sway: float = 0.0 if reduce_motion else sin(_t * 0.4 + float(i)) * 3.0
			var col: Color = Color("#D9A3A3") if i % 2 == 0 else Color("#B8C7AC")
			draw_circle(_p(ox, oy, u, px, py) + Vector2(sway * u, 0), (1.6 + (i % 3) * 0.6) * u, Color(col, 0.55))


func _p(ox: float, oy: float, u: float, x: float, y: float) -> Vector2:
	return Vector2(ox + x * u, oy + y * u)


func _draw_rose(c: Vector2, r: float, hc: bool, stem: bool) -> void:
	var stem_col := Color("#F6E7A9") if hc else Color("#738C72")
	if stem:
		draw_polyline(PackedVector2Array([c + Vector2(r * 0.08, r * 0.62), c + Vector2(r * 0.02, r * 1.28), c + Vector2(r * 0.16, r * 1.72)]), stem_col, maxf(1.6, r * 0.11), true)
		# Leaves
		var l1 := PackedVector2Array([c + Vector2(r * 0.04, r * 1.08), c + Vector2(-r * 0.52, r * 0.95), c + Vector2(-r * 0.33, r * 1.28), c + Vector2(r * 0.01, r * 1.24)])
		var l2 := PackedVector2Array([c + Vector2(r * 0.08, r * 1.38), c + Vector2(r * 0.56, r * 1.26), c + Vector2(r * 0.49, r * 1.56), c + Vector2(r * 0.13, r * 1.58)])
		draw_colored_polygon(l1, stem_col)
		draw_colored_polygon(l2, stem_col)

	var outer: Color = Color("#FFD7DC") if hc else Color("#E8BEC2")
	var mid: Color = Color("#FFE9A8") if hc else Color("#DDA3AA")
	var inner: Color = Color("#FFFFFF") if hc else Color("#CE8790")
	var core: Color = Color("#FFE9A8") if hc else Color("#B66F7A")
	# Back petals
	for i in range(8):
		var a: float = float(i) * TAU / 8.0 + 0.25
		var p: Vector2 = c + Vector2(cos(a), sin(a) * 0.9) * r * 0.44
		draw_circle(p, r * 0.52, outer)
	# Middle petal ring
	for i in range(6):
		var a2: float = float(i) * TAU / 6.0
		var p2: Vector2 = c + Vector2(cos(a2), sin(a2)) * r * 0.25
		draw_circle(p2, r * 0.40, mid)
	# Inner whorl
	for i in range(4):
		var a3: float = float(i) * TAU / 4.0 + 0.6
		var p3: Vector2 = c + Vector2(cos(a3), sin(a3)) * r * 0.12
		draw_circle(p3, r * 0.27, inner)
	draw_circle(c, r * 0.19, core)
	# A small crescent highlight and petal folds.
	draw_arc(c, r * 0.31, -2.6, -0.9, 12, Color(1, 1, 1, 0.52 if not hc else 0.8), maxf(1.2, r * 0.055), true)
	draw_arc(c + Vector2(r * 0.03, r * 0.02), r * 0.56, 0.3, 1.35, 10, Color(0.45, 0.27, 0.3, 0.25 if not hc else 0.55), maxf(1.0, r * 0.045), true)
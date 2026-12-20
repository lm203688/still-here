extends Control

# A small rose-and-three-bead seal for the solved screen.
# Filled gold beads show the stars earned for this memory.

const FONT_SEMI = preload("res://assets/fonts/Lato-Semibold.ttf")

var stars: int = 3
var accent: Color = Color("#C9858D")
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


func set_state(value: int, accent_color: Color, hc: bool, rm: bool) -> void:
	stars = clampi(value, 0, 3)
	accent = Color("#FFE14D") if hc else accent_color
	high_contrast = hc
	reduce_motion = rm
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 10.0 or h < 10.0:
		return
	var u: float = min(w / 240.0, h / 156.0)
	var c := Vector2(w * 0.5, h * 0.5)
	var fill_col: Color = Color("#111111") if high_contrast else Color("#FFFDF8")
	var line_col: Color = Color("#555555") if high_contrast else Color("#E4D7C9")
	var ink_col: Color = Color("#FFFFFF") if high_contrast else Color("#4A4042")
	var gold: Color = Color("#FFE14D") if high_contrast else Color("#D5A24F")

	# Soft halo and double ring.
	draw_circle(c, 65.0 * u, Color(0.86, 0.78, 0.70, 0.18 if not high_contrast else 0.0))
	draw_circle(c + Vector2(0, 2.5 * u), 55.0 * u, Color(0.25, 0.2, 0.2, 0.10 if not high_contrast else 0.0))
	draw_circle(c, 55.0 * u, fill_col)
	draw_arc(c, 55.0 * u, 0.0, TAU, 64, accent, 1.8 * u, true)
	draw_arc(c, 48.5 * u, 0.0, TAU, 64, line_col, 1.0 * u, true)
	for i in range(12):
		var a: float = float(i) * TAU / 12.0 + 0.18
		draw_circle(c + Vector2(cos(a), sin(a)) * 52.0 * u, 1.15 * u, Color(accent, 0.55))

	# Two little leaves, then the rose.
	var leaf: Color = Color("#C9F0D6") if high_contrast else Color("#8FA98F")
	var stem: Color = Color("#FFE14D") if high_contrast else Color("#738C72")
	draw_line(c + Vector2(0.0, 22.0 * u), c + Vector2(0.0, 36.0 * u), stem, maxf(1.3, 2.3 * u), true)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-1.0 * u, 28.0 * u), c + Vector2(-20.0 * u, 24.0 * u), c + Vector2(-12.0 * u, 36.0 * u), c + Vector2(-1.0 * u, 34.0 * u)]), leaf)
	draw_colored_polygon(PackedVector2Array([c + Vector2(1.0 * u, 31.0 * u), c + Vector2(18.0 * u, 27.0 * u), c + Vector2(12.0 * u, 39.0 * u), c + Vector2(1.0 * u, 37.0 * u)]), leaf)
	_draw_rose(c + Vector2(0, -6.0 * u), 27.0 * u)

	# Three star beads along the lower arc.
	var bead_angles := [PI * 0.72, PI * 0.5, PI * 0.28]
	for i in range(3):
		var ba: float = float(bead_angles[i])
		var p: Vector2 = c + Vector2(cos(ba), sin(ba)) * 42.0 * u
		var r: float = 6.2 * u
		if i < stars:
			draw_circle(p + Vector2(0, 1.0 * u), r + 0.8 * u, Color(0.25, 0.2, 0.2, 0.12))
			draw_circle(p, r, gold)
			draw_arc(p, r, 0.0, TAU, 18, fill_col, 1.0 * u, true)
			draw_circle(p + Vector2(-r * 0.28, -r * 0.3), r * 0.26, Color(1, 1, 1, 0.48))
		else:
			draw_circle(p, r, fill_col)
			draw_arc(p, r, 0.0, TAU, 18, line_col, 1.2 * u, true)

	# Tiny "held" caption at the top of the ring.
	draw_string(FONT_SEMI, c + Vector2(-45.0 * u, -39.0 * u), "held", HORIZONTAL_ALIGNMENT_CENTER, 90.0 * u, int(7.5 * u), ink_col)


func _draw_rose(c: Vector2, r: float) -> void:
	var outer: Color = Color("#FFD7DC") if high_contrast else Color("#E8BEC2")
	var mid: Color = Color("#FFE9A8") if high_contrast else Color("#DDA3AA")
	var inner: Color = Color("#FFFFFF") if high_contrast else Color("#CE8790")
	var core: Color = Color("#FFE9A8") if high_contrast else Color("#B66F7A")
	for i in range(8):
		var a: float = float(i) * TAU / 8.0 + 0.25
		draw_circle(c + Vector2(cos(a), sin(a) * 0.9) * r * 0.44, r * 0.52, outer)
	for i in range(6):
		var a2: float = float(i) * TAU / 6.0
		draw_circle(c + Vector2(cos(a2), sin(a2)) * r * 0.25, r * 0.40, mid)
	for i in range(4):
		var a3: float = float(i) * TAU / 4.0 + 0.6
		draw_circle(c + Vector2(cos(a3), sin(a3)) * r * 0.12, r * 0.27, inner)
	draw_circle(c, r * 0.19, core)
	draw_arc(c, r * 0.31, -2.6, -0.9, 12, Color(1, 1, 1, 0.55), maxf(1.0, r * 0.06), true)
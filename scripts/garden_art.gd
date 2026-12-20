extends Control

# A 36-bead memory wreath (6 chapters x 6 anchors) around the rose.
# Used on the Garden/Ending screens; updates immediately from the passed array.

var stars_by_level: Array = []  # 36 ints, 0 = not yet anchored
var high_contrast: bool = false
var reduce_motion: bool = false
var show_center_text: bool = true
var _t: float = 0.0

const FONT_BOLD = preload("res://assets/fonts/Lato-Bold.ttf")
const FONT_SEMI = preload("res://assets/fonts/Lato-Semibold.ttf")

const CHAPTER_COLORS := ["#C9858D", "#8F9E82", "#C49B58", "#8297A3", "#B17F8D", "#8FA98F"]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	if reduce_motion:
		return
	_t += delta
	queue_redraw()


func set_stars(values: Array, hc: bool = false, rm: bool = false) -> void:
	stars_by_level = values.duplicate()
	high_contrast = hc
	reduce_motion = rm
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 10.0 or h < 10.0:
		return
	var u: float = min(w / 340.0, h / 250.0)
	var c := Vector2(w * 0.5, h * 0.5)
	var ring_r: float = 94.0 * u

	# Central glow and leaf/thread halo.
	if not high_contrast:
		draw_circle(c, 132.0 * u, Color("#F7EFE5"))
		draw_circle(c, 108.0 * u, Color("#F1E6DC"))
		draw_arc(c, ring_r, 0.0, TAU, 96, Color("#DCCFC1"), 1.1 * u, true)
	else:
		draw_arc(c, ring_r, 0.0, TAU, 96, Color("#FFE14D"), 1.6 * u, true)

	# 36 beads: six chapter arcs; a completed bead is filled in its chapter color.
	for ch in range(6):
		var base_ang: float = -PI * 0.5 + float(ch) * TAU / 6.0
		var col: Color = Color(str(CHAPTER_COLORS[ch]))
		if high_contrast:
			col = Color("#FFE14D") if ch % 2 == 0 else Color("#8FF2BD")
		for k in range(6):
			var idx: int = ch * 6 + k
			var ang: float = base_ang + (float(k) - 2.5) * 0.054
			var rr: float = ring_r + (2.0 * sin(float(k) * 1.2 + float(ch)) * 1.2) * u
			var p: Vector2 = c + Vector2(cos(ang), sin(ang)) * rr
			var st: int = int(stars_by_level[idx]) if idx < stars_by_level.size() else 0
			var br: float = (5.7 + float(st) * 0.55) * u
			if st > 0:
				draw_circle(p, br, col)
				draw_arc(p, br, 0.0, TAU, 18, Color("#FFFDF8") if not high_contrast else Color("#000000"), 1.0 * u, true)
				draw_circle(p + Vector2(-br * 0.28, -br * 0.3), br * 0.24, Color(1, 1, 1, 0.5))
				if st >= 2:
					draw_circle(p, br * 0.34, Color("#FFF4D6") if not high_contrast else Color("#FFFFFF"))
			else:
				draw_circle(p, br, Color("#FBF7F0") if not high_contrast else Color("#000000"))
				draw_arc(p, br, 0.0, TAU, 18, Color("#D5C7B9") if not high_contrast else Color("#FFFFFF"), 1.1 * u, true)

	# Rose in the center.
	_draw_mini_rose(c, 29.0 * u, high_contrast)

	if show_center_text:
		var completed: int = 0
		for v in stars_by_level:
			if int(v) > 0:
				completed += 1
		var txt: String = "%d / 36" % completed
		draw_string(FONT_BOLD, c + Vector2(-44.0 * u, 64.0 * u), txt, HORIZONTAL_ALIGNMENT_CENTER, 88.0 * u, int(10.0 * u), Color("#4A4042") if not high_contrast else Color("#FFFFFF"))
		draw_string(FONT_SEMI, c + Vector2(-44.0 * u, 76.0 * u), "anchors held", HORIZONTAL_ALIGNMENT_CENTER, 88.0 * u, int(7.0 * u), Color("#8B7B78") if not high_contrast else Color("#FFE14D"))


func _draw_mini_rose(c: Vector2, r: float, hc: bool) -> void:
	var outer: Color = Color("#FFD7DC") if hc else Color("#E8BEC2")
	var mid: Color = Color("#FFE9A8") if hc else Color("#DDA3AA")
	var inner: Color = Color("#FFFFFF") if hc else Color("#CE8790")
	var core: Color = Color("#FFE9A8") if hc else Color("#B66F7A")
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
	draw_arc(c, r * 0.31, -2.6, -0.9, 12, Color(1, 1, 1, 0.55), maxf(1.1, r * 0.06), true)
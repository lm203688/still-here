extends Control

# Echoes: Still Here — release UI.
# A single-scene, fully offline memory-anchor puzzle. All screens are built in code.

const Data = preload("res://scripts/data.gd")
const PuzzleState = preload("res://scripts/puzzle_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")
const ThemeArt = preload("res://scripts/theme_art.gd")
const GardenArt = preload("res://scripts/garden_art.gd")
const MemoryBoard = preload("res://scripts/memory_board.gd")
const StarRow = preload("res://scripts/star_row.gd")
const RoseSeal = preload("res://scripts/rose_seal.gd")

const FONT_REG = preload("res://assets/fonts/Lato-Regular.ttf")
const FONT_BOLD = preload("res://assets/fonts/Lato-Bold.ttf")
const FONT_SEMI = preload("res://assets/fonts/Lato-Semibold.ttf")
const FONT_ITALIC = preload("res://assets/fonts/Lato-Italic.ttf")
const VERSION_LINE := "Version 1.0 · Release build"

var meta
var state = PuzzleState.new()
var current_screen: String = "title"
var auto_advance: bool = true
var _level_idx: int = 0
var _chapter_idx: int = 0
var _daily_mode: bool = false
var _daily_key: String = ""
var _last_solved_idx: int = 0
var _last_solved_daily: bool = false
var _last_record: Dictionary = {}
var _cleared_result: bool = false

var _audio_player: AudioStreamPlayer
var _bg: ColorRect
var _screen_root: Control
var _overlay_root: Control

# Screen nodes (rebuilt per screen; kept for input/tests/capture).
var _start_btn: Button
var _daily_btn: Button
var _garden_btn: Button
var _howto_btn: Button
var _settings_btn: Button
var _back_btn: Button
var _primary_btn: Button
var _secondary_btn: Button
var _next_btn: Button
var _retry_btn: Button
var _clear_btn: Button
var _reset_yes_btn: Button
var _reset_no_btn: Button
var _garden_art
var _board
var _clue_lbl: Label
var _progress_lbl: Label
var _status_lbl: Label
var _mistakes_lbl: Label
var _solved_star_row
var _seal
var _settings_toggle_buttons: Dictionary = {}
var _chapter_buttons: Array = []
var _level_buttons: Array = []
var _title_spacer: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var save_path: String = OS.get_environment("STILL_HERE_SAVE")
	if save_path.is_empty():
		save_path = MetaState.DEFAULT_PATH
	meta = MetaState.new(save_path)
	_build_base()
	_show_title()


func _build_base() -> void:
	_bg = ColorRect.new()
	_bg.color = _c_bg()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_screen_root = Control.new()
	_screen_root.name = "ScreenRoot"
	_screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_screen_root)
	_overlay_root = Control.new()
	_overlay_root.name = "OverlayRoot"
	_overlay_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay_root)
	_audio_player = AudioStreamPlayer.new()
	_audio_player.name = "Cue"
	add_child(_audio_player)


func _clear_children(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


func _begin_screen(screen_name: String) -> void:
	current_screen = screen_name
	_clear_children(_screen_root)
	_clear_children(_overlay_root)
	_reset_refs()
	if _bg != null:
		_bg.color = _c_bg()


func _reset_refs() -> void:
	_start_btn = null
	_daily_btn = null
	_garden_btn = null
	_howto_btn = null
	_settings_btn = null
	_back_btn = null
	_primary_btn = null
	_secondary_btn = null
	_next_btn = null
	_retry_btn = null
	_clear_btn = null
	_reset_yes_btn = null
	_reset_no_btn = null
	_garden_art = null
	_board = null
	_clue_lbl = null
	_progress_lbl = null
	_status_lbl = null
	_mistakes_lbl = null
	_solved_star_row = null
	_seal = null
	_settings_toggle_buttons = {}
	_chapter_buttons = []
	_level_buttons = []
	_title_spacer = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _title_spacer != null and is_instance_valid(_title_spacer):
		_fit_title_spacer()


func _fit_title_spacer() -> void:
	if _title_spacer == null or not is_instance_valid(_title_spacer):
		return
	if size.y < 100.0:
		return
	_title_spacer.custom_minimum_size = Vector2(0.0, clampf(size.y * 0.265, 146.0, 214.0))


# ---------------------------------------------------------------------------
# Palette / UI helpers
# ---------------------------------------------------------------------------

func _hc() -> bool:
	return bool(meta.settings.get("high_contrast", false))


func _c_bg() -> Color:
	return Color("#000000") if _hc() else Color("#F7F3E9")


func _c_card() -> Color:
	return Color("#111111") if _hc() else Color("#FFFDF8")


func _c_soft() -> Color:
	return Color("#1B1B1B") if _hc() else Color("#F3ECE2")


func _c_ink() -> Color:
	return Color("#FFFFFF") if _hc() else Color("#3A3335")


func _c_muted() -> Color:
	return Color("#E0E0E0") if _hc() else Color("#7D6F6C")


func _c_accent() -> Color:
	return Color("#FFE14D") if _hc() else Color("#C9858D")


func _c_sage() -> Color:
	return Color("#8FF2BD") if _hc() else Color("#7E9A7C")


func _c_rose_soft() -> Color:
	return Color("#2A1D1D") if _hc() else Color("#F5E3E1")


func _c_line() -> Color:
	return Color("#666666") if _hc() else Color("#DDD0C2")


func _c_primary_fg() -> Color:
	return Color("#000000") if _hc() else Color("#FFFDF8")


func _c_gold() -> Color:
	return Color("#FFE14D") if _hc() else Color("#D5A24F")


func _sb(bg: Color, border: Color = Color.TRANSPARENT, width: int = 0, radius: int = 16, pad: float = 0.0, pad_v: float = -1.0, shadow: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = width
	s.border_width_right = width
	s.border_width_top = width
	s.border_width_bottom = width
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	var pv: float = pad if pad_v < 0.0 else pad_v
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pv
	s.content_margin_bottom = pv
	if shadow and not _hc():
		s.shadow_color = Color(0.24, 0.2, 0.18, 0.10)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 2)
	return s


func _label(text: String, font_size: int, color: Color, font: Font = FONT_REG, wrap: bool = false, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _style_button(b: Button, bg: Color, fg: Color, hover_bg: Color, border: Color, border_w: int, radius: int = 20) -> void:
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.50))
	var pad_h: float = 12.0
	var pad_v: float = 6.0
	var n := _sb(bg, border, border_w, radius, pad_h, pad_v)
	var h := _sb(hover_bg, border, border_w, radius, pad_h, pad_v)
	var p := _sb(hover_bg.darkened(0.08), border, border_w, radius, pad_h, pad_v)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", n)
	b.add_theme_stylebox_override("disabled", _sb(Color(bg, 0.28), border, border_w, radius, pad_h, pad_v))


func _button(text: String, font_size: int = 11, primary: bool = false, min_h: float = 44.0, radius: int = 20, font: Font = FONT_BOLD) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", font_size)
	if primary:
		_style_button(b, _c_accent(), _c_primary_fg(), _c_accent().lightened(0.10), Color.TRANSPARENT, 0, radius)
	else:
		_style_button(b, _c_card(), _c_ink(), _c_soft(), _c_line(), 1, radius)
	return b


func _compact_button(text: String, min_w: float = 88.0, min_h: float = 32.0, font_size: int = 8) -> Button:
	var b := _button(text, font_size, false, min_h, min_h * 0.5)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(min_w, min_h)
	return b


func _spacer(expand: bool = true, min_h: float = 0.0) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if expand:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.custom_minimum_size = Vector2(0, min_h)
	return c


func _full_rect(node: Control) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _margin(l: int, r: int, t: int, b: int) -> MarginContainer:
	var m := MarginContainer.new()
	_full_rect(m)
	m.add_theme_constant_override("margin_left", l)
	m.add_theme_constant_override("margin_right", r)
	m.add_theme_constant_override("margin_top", t)
	m.add_theme_constant_override("margin_bottom", b)
	return m


func _panel_style(card: bool = true, radius: int = 18, shadow: bool = true) -> StyleBoxFlat:
	return _sb(_c_card() if card else _c_soft(), _c_line(), 1, radius, 12, 10, shadow)


func _play_cue(cue_name: String) -> void:
	if not bool(meta.settings.get("sound", true)):
		return
	if _audio_player == null:
		return
	var path := "res://assets/audio/%s.wav" % cue_name
	if not ResourceLoader.exists(path):
		return
	var stream = load(path)
	if stream != null:
		_audio_player.stream = stream
		_audio_player.play()


func _today_key() -> String:
	return Time.get_date_string_from_system(false)


func _stars_array() -> Array:
	var arr: Array = []
	for i in range(Data.total_levels()):
		var lv: Dictionary = Data.level_at(i)
		arr.append(meta.stars_for(str(lv["id"])))
	return arr


# ---------------------------------------------------------------------------
# Title
# ---------------------------------------------------------------------------

func _show_title() -> void:
	_begin_screen("title")
	var art = ThemeArt.new()
	art.high_contrast = _hc()
	art.reduce_motion = bool(meta.settings.get("reduce_motion", false))
	_full_rect(art)
	_screen_root.add_child(art)

	var margin := _margin(20, 20, 20, 14)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)
	root.add_child(_label("E C H O E S   /   M E M O R Y   G A R D E N   S E R I E S", 8, _c_sage(), FONT_BOLD, false))
	_title_spacer = _spacer(false, 170)
	root.add_child(_title_spacer)
	_fit_title_spacer()
	_fit_title_spacer.call_deferred()
	var title_lbl := _label("STILL\nHERE", 42, _c_ink(), FONT_BOLD, false)
	title_lbl.add_theme_constant_override("line_spacing", -9)
	root.add_child(title_lbl)
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(48, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rule.color = _c_accent()
	root.add_child(rule)
	root.add_child(_label("Some things stay. Find what remains.", 14, _c_ink(), FONT_SEMI, true))
	root.add_child(_label("A gentle memory-anchor puzzle. Read each small clue, thread the day back together, and help Mira find what is still here.", 10, _c_muted(), FONT_REG, true))
	root.add_child(_spacer(true))

	var menu_panel := PanelContainer.new()
	menu_panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 20, 12, 11, true))
	root.add_child(menu_panel)
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 6)
	menu_panel.add_child(menu)

	var next_idx: int = meta.next_uncompleted_index()
	var start_text := "BEGIN  ·  CHAPTER 1"
	if next_idx < 0:
		start_text = "ALL 36 ANCHORED  ·  SEE ENDING"
	elif meta.completed_count() > 0:
		start_text = "CONTINUE  ·  CHAPTER %d  ·  %02d / 36" % [next_idx / 6 + 1, next_idx + 1]
	_start_btn = _button(start_text, 11, true, 46.0)
	_start_btn.pressed.connect(_on_title_start_pressed)
	menu.add_child(_start_btn)

	var day_key := _today_key()
	var daily_text := "DAILY ANCHOR  ·  ONE MEMORY"
	if meta.daily_done_on(day_key):
		daily_text = "DAILY ANCHOR  ·  DONE TODAY"
	_daily_btn = _button(daily_text, 10, false, 38.0)
	_daily_btn.pressed.connect(_on_daily_pressed)
	menu.add_child(_daily_btn)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	menu.add_child(row)
	_garden_btn = _button("GARDEN\n%d / 36" % meta.completed_count(), 9, false, 40.0)
	_garden_btn.pressed.connect(_show_garden)
	row.add_child(_garden_btn)
	_howto_btn = _button("HOW TO PLAY", 9, false, 40.0)
	_howto_btn.pressed.connect(_show_how_to)
	row.add_child(_howto_btn)
	_settings_btn = _button("SETTINGS", 9, false, 40.0)
	_settings_btn.pressed.connect(_show_settings)
	row.add_child(_settings_btn)
	menu.add_child(_label("OFFLINE  ·  NO ADS  ·  NO ACCOUNTS  ·  NO SUBSCRIPTIONS", 7, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))


func _on_title_start_pressed() -> void:
	_play_cue("tap")
	var idx: int = meta.next_uncompleted_index()
	if idx < 0:
		_show_ending()
	else:
		_show_chapter_card(idx / 6)


func _on_daily_pressed() -> void:
	_play_cue("tap")
	_open_daily_anchor()


# ---------------------------------------------------------------------------
# Garden (chapter map)
# ---------------------------------------------------------------------------

func _show_garden() -> void:
	_begin_screen("garden")
	var margin := _margin(16, 16, 14, 12)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	margin.add_child(root)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	root.add_child(top)
	_back_btn = _compact_button("<  TITLE", 82, 32)
	_back_btn.pressed.connect(_show_title)
	top.add_child(_back_btn)
	var head_gap := _spacer(true, 0)
	top.add_child(head_gap)
	root.add_child(_label("M E M O R Y   G A R D E N", 8, _c_sage(), FONT_BOLD, false))
	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 10)
	root.add_child(stats_row)
	var title_col := VBoxContainer.new()
	title_col.add_theme_constant_override("separation", 0)
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_row.add_child(title_col)
	var title_lbl := _label("SIX ROOMS,\nONE THREAD", 25, _c_ink(), FONT_BOLD, false)
	title_lbl.add_theme_constant_override("line_spacing", -5)
	title_col.add_child(title_lbl)
	var count_col := VBoxContainer.new()
	count_col.add_theme_constant_override("separation", 0)
	count_col.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_child(count_col)
	count_col.add_child(_label("ANCHORS  %d / 36" % meta.completed_count(), 8, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT))
	count_col.add_child(_label("STARS  %d / 108" % meta.total_stars(), 8, _c_accent(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT))

	_garden_art = GardenArt.new()
	_garden_art.custom_minimum_size = Vector2(0, 178)
	_garden_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_garden_art.set_stars(_stars_array(), _hc(), bool(meta.settings.get("reduce_motion", false)))
	root.add_child(_garden_art)

	root.add_child(_label("Six rooms, six small memories in each. A room opens when the one before it is held.", 9, _c_muted(), FONT_REG, true, HORIZONTAL_ALIGNMENT_CENTER))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 7)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(grid)
	_chapter_buttons = []
	for ch in range(Data.total_chapters()):
		var info: Dictionary = Data.CHAPTERS[ch]
		var unlocked: bool = meta.chapter_unlocked(ch)
		var btn: Button
		if unlocked:
			btn = _button("%s · %s\n%d / 6 held   ·   %d / 18 stars" % [str(info["number"]), str(info["title"]).to_upper(), meta.chapter_completed_count(ch), meta.chapter_stars(ch)], 8, false, 60.0, 17)
			btn.pressed.connect(_show_chapter_card.bind(ch))
		else:
			btn = _button("%s · %s\nLOCKED" % [str(info["number"]), str(info["title"]).to_upper()], 8, false, 60.0, 17)
			btn.disabled = true
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_child(btn)
		_chapter_buttons.append(btn)

	if meta.completed_count() >= 36:
		_primary_btn = _button("SEE WHAT STAYS  ·  ENDING", 10, true, 38.0)
		_primary_btn.pressed.connect(_show_ending)
		root.add_child(_primary_btn)


# ---------------------------------------------------------------------------
# Chapter card
# ---------------------------------------------------------------------------

func _show_chapter_card(chapter: int) -> void:
	var ch: int = clampi(chapter, 0, Data.total_chapters() - 1)
	if not meta.chapter_unlocked(ch):
		_show_garden()
		return
	_begin_screen("chapter")
	_chapter_idx = ch
	var info: Dictionary = Data.CHAPTERS[ch]
	var accent: Color = Color("#FFE14D") if _hc() else Color(str(info["accent"]))
	var margin := _margin(20, 20, 12, 12)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 5)
	margin.add_child(root)

	var top := HBoxContainer.new()
	root.add_child(top)
	_back_btn = _compact_button("<  GARDEN", 86, 32)
	_back_btn.pressed.connect(_show_garden)
	top.add_child(_back_btn)

	root.add_child(_spacer(false, 2))
	root.add_child(_label("CHAPTER %s OF 06  ·  SIX MEMORY ANCHORS" % str(info["number"]), 8, accent, FONT_BOLD, false))
	root.add_child(_label(str(info["number"]), 48, Color(accent, 0.88), FONT_BOLD, false))
	root.add_child(_label(str(info["title"]), 26, _c_ink(), FONT_BOLD, true))
	root.add_child(_label(str(info["subtitle"]).to_upper(), 8, _c_muted(), FONT_BOLD, false))
	var rule := ColorRect.new()
	rule.color = accent
	rule.custom_minimum_size = Vector2(46, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	root.add_child(rule)
	root.add_child(_label("\"" + str(info["epigraph"]) + "\"", 12, _c_ink(), FONT_ITALIC, true))

	var stats_panel := PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", _sb(_c_soft(), _c_line(), 1, 14, 10, 6, false))
	root.add_child(stats_panel)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 16)
	stats_panel.add_child(stats)
	stats.add_child(_label("HELD  %d / 6" % meta.chapter_completed_count(ch), 9, _c_ink(), FONT_BOLD))
	stats.add_child(_label("STARS  %d / 18" % meta.chapter_stars(ch), 9, accent, FONT_BOLD))
	stats.add_child(_spacer(true, 0))
	stats.add_child(_label("TAP A MEMORY", 7, _c_muted(), FONT_BOLD))

	root.add_child(_spacer(true, 0))
	var next_idx: int = meta.next_uncompleted_index()
	_level_buttons = []
	for lv in Data.chapter_levels(ch):
		var idx: int = int(lv["index"])
		var unlocked: bool = meta.level_unlocked(idx)
		var stars: int = meta.stars_for(str(lv["id"]))
		var btn: Button
		if not unlocked:
			btn = _button("%s   %s\nLOCKED" % [str(lv["number"]), str(lv["title"]).to_upper()], 9, false, 42.0, 16)
			btn.disabled = true
		else:
			var status_line := "OPEN  ·  TAP TO BEGIN"
			if stars > 0:
				status_line = "HELD  ·  %d / 3 STARS" % stars
			var is_next: bool = (idx == next_idx)
			btn = _button("%s   %s\n%s" % [str(lv["number"]), str(lv["title"]).to_upper(), status_line], 9, is_next, 42.0, 16)
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.pressed.connect(_open_level.bind(idx))
		root.add_child(btn)
		_level_buttons.append(btn)
	root.add_child(_spacer(false, 2))


func _show_chapter_complete(chapter: int) -> void:
	var ch: int = clampi(chapter, 0, Data.total_chapters() - 1)
	_begin_screen("chapter_complete")
	_chapter_idx = ch
	var info: Dictionary = Data.CHAPTERS[ch]
	var accent: Color = Color("#FFE14D") if _hc() else Color(str(info["accent"]))
	var margin := _margin(24, 24, 18, 18)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	root.add_child(_label("CHAPTER %s COMPLETE" % str(info["number"]), 9, accent, FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))
	var star_row = StarRow.new()
	star_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	star_row.set_stars(3, 3, 12.0, accent, _c_line(), _c_card())
	root.add_child(star_row)
	var title_lbl := _label("THE ROOM\nHOLDS", 30, _c_ink(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER)
	title_lbl.add_theme_constant_override("line_spacing", -6)
	root.add_child(title_lbl)
	var rule_wrap := CenterContainer.new()
	root.add_child(rule_wrap)
	var rule := ColorRect.new()
	rule.color = accent
	rule.custom_minimum_size = Vector2(48, 4)
	rule_wrap.add_child(rule)
	root.add_child(_label("\"" + str(info["closing"]) + "\"", 14, _c_ink(), FONT_ITALIC, true, HORIZONTAL_ALIGNMENT_CENTER))
	root.add_child(_label("%s is whole: six anchors, %d of 18 stars." % [str(info["title"]), meta.chapter_stars(ch)], 10, _c_muted(), FONT_SEMI, true, HORIZONTAL_ALIGNMENT_CENTER))
	root.add_child(_spacer(true))
	_garden_art = GardenArt.new()
	_garden_art.custom_minimum_size = Vector2(0, 196)
	_garden_art.set_stars(_stars_array(), _hc(), bool(meta.settings.get("reduce_motion", false)))
	root.add_child(_garden_art)
	root.add_child(_spacer(true))
	var next_text := "CONTINUE TO CHAPTER %02d" % (ch + 2) if ch < Data.total_chapters() - 1 else "SEE WHAT STAYS"
	_primary_btn = _button(next_text, 11, true, 46.0)
	_primary_btn.pressed.connect(_on_chapter_complete_next.bind(ch))
	root.add_child(_primary_btn)
	_secondary_btn = _button("BACK TO GARDEN", 10, false, 38.0)
	_secondary_btn.pressed.connect(_show_garden)
	root.add_child(_secondary_btn)


func _on_chapter_complete_next(ch: int) -> void:
	_play_cue("tap")
	if ch < Data.total_chapters() - 1:
		_show_chapter_card(ch + 1)
	else:
		_show_ending()


# ---------------------------------------------------------------------------
# Level screen
# ---------------------------------------------------------------------------

func _open_level(index: int, daily_mode: bool = false) -> void:
	var idx: int = clampi(index, 0, Data.total_levels() - 1)
	if not daily_mode and not meta.level_unlocked(idx):
		return
	_begin_screen("level")
	_level_idx = idx
	_daily_mode = daily_mode
	_daily_key = _today_key() if daily_mode else ""
	var level: Dictionary = Data.level_at(idx)
	state.start(level, daily_mode, _daily_key)
	_play_cue("tap")
	_build_level_screen()


func _open_daily_anchor() -> void:
	var key := _today_key()
	var idx: int = Data.daily_index(key)
	_open_level(idx, true)


func _build_level_screen() -> void:
	var level: Dictionary = state.level
	var ch: int = int(level["chapter"])
	var ch_info: Dictionary = Data.CHAPTERS[ch]
	var accent: Color = _c_accent() if _hc() else Color(str(ch_info["accent"]))
	var margin := _margin(12, 12, 8, 8)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 4)
	margin.add_child(root)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	root.add_child(top)
	_back_btn = _compact_button("<  TITLE" if _daily_mode else "<  GARDEN", 82, 30)
	if _daily_mode:
		_back_btn.pressed.connect(_show_title)
	else:
		_back_btn.pressed.connect(_show_chapter_card.bind(ch))
	top.add_child(_back_btn)
	var mid_lbl := _label("DAILY ANCHOR  ·  %s" % _daily_key if _daily_mode else "CH %d  ·  %s" % [ch + 1, str(ch_info["title"]).to_upper()], 8, accent, FONT_BOLD, false)
	mid_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(mid_lbl)
	top.add_child(_label("%02d / 06" % (int(level["local"]) + 1), 8, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT))

	var clue_panel := PanelContainer.new()
	clue_panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 18, 12, 9, true))
	root.add_child(clue_panel)
	var clue_box := VBoxContainer.new()
	clue_box.add_theme_constant_override("separation", 3)
	clue_panel.add_child(clue_box)
	var clue_top := HBoxContainer.new()
	clue_top.add_theme_constant_override("separation", 6)
	clue_box.add_child(clue_top)
	clue_top.add_child(_label("SHE REMEMBERS", 8, accent, FONT_BOLD, false))
	clue_top.add_child(_spacer(true, 0))
	_progress_lbl = _label(state.progress_line(), 8, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT)
	clue_top.add_child(_progress_lbl)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 6)
	clue_box.add_child(title_row)
	title_row.add_child(_label(str(level["title"]), 12, _c_muted(), FONT_SEMI, false))
	title_row.add_child(_spacer(true, 0))
	title_row.add_child(_label(str(level["id"]).replace("_", " · "), 7, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT))
	_clue_lbl = _label(str(level["clue"]), 15, _c_ink(), FONT_SEMI, true)
	_clue_lbl.add_theme_constant_override("line_spacing", 1)
	clue_box.add_child(_clue_lbl)

	_board = MemoryBoard.new()
	_board.custom_minimum_size = Vector2(0, 286)
	_board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board.object_tapped.connect(_on_board_tapped)
	root.add_child(_board)
	_board.setup(level, state, _hc(), bool(meta.settings.get("reduce_motion", false)), accent)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	root.add_child(bottom)
	_status_lbl = _label("Tap the next memory in order.", 9, _c_muted(), FONT_SEMI, true)
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(_status_lbl)
	_mistakes_lbl = _label("SLIPS  %d" % state.mistakes, 8, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_RIGHT)
	_mistakes_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(_mistakes_lbl)
	_clear_btn = _compact_button("CLEAR", 68, 30, 8)
	_clear_btn.visible = false
	_clear_btn.pressed.connect(_on_clear_pressed)
	bottom.add_child(_clear_btn)


func _on_board_tapped(object_id: String, res: Dictionary) -> void:
	var result: String = str(res.get("result", "ignored"))
	if result == "ignored":
		return
	if _progress_lbl != null:
		_progress_lbl.text = state.progress_line()
	if _mistakes_lbl != null:
		_mistakes_lbl.text = "SLIPS  %d" % state.mistakes
	if _clear_btn != null:
		_clear_btn.visible = state.mode == "playing" and state.placed_count() > 0
	if result == "wrong":
		_play_cue("slip")
		if _status_lbl != null:
			_status_lbl.text = "Not that one — try again."
			_status_lbl.add_theme_color_override("font_color", _c_accent())
	elif result == "correct":
		_play_cue("hold")
		if _status_lbl != null:
			_status_lbl.text = "That one holds. Keep going."
			_status_lbl.add_theme_color_override("font_color", _c_sage())
	elif result == "solved":
		_play_cue("complete")
		if _status_lbl != null:
			_status_lbl.text = "Every anchor holds."
			_status_lbl.add_theme_color_override("font_color", _c_sage())
		_handle_solved()


func _on_clear_pressed() -> void:
	_play_cue("tap")
	state.clear_thread()
	if _board != null:
		var accent := _c_accent() if _hc() else Color(str(Data.CHAPTERS[int(state.level["chapter"])]["accent"]))
		_board.setup(state.level, state, _hc(), bool(meta.settings.get("reduce_motion", false)), accent)
	if _progress_lbl != null:
		_progress_lbl.text = state.progress_line()
	if _mistakes_lbl != null:
		_mistakes_lbl.text = "SLIPS  0"
	if _status_lbl != null:
		_status_lbl.text = "Tap the next memory in order."
		_status_lbl.add_theme_color_override("font_color", _c_muted())
	if _clear_btn != null:
		_clear_btn.visible = false


func _handle_solved() -> void:
	var level: Dictionary = state.level
	var idx: int = int(level["index"])
	if _daily_mode:
		meta.mark_daily_done(_daily_key)
		_last_record = {"new": false, "earned": state.stars(), "best": state.stars(), "improved": false}
	else:
		_last_record = meta.record_level(str(level["id"]), state.mistakes)
	_show_solved(idx, _daily_mode)


func _show_solved(index: int, daily_mode: bool = false) -> void:
	_begin_screen("solved")
	_last_solved_idx = index
	_last_solved_daily = daily_mode
	var level: Dictionary = Data.level_at(index)
	if state.level.is_empty() or str(state.level.get("id", "")) != str(level["id"]):
		state.start(level, daily_mode, _today_key())
		var guard := 0
		while state.mode == "playing" and guard < 20:
			guard += 1
			state.tap(str(state.order[state.placed.size()]))
	var ch: int = int(level["chapter"])
	var info: Dictionary = Data.CHAPTERS[ch]
	var accent: Color = _c_accent() if _hc() else Color(str(info["accent"]))
	var margin := _margin(24, 24, 20, 18)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	root.add_child(_label("DAILY ANCHOR HELD" if daily_mode else "ANCHOR HELD  ·  %s" % str(info["title"]).to_upper(), 9, accent, FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))
	root.add_child(_spacer(false, 2))
	var title_lbl := _label(str(level["title"]), 27, _c_ink(), FONT_BOLD, true, HORIZONTAL_ALIGNMENT_CENTER)
	root.add_child(title_lbl)
	root.add_child(_label("\"" + str(level["clue"]) + "\"", 11, _c_muted(), FONT_ITALIC, true, HORIZONTAL_ALIGNMENT_CENTER))

	_solved_star_row = StarRow.new()
	_solved_star_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_solved_star_row.set_stars(state.stars(), 3, 16.0, _c_gold(), _c_line(), _c_card())
	root.add_child(_solved_star_row)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 20, 14, 12, true))
	root.add_child(panel)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 5)
	panel.add_child(inner)
	var star_word: String = "three" if state.stars() >= 3 else ("two" if state.stars() == 2 else "one")
	inner.add_child(_label("A %s-star anchor" % star_word.capitalize(), 17, _c_ink(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))
	var line := ""
	if state.mistakes == 0:
		line = "A clean thread. Every memory arrived in the right place."
	elif state.mistakes <= 2:
		line = "%d gentle slip%s, but every memory found its place." % [state.mistakes, "" if state.mistakes == 1 else "s"]
	else:
		line = "%d slips, and still every memory found its place. That is what anchors are for." % state.mistakes
	inner.add_child(_label(line, 10, _c_muted(), FONT_REG, true, HORIZONTAL_ALIGNMENT_CENTER))
	var count_line := "Slips: %d   ·   Anchors: %d / %d" % [state.mistakes, state.placed_count(), state.total_anchors()]
	inner.add_child(_label(count_line, 8, accent, FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))
	if daily_mode:
		inner.add_child(_label("Today's single memory is recorded. Come back tomorrow for another.", 9, _c_muted(), FONT_ITALIC, true, HORIZONTAL_ALIGNMENT_CENTER))

	_seal = RoseSeal.new()
	_seal.custom_minimum_size = Vector2(0, 146)
	_seal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(_seal)
	_seal.set_state(state.stars(), accent, _hc(), bool(meta.settings.get("reduce_motion", false)))

	root.add_child(_spacer(true))
	if not daily_mode and int(level["local"]) == Data.LEVELS_PER_CHAPTER - 1:
		root.add_child(_label("\"" + str(info["closing"]) + "\"", 12, _c_ink(), FONT_ITALIC, true, HORIZONTAL_ALIGNMENT_CENTER))
		root.add_child(_spacer(true))

	var next_text := "BACK TO TITLE"
	if daily_mode:
		next_text = "BACK TO TITLE"
	elif int(level["local"]) == Data.LEVELS_PER_CHAPTER - 1:
		next_text = "FINISH CHAPTER %02d" % (ch + 1)
	else:
		next_text = "NEXT MEMORY  ·  %02d" % (index + 2)
	_next_btn = _button(next_text, 11, true, 46.0)
	_next_btn.pressed.connect(_on_solved_next)
	root.add_child(_next_btn)
	_retry_btn = _button("READ AGAIN", 10, false, 38.0)
	_retry_btn.pressed.connect(_on_solved_retry)
	root.add_child(_retry_btn)
	_secondary_btn = _button("BACK TO TITLE" if daily_mode else "BACK TO GARDEN", 10, false, 38.0)
	_secondary_btn.pressed.connect(_show_title if daily_mode else _show_garden)
	root.add_child(_secondary_btn)
	root.add_child(_label("NO TIMER  ·  NO FAIL  ·  NO ADS  ·  OFFLINE", 7, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))


func _on_solved_next() -> void:
	_play_cue("tap")
	if _last_solved_daily:
		_show_title()
		return
	var idx: int = _last_solved_idx
	var ch: int = idx / Data.LEVELS_PER_CHAPTER
	var local: int = idx % Data.LEVELS_PER_CHAPTER
	if local == Data.LEVELS_PER_CHAPTER - 1:
		_show_chapter_complete(ch)
	else:
		_open_level(idx + 1)


func _on_solved_retry() -> void:
	_open_level(_last_solved_idx, _last_solved_daily)


# ---------------------------------------------------------------------------
# Ending
# ---------------------------------------------------------------------------

func _show_ending() -> void:
	_begin_screen("ending")
	var tier: String = Data.ending_tier(meta.total_stars())
	var accent: Color = _c_accent() if _hc() else (Color("#C9858D") if tier == "warm" else Color("#8FA98F"))
	var margin := _margin(24, 24, 18, 16)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	margin.add_child(root)
	root.add_child(_label("THE GARDEN, AFTER ALL THIS", 9, accent, FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))
	_garden_art = GardenArt.new()
	_garden_art.custom_minimum_size = Vector2(0, 218)
	_garden_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_garden_art.set_stars(_stars_array(), _hc(), bool(meta.settings.get("reduce_motion", false)))
	root.add_child(_garden_art)
	var title_lbl := _label(Data.ending_title(tier), 27, _c_ink(), FONT_BOLD, true, HORIZONTAL_ALIGNMENT_CENTER)
	title_lbl.add_theme_constant_override("line_spacing", -3)
	root.add_child(title_lbl)
	var rule_wrap := CenterContainer.new()
	root.add_child(rule_wrap)
	var rule := ColorRect.new()
	rule.color = accent
	rule.custom_minimum_size = Vector2(48, 4)
	rule_wrap.add_child(rule)
	root.add_child(_label(Data.ending_body(tier), 12, _c_ink(), FONT_REG, true, HORIZONTAL_ALIGNMENT_CENTER))
	root.add_child(_label(Data.ending_note(tier), 9, _c_muted(), FONT_ITALIC, true, HORIZONTAL_ALIGNMENT_CENTER))
	root.add_child(_spacer(true))
	var stats_panel := PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 16, 12, 7, true))
	root.add_child(stats_panel)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	stats_panel.add_child(stats)
	stats.add_child(_label("ANCHORS  %d / 36" % meta.completed_count(), 9, _c_ink(), FONT_BOLD))
	stats.add_child(_spacer(true, 0))
	stats.add_child(_label("STARS  %d / 108" % meta.total_stars(), 9, accent, FONT_BOLD))
	_primary_btn = _button("READ THE GARDEN", 11, true, 46.0)
	_primary_btn.pressed.connect(_show_garden)
	root.add_child(_primary_btn)
	_secondary_btn = _button("BACK TO TITLE", 10, false, 38.0)
	_secondary_btn.pressed.connect(_show_title)
	root.add_child(_secondary_btn)


# ---------------------------------------------------------------------------
# How to play
# ---------------------------------------------------------------------------

func _show_how_to() -> void:
	_begin_screen("howto")
	var margin := _margin(18, 18, 14, 14)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	var top := HBoxContainer.new()
	root.add_child(top)
	_back_btn = _compact_button("<  BACK", 82, 32)
	_back_btn.pressed.connect(_show_title)
	top.add_child(_back_btn)
	root.add_child(_label("HOW TO PLAY", 27, _c_ink(), FONT_BOLD, false))
	root.add_child(_label("READ  ·  TAP  ·  ANCHOR", 8, _c_sage(), FONT_BOLD, false))
	var rule := ColorRect.new()
	rule.color = _c_accent()
	rule.custom_minimum_size = Vector2(46, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	root.add_child(rule)
	root.add_child(_label("Mira remembers her day in small pieces. Each clue tells you the order of a few ordinary things. Thread them back, one anchor at a time.", 11, _c_ink(), FONT_REG, true))

	var steps := [
		["1", "READ THE SMALL CLUE", "The soft card at the top tells you which object comes first, next, and last. Words like first, then, after and before are the whole map."],
		["2", "TAP THE NEXT MEMORY", "Tap objects around the circle in the order the clue describes. Each correct tap adds a bead to the thread and lights the path."],
		["3", "SLIPS ONLY COST STARS", "A wrong tap is just a slip: the thread stays in place. Zero slips earns 3 stars, one or two earns 2, more earns 1. There is no timer and no way to fail."],
		["4", "A ROOM OPENS GENTLY", "Hold all six memories in a room to open the next room. Your progress, stars and settings stay on this device only, and you can replay any memory as often as you like."],
	]
	for st in steps:
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 17, 11, 8, true))
		root.add_child(panel)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		panel.add_child(row)
		var num := _label(str(st[0]), 22, _c_accent(), FONT_BOLD, false)
		num.custom_minimum_size = Vector2(24, 0)
		row.add_child(num)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(col)
		col.add_child(_label(str(st[1]), 10, _c_ink(), FONT_BOLD))
		col.add_child(_label(str(st[2]), 9, _c_muted(), FONT_REG, true))
	root.add_child(_spacer(true))
	root.add_child(_label("A gentle work of fiction about memory. Not medical advice. No network, ads, accounts, purchases or subscriptions.", 8, _c_muted(), FONT_ITALIC, true, HORIZONTAL_ALIGNMENT_CENTER))
	_primary_btn = _button("BACK TO TITLE", 11, true, 42.0)
	_primary_btn.pressed.connect(_show_title)
	root.add_child(_primary_btn)


# ---------------------------------------------------------------------------
# Settings
# ---------------------------------------------------------------------------

func _show_settings() -> void:
	_begin_screen("settings")
	var margin := _margin(18, 18, 14, 14)
	_screen_root.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 9)
	margin.add_child(root)
	var top := HBoxContainer.new()
	root.add_child(top)
	_back_btn = _compact_button("<  TITLE", 82, 32)
	_back_btn.pressed.connect(_show_title)
	top.add_child(_back_btn)
	root.add_child(_label("SETTINGS", 27, _c_ink(), FONT_BOLD, false))
	root.add_child(_label("A quiet game should fit the person playing it.", 11, _c_muted(), FONT_ITALIC, false))
	var rule := ColorRect.new()
	rule.color = _c_accent()
	rule.custom_minimum_size = Vector2(46, 4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	root.add_child(rule)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 18, 12, 9, true))
	root.add_child(panel)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 7)
	panel.add_child(inner)
	_settings_toggle_buttons = {}
	var rows := [
		["sound", "GENTLE SOUNDS", "Soft taps, chimes and slips."],
		["high_contrast", "HIGH CONTRAST", "Black background, bold yellow and white."],
		["reduce_motion", "REDUCE MOTION", "Still rose, no swaying or bobbing."],
	]
	for r in rows:
		var key: String = str(r[0])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		inner.add_child(row)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 1)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(col)
		col.add_child(_label(str(r[1]), 10, _c_ink(), FONT_BOLD))
		col.add_child(_label(str(r[2]), 8, _c_muted(), FONT_REG, true))
		var on: bool = bool(meta.settings.get(key, false))
		var tb := _button("ON" if on else "OFF", 9, on, 34.0, 17)
		tb.size_flags_horizontal = Control.SIZE_SHRINK_END
		tb.custom_minimum_size = Vector2(64, 34)
		tb.pressed.connect(_toggle_setting.bind(key))
		row.add_child(tb)
		_settings_toggle_buttons[key] = tb

	var data_panel := PanelContainer.new()
	data_panel.add_theme_stylebox_override("panel", _sb(_c_soft(), _c_line(), 1, 18, 12, 9, false))
	root.add_child(data_panel)
	var dbox := VBoxContainer.new()
	dbox.add_theme_constant_override("separation", 4)
	data_panel.add_child(dbox)
	dbox.add_child(_label("LOCAL & PRIVATE", 9, _c_sage(), FONT_BOLD))
	dbox.add_child(_label("Progress: %d of 36 anchors · %d of 108 stars\nStored only on this device. Nothing is uploaded; no account is needed." % [meta.completed_count(), meta.total_stars()], 9, _c_muted(), FONT_REG, true))

	root.add_child(_spacer(true))
	_primary_btn = _button("BACK TO TITLE", 11, true, 44.0)
	_primary_btn.pressed.connect(_show_title)
	root.add_child(_primary_btn)
	var reset_btn := _button("RESET ALL PROGRESS", 9, false, 36.0)
	reset_btn.add_theme_color_override("font_color", _c_accent())
	reset_btn.pressed.connect(_show_reset_confirm)
	root.add_child(reset_btn)
	root.add_child(_label(VERSION_LINE + " · Made for iPhone and iPad", 7, _c_muted(), FONT_BOLD, false, HORIZONTAL_ALIGNMENT_CENTER))


func _toggle_setting(key: String) -> void:
	_play_cue("tap")
	meta.set_setting(key, not bool(meta.settings.get(key, false)))
	_show_settings()


func _show_reset_confirm() -> void:
	_clear_children(_overlay_root)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.06, 0.06, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_root.add_child(center)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	center.add_child(margin)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _sb(_c_card(), _c_line(), 1, 22, 16, 14, true))
	margin.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_label("RESET YOUR GARDEN?", 17, _c_ink(), FONT_BOLD, true, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("This clears all 36 anchors, every star and today's daily result on this device. It cannot be undone.", 10, _c_muted(), FONT_REG, true, HORIZONTAL_ALIGNMENT_CENTER))
	_reset_no_btn = _button("KEEP MY GARDEN", 10, true, 42.0)
	_reset_no_btn.pressed.connect(_on_reset_cancelled)
	box.add_child(_reset_no_btn)
	_reset_yes_btn = _button("RESET EVERYTHING", 10, false, 38.0)
	_reset_yes_btn.add_theme_color_override("font_color", _c_accent())
	_reset_yes_btn.pressed.connect(_on_reset_confirmed)
	box.add_child(_reset_yes_btn)


func _on_reset_cancelled() -> void:
	_play_cue("tap")
	_clear_children(_overlay_root)


func _on_reset_confirmed() -> void:
	_play_cue("tap")
	meta.reset_all()
	_clear_children(_overlay_root)
	_show_title()
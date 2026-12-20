extends SceneTree

# Deterministic screenshot driver for Echoes: Still Here.
# Usage: STILL_HERE_SHOT_DIR=... xvfb-run ... godot --path . --resolution 720x1280 -s res://scripts/capture_shots.gd -- --capture

const Data = preload("res://scripts/data.gd")

var main
var out_dir: String = ""
var shot_count: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _run() -> void:
	out_dir = OS.get_environment("STILL_HERE_SHOT_DIR")
	if out_dir.is_empty():
		out_dir = ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var save_path := "user://capture_still_here_save.json"
	var abs_save := ProjectSettings.globalize_path(save_path)
	if FileAccess.file_exists(abs_save):
		DirAccess.remove_absolute(abs_save)
	OS.set_environment("STILL_HERE_SAVE", save_path)
	var scene = load("res://scenes/Studio.tscn").instantiate()
	main = scene
	get_root().add_child(scene)
	await _frames(4)
	main.meta.set_setting("sound", false)
	main.meta.set_setting("reduce_motion", true)
	main.meta.set_setting("high_contrast", false)
	main.meta.save_file()

	await _shot("01_title.png")

	main.meta.set_setting("high_contrast", true)
	main._show_title()
	await _frames(2)
	await _shot("02_title_high_contrast.png")
	main.meta.set_setting("high_contrast", false)
	main._show_title()
	await _frames(2)

	main._show_chapter_card(0)
	await _frames(2)
	await _shot("03_chapter1_card.png")

	# Level 1: clean 3-star solve.
	main._open_level(0)
	await _frames(2)
	await _shot("04_level1_start.png")
	main._board.tap_object(str(main.state.order[0]))
	await _frames(2)
	await _shot("05_level1_one_anchor.png")
	main._board.tap_object(str(main.state.order[1]))
	await _frames(2)
	await _shot("06_level1_two_anchors.png")
	main._board.tap_object(str(main.state.order[2]))
	await _frames(3)
	await _shot("07_level1_solved_three_stars.png")

	# Level 2: one visible slip, then solve with two stars.
	main._open_level(1)
	await _frames(2)
	var wrong2: String = _first_distractor(1)
	main._board.tap_object(wrong2)
	await _frames(1)
	await _shot("08_level2_wrong_tap.png")
	main._board.tap_object(wrong2)
	await _frames(1)
	for oid in main.state.order.duplicate():
		main._board.tap_object(str(oid))
		await _frames(1)
	await _frames(2)
	await _shot("09_level2_solved_two_stars.png")

	# Level 3: mid-thread.
	main._open_level(2)
	await _frames(2)
	main._board.tap_object(str(main.state.order[0]))
	await _frames(1)
	main._board.tap_object(str(main.state.order[1]))
	await _frames(2)
	await _shot("10_level3_mid_thread.png")

	# Level 6: four of five anchors placed.
	main.meta.record_level("1_3", 0)
	main.meta.record_level("1_4", 0)
	main.meta.record_level("1_5", 0)
	main._open_level(5)
	await _frames(2)
	for k in range(4):
		main._board.tap_object(str(main.state.order[k]))
		await _frames(1)
	await _frames(1)
	await _shot("11_level6_four_anchors.png")

	# Finish level 6 -> chapter complete.
	main._board.tap_object(str(main.state.order[4]))
	await _frames(2)
	if main.current_screen == "solved":
		main._next_btn.pressed.emit()
		await _frames(2)
	await _shot("12_chapter1_complete.png")

	# Give chapter 2 partial progress for the garden and chapter card views.
	for lid in ["2_1", "2_2", "2_3", "2_4"]:
		main.meta.record_level(str(lid), 0)
	main._show_garden()
	await _frames(2)
	await _shot("13_garden_progress.png")

	main._show_chapter_card(1)
	await _frames(2)
	await _shot("14_chapter2_card.png")

	# Chapter 3 (Kitchen Hands) mid-thread; chapter 2 is completed in the fixture.
	main.meta.record_level("2_5", 0)
	main.meta.record_level("2_6", 0)
	main._open_level(12)
	await _frames(2)
	main._board.tap_object(str(main.state.order[0]))
	await _frames(1)
	main._board.tap_object(str(main.state.order[1]))
	await _frames(2)
	await _shot("15_level13_kitchen_mid.png")

	main._show_settings()
	await _frames(2)
	await _shot("16_settings.png")

	main._show_how_to()
	await _frames(2)
	await _shot("17_how_to.png")

	# Daily anchor: deterministic fixture date, one anchor placed.
	main._open_level(Data.daily_index("2026-12-20"), true)
	await _frames(2)
	if main.current_screen == "level" and not main.state.order.is_empty():
		main._board.tap_object(str(main.state.order[0]))
		await _frames(1)
	await _shot("18_daily_anchor.png")

	# Chapter 4 (Front Door) last memory, mid-thread.
	for i in range(0, 23):
		main.meta.record_level(str(Data.level_at(i)["id"]), 0)
	main._open_level(23)
	await _frames(2)
	if main.current_screen == "level":
		main._board.tap_object(str(main.state.order[0]))
		await _frames(1)
		main._board.tap_object(str(main.state.order[1]))
		await _frames(2)
	await _shot("19_level24_door_mid.png")

	# Chapter 5 (Evening Room) rose memory, mid-thread.
	for i in range(0, 32):
		main.meta.record_level(str(Data.level_at(i)["id"]), 0)
	main._open_level(32)
	await _frames(2)
	if main.current_screen == "level":
		main._board.tap_object(str(main.state.order[0]))
		await _frames(1)
		main._board.tap_object(str(main.state.order[1]))
		await _frames(2)
	await _shot("20_level33_rose_mid.png")

	# Full warm ending and completed title.
	for i in range(0, 36):
		main.meta.record_level(str(Data.level_at(i)["id"]), 0)
	main.meta.save_file()
	main._show_ending()
	await _frames(2)
	await _shot("21_ending_warm.png")

	main._show_title()
	await _frames(2)
	await _shot("22_title_complete.png")

	if FileAccess.file_exists(abs_save):
		DirAccess.remove_absolute(abs_save)
	print("CAPTURE DONE %d shots in %s" % [shot_count, out_dir])
	quit(0)


func _first_distractor(index: int) -> String:
	var lv: Dictionary = Data.level_at(index)
	for oid in lv["objects"]:
		if not lv["order"].has(str(oid)):
			return str(oid)
	return str(lv["objects"][0])


func _shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_root().get_texture().get_image()
	var path := out_dir.path_join(filename)
	var err := img.save_png(path)
	if err != OK:
		push_error("failed to save " + path)
	else:
		shot_count += 1
		print("shot", filename, img.get_width(), "x", img.get_height())
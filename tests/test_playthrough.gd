extends SceneTree

# Full UI playthrough for Echoes: Still Here:
# 36 levels across 6 chapters, varied slips, chapter cards, ending, daily,
# replay, clear-thread, settings, high contrast, reset confirmation, how-to.
# Run: godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd

const Data = preload("res://scripts/data.gd")

var checks: int = 0
var failures: int = 0
var main


func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("FAIL: " + msg)


func _frames(n: int = 1) -> void:
	for i in range(n):
		await process_frame


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var save_path := "user://test_playthrough_still_save.json"
	var abs_save := ProjectSettings.globalize_path(save_path)
	if FileAccess.file_exists(abs_save):
		DirAccess.remove_absolute(abs_save)
	OS.set_environment("STILL_HERE_SAVE", save_path)
	var scene = load("res://scenes/Studio.tscn").instantiate()
	main = scene
	get_root().add_child(scene)
	await _frames(3)
	main.meta.set_setting("sound", false)
	main.meta.set_setting("reduce_motion", true)
	main.meta.set_setting("high_contrast", false)
	main._show_title()
	await _frames(1)

	check(main.current_screen == "title", "starts on title")
	check(main._start_btn != null and main._start_btn.text.contains("BEGIN"), "fresh start button begins chapter 1")
	check(main._daily_btn != null and not main._daily_btn.text.contains("DONE TODAY"), "fresh daily available")
	check(main._garden_btn.text.contains("0 / 36"), "title garden count 0")
	for cue in ["tap", "slip", "hold", "chapter", "complete"]:
		check(ResourceLoader.exists("res://assets/audio/%s.wav" % cue), "audio cue exists: " + cue)

	# How-to from title, then back.
	main._howto_btn.pressed.emit()
	await _frames(1)
	check(main.current_screen == "howto", "how-to opens")
	check(main._back_btn != null, "how-to has back")
	main._back_btn.pressed.emit()
	await _frames(1)
	check(main.current_screen == "title", "how-to back returns to title")

	# Enter chapter 1 from title.
	main._start_btn.pressed.emit()
	await _frames(1)
	check(main.current_screen == "chapter" and main._chapter_idx == 0, "title start opens chapter 1")
	check(main._level_buttons.size() == 6, "chapter 1 lists six memories")
	check(not main._level_buttons[0].disabled, "level 1 open")
	check(main._level_buttons[1].disabled, "level 2 locked at first")
	main._level_buttons[0].pressed.emit()
	await _frames(2)
	check(main.current_screen == "level" and main._board != null, "level 1 board opens")

	var expected_stars: Dictionary = {}
	var mistakes_by_idx := {0: 0, 1: 1, 2: 2, 3: 3}
	for idx in range(36):
		var lv: Dictionary = Data.level_at(idx)
		check(main.current_screen == "level", "on level screen for idx %d" % idx)
		check(int(main.state.level["index"]) == idx, "state level index %d" % idx)
		check(main._board != null, "board exists on idx %d" % idx)
		var want_mistakes: int = int(mistakes_by_idx.get(idx, 0))
		if want_mistakes > 0:
			var wrong_id := ""
			for oid in lv["objects"]:
				if not lv["order"].has(str(oid)):
					wrong_id = str(oid)
					break
			check(wrong_id != "", "distractor available idx %d" % idx)
			for k in range(want_mistakes):
				main._board.tap_object(wrong_id)
				await _frames(1)
				check(main.current_screen == "level", "wrong tap stays on level idx %d" % idx)
				check(main.state.mistakes == k + 1, "mistake count %d on idx %d" % [k + 1, idx])
				check(main._status_lbl.text.contains("Not that one"), "wrong tap shows gentle status idx %d" % idx)
			check(main._mistakes_lbl.text.contains(str(want_mistakes)), "slip label updates idx %d" % idx)
		var order: Array = lv["order"]
		for k in range(order.size()):
			main._board.tap_object(str(order[k]))
			await _frames(1)
			if k < order.size() - 1:
				check(main.current_screen == "level", "correct tap stays on level idx %d step %d" % [idx, k])
				check(main.state.placed_count() == k + 1, "placed prefix after step %d idx %d" % [k, idx])
				check(main._clear_btn.visible, "clear visible with partial thread idx %d" % idx)
			else:
				check(main.current_screen == "solved", "last tap opens solved screen idx %d" % idx)
		var stars_wanted: int = Data.stars_for_mistakes(want_mistakes)
		expected_stars[str(lv["id"])] = stars_wanted
		check(main.current_screen == "solved", "solved screen for idx %d" % idx)
		check(main._solved_star_row != null and main._solved_star_row.stars == stars_wanted, "solved stars %d for idx %d" % [stars_wanted, idx])
		check(main.meta.stars_for(str(lv["id"])) == stars_wanted, "meta stored stars idx %d" % idx)
		check(main._next_btn != null, "solved has next button idx %d" % idx)
		var before_next := idx
		main._next_btn.pressed.emit()
		await _frames(2)
		if idx % 6 < 5:
			check(main.current_screen == "level", "next opens next level after idx %d" % before_next)
			check(int(main.state.level["index"]) == idx + 1, "next level index %d" % (idx + 1))
		else:
			var ch: int = idx / 6
			check(main.current_screen == "chapter_complete", "last in chapter opens chapter complete ch %d" % ch)
			check(main.meta.chapter_completed(ch), "chapter %d complete in meta" % ch)
			check(main._primary_btn != null, "chapter complete primary exists")
			var primary_text: String = main._primary_btn.text
			main._primary_btn.pressed.emit()
			await _frames(2)
			if ch < 5:
				check(main.current_screen == "chapter" and main._chapter_idx == ch + 1, "chapter complete continues to next chapter")
				check(main.meta.chapter_unlocked(ch + 1), "next chapter unlocked ch %d" % (ch + 1))
				check(main._level_buttons.size() == 6 and not main._level_buttons[0].disabled, "next chapter first memory open")
				main._level_buttons[0].pressed.emit()
				await _frames(2)
			else:
				check(main.current_screen == "ending", "final chapter complete opens ending")
				check(primary_text.contains("SEE WHAT STAYS"), "final chapter button mentions ending")

	check(main.current_screen == "ending", "ending reached after 36 levels")
	check(main.meta.completed_count() == 36, "meta completed 36")
	var total_stars: int = 0
	for lid in expected_stars.keys():
		total_stars += int(expected_stars[lid])
	check(main.meta.total_stars() == total_stars, "meta total stars matches expected %d" % total_stars)
	check(total_stars == 104, "varied run total is 104 stars")
	check(Data.ending_tier(total_stars) == "warm", "varied run reaches warm ending")
	check(main._garden_art != null, "ending shows garden art")
	check(main._primary_btn.text == "READ THE GARDEN", "ending primary goes to garden")
	main._primary_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "garden", "ending to garden")
	check(main._garden_art != null, "garden shows wreath")
	check(main._chapter_buttons.size() == 6, "garden has six chapter buttons")
	var all_enabled := true
	for b in main._chapter_buttons:
		if b.disabled:
			all_enabled = false
	check(all_enabled, "all chapter buttons enabled after full run")

	# Replay level 1 and exercise clear-thread and retry.
	main._chapter_buttons[0].pressed.emit()
	await _frames(1)
	check(main.current_screen == "chapter" and main._chapter_idx == 0, "garden chapter button opens chapter")
	check(main._level_buttons[0].text.contains("HELD"), "completed level shows held")
	main._level_buttons[0].pressed.emit()
	await _frames(2)
	check(main.current_screen == "level", "completed level replays")
	var lv0: Dictionary = Data.level_at(0)
	main._board.tap_object(str(lv0["order"][0]))
	await _frames(1)
	check(main.state.placed_count() == 1 and main._clear_btn.visible, "partial thread + clear visible")
	main._clear_btn.pressed.emit()
	await _frames(1)
	check(main.state.placed_count() == 0 and main.state.mistakes == 0, "clear resets puzzle")
	check(not main._clear_btn.visible, "clear hides after reset")
	check(main._status_lbl.text.contains("Tap the next"), "status resets after clear")
	for oid in lv0["order"]:
		main._board.tap_object(str(oid))
		await _frames(1)
	check(main.current_screen == "solved" and main._solved_star_row.stars == 3, "replay solves with 3 stars")
	main._retry_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "level" and main.state.placed_count() == 0, "read again reopens level")
	check(main.meta.stars_for("1_1") == 3, "replay does not downgrade best")

	# Daily anchor.
	main._show_title()
	await _frames(1)
	main._daily_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "level" and main._daily_mode, "daily opens as daily level")
	check(main._back_btn.text.contains("TITLE"), "daily back says title")
	var dlv: Dictionary = main.state.level
	check(int(dlv["index"]) == Data.daily_index(main._today_key()), "daily picks deterministic level")
	for oid in dlv["order"]:
		main._board.tap_object(str(oid))
		await _frames(1)
	check(main.current_screen == "solved" and main._last_solved_daily, "daily solved screen")
	check(main.meta.daily_done_on(main._today_key()), "daily completion saved")
	main._next_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "title", "daily next returns to title")
	check(main._daily_btn.text.contains("DONE TODAY"), "title daily shows done today")
	# Daily shouldn't change main level best (already 3 stars anyway) and can be replayed.
	main._daily_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "level" and main._daily_mode, "daily can be replayed")
	main._back_btn.pressed.emit()
	await _frames(1)
	check(main.current_screen == "title", "daily back returns to title")

	# Settings: toggles persist and rebuild the screen.
	main._settings_btn.pressed.emit()
	await _frames(1)
	check(main.current_screen == "settings", "settings opens")
	check(main._settings_toggle_buttons.size() == 3, "three settings toggles")
	check(main._settings_toggle_buttons["sound"].text == "OFF", "sound currently off")
	main._settings_toggle_buttons["high_contrast"].pressed.emit()
	await _frames(2)
	check(main.current_screen == "settings", "settings rebuilds on contrast toggle")
	check(main.meta.settings["high_contrast"] == true, "high contrast saved on")
	check(main._c_bg() == Color("#000000"), "high contrast background black")
	check(main._settings_toggle_buttons["high_contrast"].text == "ON", "high contrast button says ON")
	var rm_before: bool = bool(main.meta.settings["reduce_motion"])
	main._settings_toggle_buttons["reduce_motion"].pressed.emit()
	await _frames(2)
	check(main.meta.settings["reduce_motion"] == (not rm_before), "reduce motion toggles and saves")
	main._settings_toggle_buttons["sound"].pressed.emit()
	await _frames(2)
	check(main.meta.settings["sound"] == true, "sound toggled on")

	# Reset confirmation: cancel first, then confirm.
	main._show_reset_confirm()
	await _frames(1)
	check(main._reset_no_btn != null and main._reset_yes_btn != null, "reset confirmation buttons")
	main._reset_no_btn.pressed.emit()
	await _frames(1)
	check(main.meta.completed_count() == 36, "cancel reset keeps progress")
	main._show_reset_confirm()
	await _frames(1)
	main._reset_yes_btn.pressed.emit()
	await _frames(2)
	check(main.current_screen == "title", "reset returns to title")
	check(main.meta.completed_count() == 0 and main.meta.total_stars() == 0, "reset clears progress")
	check(main.meta.daily_done == "", "reset clears daily")
	check(main.meta.settings["high_contrast"] == true, "reset keeps settings")
	check(main._start_btn.text.contains("BEGIN"), "reset title reset to begin")
	check(main._garden_btn.text.contains("0 / 36"), "reset title garden count 0")

	# Locked chapter redirects to garden; locked level refuses to open.
	main._show_chapter_card(2)
	await _frames(1)
	check(main.current_screen == "garden", "locked chapter redirects to garden")
	check(main._chapter_buttons[1].disabled, "chapter 2 locked after reset")
	main._open_level(5)
	await _frames(1)
	check(main.current_screen == "garden", "locked level does not open")
	main._open_level(0)
	await _frames(2)
	check(main.current_screen == "level", "level 1 open after reset")
	main._back_btn.pressed.emit()
	await _frames(1)
	check(main.current_screen == "chapter" and main._chapter_idx == 0, "level back returns to chapter")

	# Turn high contrast back off and verify normal title.
	main.meta.set_setting("high_contrast", false)
	main._show_title()
	await _frames(1)
	check(main._c_bg() == Color("#F7F3E9"), "normal background restored")

	if FileAccess.file_exists(abs_save):
		DirAccess.remove_absolute(abs_save)
	if failures > 0:
		print("PLAYTHROUGH FAIL %d checks, %d failures" % [checks, failures])
		quit(1)
	else:
		print("PLAYTHROUGH PASS %d checks, 0 failures" % checks)
		quit(0)
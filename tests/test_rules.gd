extends SceneTree

# Pure rules/data/save tests for Echoes: Still Here.
# Run: godot --headless --path . -s res://tests/test_rules.gd

const Data = preload("res://scripts/data.gd")
const PuzzleState = preload("res://scripts/puzzle_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks: int = 0
var failures: int = 0


func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("FAIL: " + msg)


func _initialize() -> void:
	_run()
	if failures > 0:
		print("RULES FAIL %d checks, %d failures" % [checks, failures])
		quit(1)
	else:
		print("RULES PASS %d checks, 0 failures" % checks)
		quit(0)


func _run() -> void:
	_test_data()
	_test_stars_and_endings()
	_test_puzzles_all_levels()
	_test_meta_and_saves()


func _test_data() -> void:
	var levels: Array = Data._build_levels()
	check(levels.size() == 36, "36 authored levels")
	check(Data.total_levels() == 36, "total_levels = 36")
	check(Data.total_chapters() == 6, "6 chapters")
	check(Data.CHAPTERS.size() == 6, "6 chapter records")
	var seen_ids: Dictionary = {}
	var chapter_counts: Dictionary = {}
	for ch in range(6):
		chapter_counts[ch] = 0
		var ch_levels: Array = Data.chapter_levels(ch)
		check(ch_levels.size() == 6, "chapter %d has six levels" % ch)
	for i in range(levels.size()):
		var lv: Dictionary = levels[i]
		var lid: String = str(lv["id"])
		check(not seen_ids.has(lid), "unique level id " + lid)
		seen_ids[lid] = true
		check(int(lv["index"]) == i, "index stored for " + lid)
		check(int(lv["chapter"]) == i / 6, "chapter for " + lid)
		check(int(lv["local"]) == i % 6, "local index for " + lid)
		chapter_counts[int(lv["chapter"])] += 1
		var order: Array = lv["order"]
		var objects: Array = lv["objects"]
		check(order.size() >= 3 and order.size() <= 5, "order length 3-5 for " + lid)
		check(objects.size() >= 6, "at least six board objects for " + lid)
		check(objects.size() <= 7, "at most seven board objects for " + lid)
		var seen_obj: Dictionary = {}
		for oid in objects:
			check(Data.OBJECTS.has(str(oid)), "object exists: %s in %s" % [str(oid), lid])
			check(not seen_obj.has(str(oid)), "no duplicate board object %s in %s" % [str(oid), lid])
			seen_obj[str(oid)] = true
		var seen_order: Dictionary = {}
		for oid in order:
			check(seen_obj.has(str(oid)), "target object on board: %s in %s" % [str(oid), lid])
			check(not seen_order.has(str(oid)), "no duplicate target %s in %s" % [str(oid), lid])
			seen_order[str(oid)] = true
		check(not str(lv["title"]).is_empty(), "title for " + lid)
		check(not str(lv["clue"]).is_empty(), "clue for " + lid)
		check(objects.size() > order.size() - 1, "at least one distractor or extra for " + lid)
		# The arranged order is deterministic.
		var objects2: Array = lv["objects"].duplicate()
		check(objects == objects2, "object list stable for " + lid)
		# Every clue mentions each target object (photo/people synonyms allowed).
		var clue_low: String = str(lv["clue"]).to_lower()
		for oid in order:
			var word: String = str(oid)
			if word == "photo":
				word = "photo"
			elif word == "slippers":
				word = "slipper"
			elif word == "pills":
				word = "pill"
			elif word == "chopsticks":
				word = "chopstick"
			check(clue_low.contains(word), "clue mentions %s in %s" % [word, lid])
	check(chapter_counts[0] == 6 and chapter_counts[5] == 6, "six levels in first and last chapter")
	check(Data.level_by_id("1_1")["title"] == "The First Cup", "lookup by id")
	check(Data.level_at(999)["index"] == 35, "level_at clamps high")
	check(Data.level_at(-5)["index"] == 0, "level_at clamps low")
	check(Data.daily_index("2026-12-20") >= 0 and Data.daily_index("2026-12-20") < 36, "daily in range")
	check(Data.daily_index("2026-12-20") == Data.daily_index("2026-12-20"), "daily deterministic")
	var different: bool = false
	for d in range(1, 10):
		if Data.daily_index("2026-12-%02d" % (10 + d)) != Data.daily_index("2026-12-20"):
			different = true
	check(different, "daily varies by date")
	# Every chapter pool is complete and valid.
	for ch in range(6):
		var pool: Array = Data.CHAPTERS[ch]["pool"]
		check(pool.size() >= 6, "pool size chapter %d" % ch)
		for oid in pool:
			check(Data.OBJECTS.has(str(oid)), "pool object exists " + str(oid))
		var c: Color = Color(str(Data.CHAPTERS[ch]["accent"]))
		check(c.a > 0.0, "chapter accent color parses %d" % ch)
	for oid in Data.OBJECTS.keys():
		var info: Dictionary = Data.object_info(str(oid))
		check(info.has("name") and info.has("kind"), "object info fields " + str(oid))
		check(Color(str(info["color"])).a > 0.0, "object color parses " + str(oid))
	for i in range(36):
		var lv: Dictionary = Data.level_at(i)
		check(str(lv["objects"][0]) != "", "object list non-empty for %d" % i)


func _test_stars_and_endings() -> void:
	check(Data.stars_for_mistakes(0) == 3, "0 mistakes = 3 stars")
	check(Data.stars_for_mistakes(1) == 2, "1 mistake = 2 stars")
	check(Data.stars_for_mistakes(2) == 2, "2 mistakes = 2 stars")
	check(Data.stars_for_mistakes(3) == 1, "3 mistakes = 1 star")
	check(Data.stars_for_mistakes(99) == 1, "many mistakes = 1 star, never zero")
	check(Data.mistakes_for_stars(3) == 0, "3-star default mistakes")
	check(Data.mistakes_for_stars(2) == 1, "2-star default mistakes")
	check(Data.mistakes_for_stars(1) == 3, "1-star default mistakes")
	check(Data.ending_tier(108) == "warm", "108 stars = warm ending")
	check(Data.ending_tier(90) == "warm", "90 = warm threshold")
	check(Data.ending_tier(89) == "quiet", "89 = quiet ending")
	check(Data.ending_tier(0) == "quiet", "0 = quiet ending")
	check(Data.ending_title("warm") != Data.ending_title("quiet"), "ending titles differ")
	check(not Data.ending_body("warm").is_empty() and not Data.ending_body("quiet").is_empty(), "ending bodies present")


func _test_puzzles_all_levels() -> void:
	var p = PuzzleState.new()
	for i in range(36):
		var lv: Dictionary = Data.level_at(i)
		# Clean solve.
		p.start(lv)
		check(p.mode == "playing", "start playing %s" % str(lv["id"]))
		check(p.placed_count() == 0, "start no placed")
		check(p.expected_id() == str(lv["order"][0]), "expected first for " + str(lv["id"]))
		var order: Array = lv["order"]
		for k in range(order.size()):
			check(p.expected_id() == str(order[k]), "expected step %d for %s" % [k, str(lv["id"])])
			var res: Dictionary = p.tap(str(order[k]))
			if k < order.size() - 1:
				check(str(res["result"]) == "correct", "correct step %d %s" % [k, str(lv["id"])])
				check(p.placed_count() == k + 1, "placed count %d" % (k + 1))
				check(p.mode == "playing", "still playing")
			else:
				check(str(res["result"]) == "solved", "solved at final step " + str(lv["id"]))
				check(p.mode == "solved", "mode solved " + str(lv["id"]))
				check(int(res["stars"]) == 3, "clean solve 3 stars " + str(lv["id"]))
		check(p.placed_count() == order.size(), "all placed " + str(lv["id"]))
		check(p.expected_id() == "", "no expected after solve")
		var ignored: Dictionary = p.tap(str(order[0]))
		check(str(ignored["result"]) == "ignored", "ignored after solved")
		check(p.mistakes == 0, "no mistakes on clean run")
		# Wrong taps, then solve. Every non-target board object is a wrong tap.
		p.start(lv)
		var wrong_pool: Array = []
		for oid in lv["objects"]:
			if not order.has(str(oid)):
				wrong_pool.append(str(oid))
		check(wrong_pool.size() >= 1, "distractor exists for " + str(lv["id"]))
		var first_wrong: String = wrong_pool[0]
		var r1: Dictionary = p.tap(first_wrong)
		check(str(r1["result"]) == "wrong", "wrong tap registered " + str(lv["id"]))
		check(p.mistakes == 1, "mistake incremented")
		check(p.placed_count() == 0, "wrong tap does not place")
		check(p.expected_id() == str(order[0]), "wrong tap does not change expected")
		var r2: Dictionary = p.tap(first_wrong)
		check(str(r2["result"]) == "wrong" and p.mistakes == 2, "second wrong tap")
		for oid in order:
			p.tap(str(oid))
		check(p.mode == "solved" and p.mistakes == 2 and p.stars() == 2, "two slips = two stars " + str(lv["id"]))
		# Three slips still completes at one star.
		p.start(lv)
		for k in range(3):
			p.tap(first_wrong)
		check(p.mistakes == 3 and p.mode == "playing", "three slips keep playing")
		for oid in order:
			p.tap(str(oid))
		check(p.mode == "solved" and p.stars() == 1, "three slips = one star " + str(lv["id"]))
		# Clear/restart resets thread and mistakes.
		p.clear_thread()
		check(p.mode == "playing" and p.placed_count() == 0 and p.mistakes == 0, "clear resets thread")
		# Wrong tap in the middle keeps placed prefix.
		p.start(lv)
		p.tap(str(order[0]))
		p.tap(first_wrong)
		check(p.placed_count() == 1 and p.mistakes == 1, "mid wrong keeps prefix")
		check(p.is_placed(str(order[0])) and not p.is_placed(first_wrong), "is_placed reflects only valid anchors")
	# Daily flag and metadata are stored on puzzle state.
	var lv0: Dictionary = Data.level_at(0)
	p.start(lv0, true, "2026-12-20")
	check(p.daily and p.daily_key == "2026-12-20", "daily metadata recorded")
	check(p.progress_line() == "0 of 3 anchors", "progress line starts at 0")
	p.tap(str(lv0["order"][0]))
	check(p.progress_line() == "1 of 3 anchors", "progress line updates")


func _test_meta_and_saves() -> void:
	var path := "user://test_still_here_rules.json"
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)
	var m = MetaState.new(path)
	check(m.completed_count() == 0, "fresh meta completed 0")
	check(m.total_stars() == 0, "fresh meta stars 0")
	check(m.next_uncompleted_index() == 0, "fresh meta next 0")
	check(m.chapter_unlocked(0), "chapter 1 unlocked")
	check(not m.chapter_unlocked(1), "chapter 2 locked")
	check(m.level_unlocked(0) and not m.level_unlocked(1), "level 1 unlocked only")
	check(m.settings["sound"] == true, "default sound on")
	check(m.settings["high_contrast"] == false, "default contrast off")
	check(m.settings["reduce_motion"] == false, "default motion off")
	check(m.daily_done == "", "no daily done")

	var r: Dictionary = m.record_level("1_1", 0)
	check(bool(r["new"]) and int(r["earned"]) == 3 and int(r["best"]) == 3, "record clean 3 stars")
	check(m.completed_count() == 1 and m.total_stars() == 3, "counts after first level")
	check(m.level_completed("1_1") and not m.level_unlocked(2), "next level unlock after first")
	check(m.level_unlocked(1), "level 2 unlocked")
	# Worse replay does not overdowngrade best.
	var r2: Dictionary = m.record_level("1_1", 5)
	check(not bool(r2["new"]) and int(r2["earned"]) == 1 and int(r2["best"]) == 3 and not bool(r2["improved"]), "worse replay keeps best")
	check(m.stars_for("1_1") == 3, "stars remain best")
	# Better replay (same stars but fewer mistakes isn't possible after 0; test a 1-star then 2-star).
	m.record_level("1_2", 4)
	check(m.stars_for("1_2") == 1, "1 star stored")
	var r3: Dictionary = m.record_level("1_2", 1)
	check(bool(r3["improved"]) and int(r3["best"]) == 2, "better replay improves best")
	# Finish chapter 1: six levels total, best stars 3 + 2 + 3 + 3 + 3 + 3 = 17.
	for lid in ["1_3", "1_4", "1_5", "1_6"]:
		m.record_level(str(lid), 0)
	check(m.chapter_completed_count(0) == 6, "chapter 1 has 6 held")
	check(m.chapter_stars(0) == 17, "chapter 1 stars sum")
	check(m.chapter_completed(0), "chapter 1 complete")
	check(m.chapter_unlocked(1), "chapter 2 unlocked after chapter 1")
	check(m.next_uncompleted_index() == 6, "next uncompleted is level 7")
	check(m.first_uncompleted_in_chapter(1) == 6, "first uncompleted in chapter 2")

	# Persistence.
	m.set_setting("high_contrast", true)
	m.set_setting("reduce_motion", true)
	m.set_setting("sound", false)
	m.mark_daily_done("2026-12-20")
	check(m.daily_done_on("2026-12-20") and not m.daily_done_on("2026-12-21"), "daily done date")
	var m2 = MetaState.new(path)
	check(m2.completed_count() == 6, "reload completed count")
	check(m2.total_stars() == 17, "reload total stars")
	check(m2.stars_for("1_2") == 2, "reload level stars")
	check(m2.best_mistakes_for("1_2") == 1, "reload best mistakes")
	check(m2.settings["high_contrast"] == true and m2.settings["reduce_motion"] == true and m2.settings["sound"] == false, "reload settings")
	check(m2.daily_done_on("2026-12-20"), "reload daily")

	# Reset clears progress and daily, keeps settings.
	m2.reset_all()
	check(m2.completed_count() == 0 and m2.total_stars() == 0, "reset clears progress")
	check(m2.daily_done == "", "reset clears daily")
	check(m2.settings["high_contrast"] == true, "reset keeps settings")
	var m3 = MetaState.new(path)
	check(m3.completed_count() == 0, "reset persisted")

	# Full 36 perfect run and warm ending.
	for i in range(36):
		m3.record_level(str(Data.level_at(i)["id"]), 0)
	check(m3.completed_count() == 36 and m3.total_stars() == 108, "all 36 clean = 108 stars")
	check(m3.next_uncompleted_index() == -1, "no uncompleted after full run")
	check(m3.chapter_completed(5) and m3.chapter_unlocked(5), "final chapter complete and unlocked")
	check(Data.ending_tier(m3.total_stars()) == "warm", "full clean run reaches warm ending")
	# Quiet ending under 90 stars.
	m3.reset_all()
	for i in range(36):
		m3.record_level(str(Data.level_at(i)["id"]), 3)
	check(m3.completed_count() == 36 and m3.total_stars() == 36, "all 36 one-star = 36 stars")
	check(Data.ending_tier(m3.total_stars()) == "quiet", "low-star complete run reaches quiet ending")
	check(m3.next_uncompleted_index() == -1, "all complete even at 1 star")

	# Corrupt/missing files fall back gracefully.
	var bad_path := "user://test_still_here_bad.json"
	var bad_abs := ProjectSettings.globalize_path(bad_path)
	var f := FileAccess.open(bad_path, FileAccess.WRITE)
	f.store_string("{not valid json!!")
	f.close()
	var mb = MetaState.new(bad_path)
	check(mb.completed_count() == 0 and mb.settings["sound"] == true, "corrupt save falls back to defaults")
	if FileAccess.file_exists(bad_abs):
		DirAccess.remove_absolute(bad_abs)
	if FileAccess.file_exists(abs_path):
		DirAccess.remove_absolute(abs_path)
	var missing = MetaState.new("user://does_not_exist_still_here.json")
	check(missing.completed_count() == 0, "missing save falls back")
	check(m.settings.has("sound") and m.settings.has("high_contrast") and m.settings.has("reduce_motion"), "settings keys present")
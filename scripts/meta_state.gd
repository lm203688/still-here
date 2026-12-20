extends RefCounted

# Local-only progress and settings for Echoes: Still Here.
# Stored as JSON under user://; no network, accounts, analytics or ads.

const Data = preload("res://scripts/data.gd")
const DEFAULT_PATH := "user://still_here_save.json"

var path: String = DEFAULT_PATH
var levels: Dictionary = {}  # level id -> {"stars": int, "best_mistakes": int}
var daily_done: String = ""
var settings: Dictionary = {
	"sound": true,
	"high_contrast": false,
	"reduce_motion": false,
}


func _init(save_path: String = "") -> void:
	path = save_path if not save_path.is_empty() else DEFAULT_PATH
	load_file()


func load_file() -> void:
	levels = {}
	daily_done = ""
	settings = {"sound": true, "high_contrast": false, "reduce_motion": false}
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var raw: String = f.get_as_text()
	f.close()
	var parser := JSON.new()
	if parser.parse(raw) != OK:
		return
	var parsed = parser.data
	if not (parsed is Dictionary):
		return
	var root: Dictionary = parsed
	var raw_levels = root.get("levels", {})
	if raw_levels is Dictionary:
		for k in raw_levels.keys():
			var v = raw_levels[k]
			if not (v is Dictionary):
				continue
			var st: int = clampi(int(v.get("stars", 0)), 0, 3)
			if st <= 0:
				continue
			levels[str(k)] = {
				"stars": st,
				"best_mistakes": maxi(0, int(v.get("best_mistakes", Data.mistakes_for_stars(st)))),
			}
	daily_done = str(root.get("daily_done", ""))
	var raw_settings = root.get("settings", {})
	if raw_settings is Dictionary:
		for key in ["sound", "high_contrast", "reduce_motion"]:
			if raw_settings.has(key):
				settings[key] = bool(raw_settings[key])


func save_file() -> bool:
	var dir_path: String = path.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	var payload := {
		"version": 1,
		"levels": levels,
		"daily_done": daily_done,
		"settings": settings,
	}
	f.store_string(JSON.stringify(payload, "  "))
	f.close()
	return true


func set_setting(key: String, value: bool) -> void:
	if key in settings:
		settings[key] = value
		save_file()


func level_completed(level_id: String) -> bool:
	return levels.has(level_id) and int(levels[level_id].get("stars", 0)) > 0


func stars_for(level_id: String) -> int:
	if not levels.has(level_id):
		return 0
	return int(levels[level_id].get("stars", 0))


func best_mistakes_for(level_id: String) -> int:
	if not levels.has(level_id):
		return -1
	return int(levels[level_id].get("best_mistakes", 0))


func record_level(level_id: String, mistakes: int) -> Dictionary:
	var earned: int = Data.stars_for_mistakes(mistakes)
	var was_new: bool = not level_completed(level_id)
	var improved: bool = false
	var old_stars: int = stars_for(level_id)
	var old_mistakes: int = best_mistakes_for(level_id)
	if earned > old_stars or (earned == old_stars and (old_mistakes < 0 or mistakes < old_mistakes)):
		levels[level_id] = {"stars": earned, "best_mistakes": mistakes}
		improved = true
	save_file()
	return {
		"new": was_new,
		"earned": earned,
		"best": stars_for(level_id),
		"improved": improved,
	}


func completed_count() -> int:
	var n := 0
	for lv in Data._build_levels():
		if level_completed(str(lv["id"])):
			n += 1
	return n


func total_stars() -> int:
	var n := 0
	for lv in Data._build_levels():
		n += stars_for(str(lv["id"]))
	return n


func chapter_completed(chapter: int) -> bool:
	for lv in Data.chapter_levels(chapter):
		if not level_completed(str(lv["id"])):
			return false
	return true


func chapter_stars(chapter: int) -> int:
	var n := 0
	for lv in Data.chapter_levels(chapter):
		n += stars_for(str(lv["id"]))
	return n


func chapter_completed_count(chapter: int) -> int:
	var n := 0
	for lv in Data.chapter_levels(chapter):
		if level_completed(str(lv["id"])):
			n += 1
	return n


func chapter_unlocked(chapter: int) -> bool:
	if chapter <= 0:
		return true
	return chapter_completed(chapter - 1)


func level_unlocked(index: int) -> bool:
	if index <= 0:
		return true
	var prev: Dictionary = Data.level_at(index - 1)
	return level_completed(str(prev["id"]))


func next_uncompleted_index() -> int:
	var all_levels: Array = Data._build_levels()
	for i in range(all_levels.size()):
		if not level_completed(str(all_levels[i]["id"])):
			return i
	return -1


func first_uncompleted_in_chapter(chapter: int) -> int:
	for lv in Data.chapter_levels(chapter):
		if not level_completed(str(lv["id"])):
			return int(lv["index"])
	return chapter * Data.LEVELS_PER_CHAPTER


func daily_done_on(date_key: String) -> bool:
	return daily_done == date_key


func mark_daily_done(date_key: String) -> void:
	daily_done = date_key
	save_file()


func reset_all() -> void:
	levels = {}
	daily_done = ""
	save_file()
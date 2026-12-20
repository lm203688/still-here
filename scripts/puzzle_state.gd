extends RefCounted

# One puzzle session. Pure rules, no UI and no disk access.
# The player taps objects in chronological order; a wrong tap is a gentle slip
# that never resets the thread and never blocks progress. Mistakes only decide
# whether the anchor earns 3, 2 or 1 star.

const Data = preload("res://scripts/data.gd")

var level: Dictionary = {}
var order: Array = []
var placed: Array = []
var mistakes: int = 0
var mode: String = "idle"  # idle | playing | solved
var last_result: String = ""
var last_tap: String = ""
var daily: bool = false
var daily_key: String = ""


func start(level_data: Dictionary, daily_mode: bool = false, date_key: String = "") -> void:
	level = level_data
	order = level.get("order", []).duplicate()
	placed = []
	mistakes = 0
	mode = "playing"
	last_result = ""
	last_tap = ""
	daily = daily_mode
	daily_key = date_key


func restart() -> void:
	placed = []
	mistakes = 0
	mode = "playing"
	last_result = ""
	last_tap = ""


func expected_id() -> String:
	if mode != "playing":
		return ""
	if placed.size() >= order.size():
		return ""
	return str(order[placed.size()])


func total_anchors() -> int:
	return order.size()


func placed_count() -> int:
	return placed.size()


func is_placed(object_id: String) -> bool:
	return placed.has(object_id)


func progress_line() -> String:
	return "%d of %d anchors" % [placed.size(), order.size()]


func stars() -> int:
	return Data.stars_for_mistakes(mistakes)


func tap(object_id: String) -> Dictionary:
	if mode != "playing":
		return {"result": "ignored", "placed": placed.size(), "mistakes": mistakes}
	last_tap = object_id
	if object_id == expected_id():
		placed.append(object_id)
		if placed.size() >= order.size():
			mode = "solved"
			last_result = "solved"
			return {
				"result": "solved",
				"placed": placed.size(),
				"total": order.size(),
				"mistakes": mistakes,
				"stars": stars(),
			}
		last_result = "correct"
		return {"result": "correct", "placed": placed.size(), "total": order.size()}
	mistakes += 1
	last_result = "wrong"
	return {"result": "wrong", "placed": placed.size(), "total": order.size(), "mistakes": mistakes}


func clear_thread() -> void:
	restart()
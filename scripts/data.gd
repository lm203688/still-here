extends RefCounted

# Echoes: Still Here — authored content and deterministic helpers.
# 6 chapters x 6 memory anchors = 36 levels. Every level has a unique order.

const SAVE_ENV := "STILL_HERE_SAVE"
const TOTAL_CHAPTERS := 6
const LEVELS_PER_CHAPTER := 6
const MAX_STARS := 108
const WARM_ENDING_STARS := 90

const OBJECTS := {
	"cup": {"name": "cup", "kind": "cup", "color": "#C9858D"},
	"kettle": {"name": "kettle", "kind": "kettle", "color": "#8FA98F"},
	"spoon": {"name": "spoon", "kind": "spoon", "color": "#B58B6A"},
	"pills": {"name": "pills", "kind": "pills", "color": "#7FA6A0"},
	"napkin": {"name": "napkin", "kind": "napkin", "color": "#D8B26E"},
	"window": {"name": "window", "kind": "window", "color": "#7B9CB3"},
	"shoes": {"name": "shoes", "kind": "shoe", "color": "#9B6B5A"},
	"coat": {"name": "coat", "kind": "coat", "color": "#7E8E74"},
	"key": {"name": "key", "kind": "key", "color": "#C09A4E"},
	"umbrella": {"name": "umbrella", "kind": "umbrella", "color": "#718C9E"},
	"mirror": {"name": "mirror", "kind": "mirror", "color": "#A9949A"},
	"lamp": {"name": "lamp", "kind": "lamp", "color": "#D5A45C"},
	"bowl": {"name": "bowl", "kind": "bowl", "color": "#7E93A8"},
	"chopsticks": {"name": "chopsticks", "kind": "chopsticks", "color": "#A87B57"},
	"teapot": {"name": "teapot", "kind": "teapot", "color": "#889E86"},
	"towel": {"name": "towel", "kind": "towel", "color": "#C7A1A0"},
	"jar": {"name": "jar", "kind": "jar", "color": "#C7A764"},
	"timer": {"name": "timer", "kind": "timer", "color": "#B8876B"},
	"slippers": {"name": "slippers", "kind": "slipper", "color": "#B58B8B"},
	"bag": {"name": "bag", "kind": "bag", "color": "#927A62"},
	"letter": {"name": "letter", "kind": "letter", "color": "#C9A66B"},
	"stamp": {"name": "stamp", "kind": "stamp", "color": "#83A0A6"},
	"bell": {"name": "bell", "kind": "bell", "color": "#C19655"},
	"mat": {"name": "mat", "kind": "mat", "color": "#A58F73"},
	"radio": {"name": "radio", "kind": "radio", "color": "#7A8C84"},
	"shawl": {"name": "shawl", "kind": "shawl", "color": "#B5838F"},
	"photo": {"name": "photo", "kind": "photo", "color": "#9A8A73"},
	"clock": {"name": "clock", "kind": "clock", "color": "#8D8377"},
	"rose": {"name": "rose", "kind": "rose", "color": "#C9858D"},
	"curtain": {"name": "curtain", "kind": "curtain", "color": "#8CA09A"},
	"candle": {"name": "candle", "kind": "candle", "color": "#D4A95F"},
	"book": {"name": "book", "kind": "book", "color": "#8B7D6B"},
}

const CHAPTERS := [
	{
		"id": "morning", "number": "01", "title": "Morning Table", "subtitle": "The day begins with small things",
		"epigraph": "The day begins with small things. A cup. A kettle. Light on the sill.",
		"closing": "The morning holds together now, one small thing after another.",
		"pool": ["cup", "kettle", "spoon", "pills", "napkin", "window"],
		"accent": "#C9858D",
	},
	{
		"id": "hallway", "number": "02", "title": "Hallway Light", "subtitle": "She stops, certain she came this way",
		"epigraph": "She stops in the hallway, certain she came this way for something.",
		"closing": "The hallway remembers her footsteps. The light stays on.",
		"pool": ["shoes", "coat", "key", "umbrella", "mirror", "lamp"],
		"accent": "#8F9E82",
	},
	{
		"id": "kitchen", "number": "03", "title": "Kitchen Hands", "subtitle": "Her hands recall what her mind lets go",
		"epigraph": "Her hands remember what her mind lets go. They reach for the bowl.",
		"closing": "The kitchen is warm. Her hands knew the way all along.",
		"pool": ["bowl", "chopsticks", "teapot", "towel", "jar", "timer"],
		"accent": "#C49B58",
	},
	{
		"id": "door", "number": "04", "title": "Front Door", "subtitle": "A letter has been waiting all morning",
		"epigraph": "A letter waits by the mat. It has been waiting all morning.",
		"closing": "The letter is in her bag now. She remembers writing it.",
		"pool": ["slippers", "bag", "letter", "stamp", "bell", "mat"],
		"accent": "#8297A3",
	},
	{
		"id": "evening", "number": "05", "title": "Evening Room", "subtitle": "The room grows blue, then warm again",
		"epigraph": "The room grows blue. One by one, the objects come back.",
		"closing": "The lamp is on. The rose is open. Evening has a shape again.",
		"pool": ["radio", "shawl", "photo", "clock", "rose", "curtain"],
		"accent": "#B17F8D",
	},
	{
		"id": "garden", "number": "06", "title": "Still Here", "subtitle": "The day gathers around her like a garden",
		"epigraph": "She lays the day around her like a garden. Nothing is lost; it is only resting.",
		"closing": "She is here. The garden is small, and it is hers.",
		"pool": ["candle", "book", "cup", "key", "photo", "rose", "clock"],
		"accent": "#8FA98F",
	},
]

# id, chapter, local index, title, clue, chronological order.
const LEVEL_SEED := [
	# Chapter 1 — Morning Table
	["1_1", 0, 0, "The First Cup", "First the cup. Then the kettle. Last, the window.", ["cup", "kettle", "window"]],
	["1_2", 0, 1, "Kettle Song", "The kettle sings first. Then the spoon. Then the pills.", ["kettle", "spoon", "pills"]],
	["1_3", 0, 2, "Open Window", "Open the window first. Then lift the cup. Finish with the napkin.", ["window", "cup", "napkin"]],
	["1_4", 0, 3, "Two Pills", "The kettle comes before the cup. The pills come after the cup.", ["kettle", "cup", "pills"]],
	["1_5", 0, 4, "Four Small Steps", "Napkin first. Then the spoon. Then the cup. Then the window.", ["napkin", "spoon", "cup", "window"]],
	["1_6", 0, 5, "Whole Morning", "The whole morning: kettle, pills, spoon, napkin, then the window.", ["kettle", "pills", "spoon", "napkin", "window"]],
	# Chapter 2 — Hallway Light
	["2_1", 1, 0, "Shoes by the Door", "Shoes first. Then the coat. Then the mirror.", ["shoes", "coat", "mirror"]],
	["2_2", 1, 1, "A Grey Umbrella", "The umbrella comes first. Then the shoes. Then the key.", ["umbrella", "shoes", "key"]],
	["2_3", 1, 2, "Coat and Key", "The coat comes first. Then the key. Then the lamp.", ["coat", "key", "lamp"]],
	["2_4", 1, 3, "Mirror, Then Rain", "Mirror, then coat, then umbrella, then shoes.", ["mirror", "coat", "umbrella", "shoes"]],
	["2_5", 1, 4, "The Hall Lamp", "The key comes first. Then the lamp. Then the mirror. Then the coat.", ["key", "lamp", "mirror", "coat"]],
	["2_6", 1, 5, "Six Steps Out", "Out the door: shoes, umbrella, coat, key, lamp.", ["shoes", "umbrella", "coat", "key", "lamp"]],
	# Chapter 3 — Kitchen Hands
	["3_1", 2, 0, "Bowl and Chopsticks", "Bowl first. Then chopsticks. Then the towel.", ["bowl", "chopsticks", "towel"]],
	["3_2", 2, 1, "Tea Before Rice", "Teapot first. Then the bowl. Then the timer.", ["teapot", "bowl", "timer"]],
	["3_3", 2, 2, "The Jar Lid", "The jar comes first. Then the teapot. Then the towel.", ["jar", "teapot", "towel"]],
	["3_4", 2, 3, "Steam and Timer", "Chopsticks first. Then bowl. Then teapot. Then timer.", ["chopsticks", "bowl", "teapot", "timer"]],
	["3_5", 2, 4, "Drying Hands", "Towel, then jar, then bowl, then chopsticks.", ["towel", "jar", "bowl", "chopsticks"]],
	["3_6", 2, 5, "The Kitchen Clock", "Teapot first. Then timer. Then bowl. Then chopsticks. Then towel.", ["teapot", "timer", "bowl", "chopsticks", "towel"]],
	# Chapter 4 — Front Door
	["4_1", 3, 0, "Slippers and Mat", "Slippers first. Then the mat. Then the bell.", ["slippers", "mat", "bell"]],
	["4_2", 3, 1, "Stamp the Letter", "Letter first. Then stamp. Then bag.", ["letter", "stamp", "bag"]],
	["4_3", 3, 2, "Doorbell", "Mat first. Then slippers. Then letter.", ["mat", "slippers", "letter"]],
	["4_4", 3, 3, "Pack the Letter", "The letter comes first. Then the stamp. Then the bag. Then the bell.", ["letter", "stamp", "bag", "bell"]],
	["4_5", 3, 4, "Slippers and Bag", "Bag first. Then letter. Then slippers. Then bell.", ["bag", "letter", "slippers", "bell"]],
	["4_6", 3, 5, "At the Threshold", "At the threshold: letter, stamp, bag, slippers, mat.", ["letter", "stamp", "bag", "slippers", "mat"]],
	# Chapter 5 — Evening Room
	["5_1", 4, 0, "Draw the Curtain", "Curtain first. Then the clock. Then the radio.", ["curtain", "clock", "radio"]],
	["5_2", 4, 1, "Shawl and Photograph", "The shawl first. Then the photograph. Then the clock.", ["shawl", "photo", "clock"]],
	["5_3", 4, 2, "One Red Rose", "The rose first. Then the radio. Then the shawl.", ["rose", "radio", "shawl"]],
	["5_4", 4, 3, "The Radio Hour", "The photograph first. Then the curtain. Then the clock. Then the rose.", ["photo", "curtain", "clock", "rose"]],
	["5_5", 4, 4, "Lamplight", "Clock first. Then radio. Then photograph. Then shawl.", ["clock", "radio", "photo", "shawl"]],
	["5_6", 4, 5, "Evening Closes", "Evening closes: curtain, rose, radio, shawl, photograph.", ["curtain", "rose", "radio", "shawl", "photo"]],
	# Chapter 6 — Still Here
	["6_1", 5, 0, "A Candle and a Cup", "A cup first. Then a candle. Then a book.", ["cup", "candle", "book"]],
	["6_2", 5, 1, "Key to the Garden", "The key first. Then the photograph. Then the rose.", ["key", "photo", "rose"]],
	["6_3", 5, 2, "A Book of Afternoons", "The book first. Then the cup. Then the clock.", ["book", "cup", "clock"]],
	["6_4", 5, 3, "Four Bright Anchors", "Candle, then photograph, then key, then rose.", ["candle", "photo", "key", "rose"]],
	["6_5", 5, 4, "The Whole Day", "The day gathers: cup, book, photograph, candle, rose.", ["cup", "book", "photo", "candle", "rose"]],
	["6_6", 5, 5, "Still Here", "Still here: rose, key, cup, book, photograph.", ["rose", "key", "cup", "book", "photo"]],
]

static var _levels_cache: Array = []


static func _coprime_step(n: int, seed: int) -> int:
	var steps: Array[int] = []
	for s in range(1, n):
		if _gcd(s, n) == 1:
			steps.append(s)
	return steps[abs(seed) % steps.size()]


static func _gcd(a: int, b: int) -> int:
	var x: int = abs(a)
	var y: int = abs(b)
	while y != 0:
		var t: int = y
		y = x % y
		x = t
	return x


static func _arrange(pool: Array, chapter: int, local: int) -> Array:
	var n: int = pool.size()
	var start: int = (chapter * 2 + local * 3 + 1) % n
	var step: int = _coprime_step(n, chapter * 5 + local + 2)
	var out: Array = []
	for k in range(n):
		out.append(pool[(start + k * step) % n])
	return out


static func _build_levels() -> Array:
	if not _levels_cache.is_empty():
		return _levels_cache
	var out: Array = []
	for i in range(LEVEL_SEED.size()):
		var row: Array = LEVEL_SEED[i]
		var chapter: int = int(row[1])
		var local: int = int(row[2])
		var ch: Dictionary = CHAPTERS[chapter]
		var order: Array = row[5]
		var objects: Array = _arrange(ch["pool"], chapter, local)
		# Ensure every target object is part of the board.
		for oid in order:
			if not objects.has(oid):
				objects.append(oid)
		out.append({
			"id": str(row[0]),
			"index": i,
			"chapter": chapter,
			"local": local,
			"number": "%02d" % (i + 1),
			"title": str(row[3]),
			"clue": str(row[4]),
			"order": order.duplicate(),
			"objects": objects,
		})
	_levels_cache = out
	return out


static func total_levels() -> int:
	return _build_levels().size()


static func total_chapters() -> int:
	return CHAPTERS.size()


static func level_at(index: int) -> Dictionary:
	var levels: Array = _build_levels()
	return levels[clampi(index, 0, levels.size() - 1)]


static func level_by_id(level_id: String) -> Dictionary:
	for lv in _build_levels():
		if str(lv["id"]) == level_id:
			return lv
	return {}


static func object_info(object_id: String) -> Dictionary:
	if OBJECTS.has(object_id):
		return OBJECTS[object_id]
	return {"name": object_id, "kind": "cup", "color": "#8FA98F"}


static func stars_for_mistakes(mistakes: int) -> int:
	if mistakes <= 0:
		return 3
	if mistakes <= 2:
		return 2
	return 1


static func mistakes_for_stars(stars: int) -> int:
	if stars >= 3:
		return 0
	if stars == 2:
		return 1
	return 3


static func chapter_levels(chapter: int) -> Array:
	var out: Array = []
	for lv in _build_levels():
		if int(lv["chapter"]) == chapter:
			out.append(lv)
	return out


static func daily_index(date_key: String) -> int:
	# Stable across runs and platforms: weighted character sum, no RNG state.
	var total: int = 0
	for i in range(date_key.length()):
		total = (total * 31 + date_key.unicode_at(i) + i * 7) % 1000003
	return total % total_levels()


static func ending_tier(total_stars: int) -> String:
	return "warm" if total_stars >= WARM_ENDING_STARS else "quiet"


static func ending_title(tier: String) -> String:
	return "A HOUSE THAT REMEMBERS YOU" if tier == "warm" else "STILL HERE"


static func ending_body(tier: String) -> String:
	if tier == "warm":
		return "Every small thing has found its place. The cup, the key, the rose by the window. She does not need to hold the whole day in her head; she can walk through it, room by room, and it will be there."
	return "Some pieces are still soft at the edges. That is all right. She anchors what she can, and the rest waits gently nearby. She is here, and the morning will come again."


static func ending_note(tier: String) -> String:
	if tier == "warm":
		return "You threaded 90 or more stars into the garden. A whole day, held in small bright anchors."
	return "Every memory is recorded, even the ones that took a few tries. The garden keeps them all."
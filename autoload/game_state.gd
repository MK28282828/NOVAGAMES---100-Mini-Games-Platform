extends Node
# Oyuncu verisi: altın, puan, rekorlar, görevler, başarılar. Kayıt: user://novagames_save.json

signal changed
signal achievement_unlocked(id: String)

const SAVE_PATH := "user://novagames_save.json"
const POINTS_PER_LEVEL := 500

const QUEST_DEFS := [
	{"id": "q_play3", "type": "plays", "target": 3, "gold": 50},
	{"id": "q_points200", "type": "points", "target": 200, "gold": 80},
	{"id": "q_unique2", "type": "unique", "target": 2, "gold": 60},
]

const ACH_DEFS := [
	{"id": "a_first", "stat": "total_plays", "target": 1, "gold": 20},
	{"id": "a_play10", "stat": "total_plays", "target": 10, "gold": 50},
	{"id": "a_points1000", "stat": "points", "target": 1000, "gold": 100},
	{"id": "a_level5", "stat": "level", "target": 5, "gold": 150},
]

var player_name := "Oyuncu"
var language := "tr"
var gold := 100
var points := 0
var total_plays := 0
var records := {}
var achievements := {}
var quest_date := ""
var quest_progress := {}
var quest_claimed := {}
var quest_games := {}

func _ready() -> void:
	load_data()
	Loc.lang = language
	_check_new_day()

func level() -> int:
	return floori(float(points) / POINTS_PER_LEVEL) + 1

func level_progress() -> int:
	return points % POINTS_PER_LEVEL

func stat_value(stat: String) -> int:
	match stat:
		"total_plays": return total_plays
		"points": return points
		"level": return level()
	return 0

# Bir oyun bittiğinde her oyun bunu çağırır.
func report_game_result(game_id: String, score: int) -> void:
	_check_new_day()
	total_plays += 1
	points += score
	gold += maxi(1, int(score / 10.0))
	if game_id != "debug_test":
		if score > int(records.get(game_id, 0)):
			records[game_id] = score
	quest_progress["q_play3"] = int(quest_progress.get("q_play3", 0)) + 1
	quest_progress["q_points200"] = int(quest_progress.get("q_points200", 0)) + score
	if not quest_games.has(game_id):
		quest_games[game_id] = true
		quest_progress["q_unique2"] = int(quest_progress.get("q_unique2", 0)) + 1
	_check_achievements()
	save_data()
	changed.emit()

func get_quests() -> Array:
	_check_new_day()
	var out := []
	for d in QUEST_DEFS:
		out.append({
			"id": d["id"],
			"target": d["target"],
			"gold": d["gold"],
			"progress": int(quest_progress.get(d["id"], 0)),
			"claimed": quest_claimed.get(d["id"], false),
		})
	return out

func claim_quest(id: String) -> void:
	for q in get_quests():
		if q["id"] == id and not q["claimed"] and q["progress"] >= q["target"]:
			quest_claimed[id] = true
			gold += int(q["gold"])
			save_data()
			changed.emit()
			return

func set_player_name(n: String) -> void:
	n = n.strip_edges()
	if n != "" and n != player_name:
		player_name = n.substr(0, 16)
		save_data()
		changed.emit()

func set_language(l: String) -> void:
	language = l
	save_data()
	Loc.set_language(l)

func _check_achievements() -> void:
	for d in ACH_DEFS:
		if not achievements.has(d["id"]) and stat_value(d["stat"]) >= d["target"]:
			achievements[d["id"]] = true
			gold += int(d["gold"])
			achievement_unlocked.emit(d["id"])

func _check_new_day() -> void:
	var today := Time.get_date_string_from_system()
	if quest_date != today:
		quest_date = today
		quest_progress = {}
		quest_claimed = {}
		quest_games = {}
		save_data()

func save_data() -> void:
	var data := {
		"player_name": player_name, "language": language, "gold": gold,
		"points": points, "total_plays": total_plays, "records": records,
		"achievements": achievements, "quest_date": quest_date,
		"quest_progress": quest_progress, "quest_claimed": quest_claimed,
		"quest_games": quest_games,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		return
	player_name = str(d.get("player_name", player_name))
	language = str(d.get("language", language))
	gold = int(d.get("gold", gold))
	points = int(d.get("points", points))
	total_plays = int(d.get("total_plays", total_plays))
	records = {}
	for k in d.get("records", {}):
		records[k] = int(d["records"][k])
	achievements = d.get("achievements", {})
	quest_date = str(d.get("quest_date", ""))
	quest_progress = {}
	for k in d.get("quest_progress", {}):
		quest_progress[k] = int(d["quest_progress"][k])
	quest_claimed = d.get("quest_claimed", {})
	quest_games = d.get("quest_games", {})

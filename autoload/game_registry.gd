extends Node
# 100 oyunluk kayıt defteri. Veri: res://data/games.json

const DATA_PATH := "res://data/games.json"
const CATEGORIES := ["arcade", "puzzle", "reflex", "strategy", "casual"]

var games: Array = []

func _ready() -> void:
	var f := FileAccess.open(DATA_PATH, FileAccess.READ)
	if f == null:
		push_error("games.json açılamadı: " + DATA_PATH)
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Array:
		games = parsed
	else:
		push_error("games.json geçersiz biçimde.")

func get_games(category: String = "all") -> Array:
	if category == "all":
		return games
	return games.filter(func(g): return g.get("category", "") == category)

func find(game_id: String) -> Dictionary:
	for g in games:
		if g.get("id", "") == game_id:
			return g
	return {}

func name_of(g: Dictionary) -> String:
	return g.get("name_" + Loc.lang, g.get("name_en", "?"))

# "playable": sahnesi var | "dev": ilk sürüm planında, henüz yok | "locked": ileride
func state_of(g: Dictionary) -> String:
	var path: String = g.get("scene", "")
	if path != "" and ResourceLoader.exists(path):
		return "playable"
	if g.get("in_v1", false):
		return "dev"
	return "locked"

func playable_count() -> int:
	var n := 0
	for g in games:
		if state_of(g) == "playable":
			n += 1
	return n

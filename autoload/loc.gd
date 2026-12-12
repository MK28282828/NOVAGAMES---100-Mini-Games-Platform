extends Node
# Dil yöneticisi (TR / EN). Kullanım: Loc.t("anahtar")

signal language_changed

var lang := "tr"

const T := {
	"app_title": {"tr": "NOVAGAMES", "en": "NOVAGAMES"},
	"app_subtitle": {"tr": "Tek uygulamada 100 mini oyun", "en": "100 mini games in one app"},
	"playable": {"tr": "Oynanabilir", "en": "Playable"},
	"library": {"tr": "Oyun Kütüphanesi", "en": "Game Library"},
	"home": {"tr": "Oyunlar", "en": "Games"},
	"quests": {"tr": "Görevler", "en": "Quests"},
	"achievements": {"tr": "Başarılar", "en": "Achievements"},
	"profile": {"tr": "Profil", "en": "Profile"},
	"all": {"tr": "Tümü", "en": "All"},
	"cat_arcade": {"tr": "Arcade", "en": "Arcade"},
	"cat_puzzle": {"tr": "Bulmaca", "en": "Puzzle"},
	"cat_reflex": {"tr": "Refleks", "en": "Reflex"},
	"cat_strategy": {"tr": "Strateji", "en": "Strategy"},
	"cat_casual": {"tr": "Eğlence", "en": "Casual"},
	"coming_soon": {"tr": "Yakında", "en": "Coming soon"},
	"in_dev": {"tr": "Geliştiriliyor", "en": "In development"},
	"game_not_ready": {"tr": "Bu oyun henüz geliştirilmedi.", "en": "This game is not built yet."},
	"claim": {"tr": "Al", "en": "Claim"},
	"claimed": {"tr": "Alındı", "en": "Claimed"},
	"gold": {"tr": "Altın", "en": "Gold"},
	"points": {"tr": "Puan", "en": "Points"},
	"level": {"tr": "Seviye", "en": "Level"},
	"language": {"tr": "Dil", "en": "Language"},
	"player_name": {"tr": "Oyuncu adı", "en": "Player name"},
	"total_plays": {"tr": "Toplam oyun", "en": "Total plays"},
	"records": {"tr": "Rekorlar", "en": "Records"},
	"no_records": {"tr": "Henüz rekor yok.", "en": "No records yet."},
	"unlocked": {"tr": "Açıldı", "en": "Unlocked"},
	"locked": {"tr": "Kilitli", "en": "Locked"},
	"ach_unlocked": {"tr": "Başarı açıldı", "en": "Achievement unlocked"},
	"test_btn": {"tr": "TEST: 120 puanlık oyun bitir", "en": "TEST: finish a 120-point game"},
	"test_note": {"tr": "Bu düğme yalnızca puan/altın/görev sistemini denemek içindir.", "en": "This button only tests the points/gold/quest systems."},
	"q_play3": {"tr": "3 oyun oyna", "en": "Play 3 games"},
	"q_points200": {"tr": "200 puan kazan", "en": "Earn 200 points"},
	"q_unique2": {"tr": "2 farklı oyun oyna", "en": "Play 2 different games"},
	"a_first": {"tr": "İlk oyun", "en": "First game"},
	"a_play10": {"tr": "10 oyun oyna", "en": "Play 10 games"},
	"a_points1000": {"tr": "1000 puana ulaş", "en": "Reach 1000 points"},
	"a_level5": {"tr": "Seviye 5'e ulaş", "en": "Reach level 5"},
}

func t(key: String) -> String:
	if T.has(key):
		var entry: Dictionary = T[key]
		return entry.get(lang, key)
	return key

func set_language(new_lang: String) -> void:
	if new_lang != lang:
		lang = new_lang
		language_changed.emit()

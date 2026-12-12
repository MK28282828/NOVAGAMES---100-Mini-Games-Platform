extends Control
class_name BaseGame
# Tüm mini oyunların temel sınıfı. Her oyun bunu extend eder ve bitince end_game(skor) çağırır.

@export var game_id := ""

func end_game(score: int) -> void:
	GameState.report_game_result(game_id, score)
	back_to_menu()

func back_to_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

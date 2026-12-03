extends Node
## Mengatur alur perpindahan scene, skor akhir, serta kondisi menang dan game over.

signal score_changed(new_score: int)
signal game_finished(did_win: bool, final_score: int)

const WIN_SCORE: int = 100 # Target referensi skor; kemenangan ditentukan dari seluruh sampah yang berhasil dipilah.
const TOTAL_TRASH_ITEMS: int = 11
const STARTING_LIVES: int = 3
const POINTS_CORRECT: int = 10
const POINTS_WRONG: int = -5

const SCENE_MAIN_MENU: String = "res://scenes/main_menu.tscn"
const SCENE_GAMEPLAY: String = "res://scenes/gameplay.tscn"
const SCENE_RESULT: String = "res://scenes/result.tscn"

var active_gameplay_scene: String = SCENE_GAMEPLAY
var score: int = 0
var correct_count: int = 0
var wrong_count: int = 0
var is_win: bool = false
var has_result: bool = false


func reset_game() -> void:
	score = 0
	correct_count = 0
	wrong_count = 0
	is_win = false
	has_result = false
	get_tree().paused = false
	score_changed.emit(score)


func set_final_result(final_score: int, did_win: bool, correct: int = 0, wrong: int = 0) -> void:
	score = final_score
	is_win = did_win
	correct_count = correct
	wrong_count = wrong
	has_result = true


func finish_game(did_win: bool) -> void:
	is_win = did_win
	has_result = true
	get_tree().paused = false
	GameState.selesaikan_game()
	game_finished.emit(is_win, score)
	go_to_result()


func finish_game_with_result(final_score: int, did_win: bool, correct: int = 0, wrong: int = 0) -> void:
	set_final_result(final_score, did_win, correct, wrong)
	finish_game(did_win)


func finish_game_with_score(final_score: int, correct: int = 0, wrong: int = 0) -> void:
	finish_game_with_result(final_score, correct >= TOTAL_TRASH_ITEMS, correct, wrong)


func go_to_gameplay() -> void:
	reset_game()
	GameState.mulai_baru()
	var target := active_gameplay_scene if ResourceLoader.exists(active_gameplay_scene) else SCENE_GAMEPLAY
	_change_scene_safe(target)


func go_to_result() -> void:
	get_tree().paused = false
	_change_scene_safe(SCENE_RESULT)


func go_to_main_menu() -> bool:
	get_tree().paused = false
	active_gameplay_scene = SCENE_GAMEPLAY
	if ResourceLoader.exists(SCENE_MAIN_MENU):
		_change_scene_safe(SCENE_MAIN_MENU)
		return true
	push_warning("GameManager: Scene Main Menu belum ditemukan di '%s'." % SCENE_MAIN_MENU)
	return false


func _change_scene_safe(scene_path: String) -> void:
	if not ResourceLoader.exists(scene_path):
		push_error("GameManager: Scene tidak ditemukan di '%s'." % scene_path)
		return
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("GameManager: Gagal berpindah ke '%s' (error code: %d)." % [scene_path, err])

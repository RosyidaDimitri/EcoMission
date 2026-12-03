extends Control
## Mengatur tampilan layar Result (Menang / Game Over), skor akhir, dan navigasi tombol.

const ICON_BENAR := preload("res://assets/ui/icons/benar.svg")
const ICON_SALAH := preload("res://assets/ui/icons/salah.svg")

@export_group("Preview Standalone (F6)")
@export var preview_win: bool = true
@export var preview_score: int = 100

@onready var card_panel: PanelContainer = $CenterContainer/CardPanel
@onready var badge_icon: TextureRect = $CenterContainer/CardPanel/MarginContainer/VBoxContainer/BadgeRow/BadgeIcon
@onready var badge_label: Label = $CenterContainer/CardPanel/MarginContainer/VBoxContainer/BadgeRow/BadgeLabel
@onready var subtitle_label: Label = $CenterContainer/CardPanel/MarginContainer/VBoxContainer/SubtitleLabel
@onready var score_value_label: Label = $CenterContainer/CardPanel/MarginContainer/VBoxContainer/ScoreBox/ScoreMargin/ScoreVBox/ScoreRow/ScoreValueLabel
@onready var detail_label: Label = $CenterContainer/CardPanel/MarginContainer/VBoxContainer/ScoreBox/ScoreMargin/ScoreVBox/DetailLabel
@onready var status_note_label: Label = $CenterContainer/CardPanel/MarginContainer/VBoxContainer/StatusNoteLabel
@onready var play_again_button: Button = $CenterContainer/CardPanel/MarginContainer/VBoxContainer/ButtonRow/PlayAgainButton
@onready var back_to_menu_button: Button = $CenterContainer/CardPanel/MarginContainer/VBoxContainer/ButtonRow/BackToMenuButton

const WIN_COLOR := Color(0.141176, 0.360784, 0.270588, 1.0)
const LOSE_COLOR := Color(0.768627, 0.231373, 0.231373, 1.0)


func _ready() -> void:
	status_note_label.visible = false
	play_again_button.pressed.connect(_on_play_again_pressed)
	back_to_menu_button.pressed.connect(_on_back_to_menu_pressed)
	_refresh_result_ui()
	_animate_card_entrance()


func _refresh_result_ui() -> void:
	var final_score := GameManager.score if GameManager.has_result else preview_score
	var did_win := GameManager.is_win if GameManager.has_result else preview_win

	score_value_label.text = str(final_score)

	if did_win:
		badge_icon.texture = ICON_BENAR
		badge_label.text = "MISSION COMPLETE!"
		badge_label.add_theme_color_override("font_color", WIN_COLOR)
		subtitle_label.text = "Hebat! Kamu berhasil memilah sampah dan menjaga Bumi tetap bersih."
		score_value_label.add_theme_color_override("font_color", WIN_COLOR)
	else:
		badge_icon.texture = ICON_SALAH
		badge_label.text = "GAME OVER"
		badge_label.add_theme_color_override("font_color", LOSE_COLOR)
		subtitle_label.text = "Jangan menyerah! Ayo coba lagi dan pilah sampah dengan lebih teliti."
		score_value_label.add_theme_color_override("font_color", LOSE_COLOR)

	if GameManager.has_result and (GameManager.correct_count > 0 or GameManager.wrong_count > 0):
		detail_label.text = "Benar: %d   |   Salah: %d   |   Sisa nyawa: %d" % [GameManager.correct_count, GameManager.wrong_count, GameState.nyawa]
	else:
		detail_label.text = "Target: Pilah semua sampah   |   Nyawa: %d" % GameManager.STARTING_LIVES


func _animate_card_entrance() -> void:
	card_panel.modulate.a = 0.0
	await get_tree().process_frame
	card_panel.pivot_offset = card_panel.size * 0.5
	card_panel.scale = Vector2(0.9, 0.9)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(card_panel, "modulate:a", 1.0, 0.28).set_ease(Tween.EASE_OUT)
	tween.tween_property(card_panel, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_play_again_pressed() -> void:
	GameManager.go_to_gameplay()


func _on_back_to_menu_pressed() -> void:
	var opened := GameManager.go_to_main_menu()
	if not opened:
		status_note_label.text = "Scene Main Menu (res://scenes/main_menu.tscn) belum ada di project."
		status_note_label.visible = true
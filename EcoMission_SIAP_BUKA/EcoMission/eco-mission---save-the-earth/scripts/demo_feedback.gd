extends Control
## Scene DEMO untuk mencoba asset & feedback visual (bukan scene gameplay final).
## Jalankan scene ini (F6) -> klik tempat sampah yang sesuai dengan sampah di tengah.
## Dibuat oleh: Putri Griselda

@onready var feedback: Control = $FeedbackVisual
@onready var trash_sprite: TextureRect = $Sampah
@onready var nama_label: Label = $NamaSampah
@onready var bins := {
	TrashData.ORGANIK: $BinOrganik,
	TrashData.ANORGANIK: $BinAnorganik,
	TrashData.B3: $BinB3,
}

var current: Dictionary
var score := 0


func _ready() -> void:
	for category in bins:
		var bin: TextureRect = bins[category]
		bin.gui_input.connect(_on_bin_input.bind(category))
	_next_trash()


func _next_trash() -> void:
	current = TrashData.get_random()
	trash_sprite.texture = load(current.texture)
	nama_label.text = current.nama
	trash_sprite.pivot_offset = trash_sprite.size / 2.0
	trash_sprite.scale = Vector2.ZERO
	create_tween().tween_property(trash_sprite, "scale", Vector2.ONE, 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_bin_input(event: InputEvent, category: String) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var bin: TextureRect = bins[category]
	var at := bin.global_position + Vector2(bin.size.x / 2.0, 0)
	if category == current.category:
		score += 10
		feedback.show_correct(at, 10, bin)
		_next_trash()
	else:
		feedback.show_wrong(at, bin)
	$Score.text = "⭐ SCORE: %d" % score

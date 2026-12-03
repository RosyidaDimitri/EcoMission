extends Control

const SAMPAH := {
	"SampahSayur": "organik",
	"SampahBuah": "organik",
	"SampahDaun": "organik",
	"SampahKulitPisang": "organik",
	"SampahPlastikBotol": "anorganik",
	"SampahPlastikCup": "anorganik",
	"SampahKaleng": "anorganik",
	"SampahObat": "b3",
	"SampahJarumSuntik": "b3",
	"SampahOli": "b3",
	"SampahBaterai": "b3",
}

@onready var tong: Dictionary = {
	"organik": $SpriteSampahOrganik,
	"anorganik": $SpriteSampahAnorganik,
	"b3": $SpriteSampahB3,
}

var skor: int = 0
var sedang_diseret: TextureRect
var _game_selesai: bool = false


func _ready() -> void:
	randomize()
	$Score.position.x = 760.0
	$Score.size.x = 400.0
	GameManager.active_gameplay_scene = GameManager.SCENE_GAMEPLAY
	GameManager.has_result = false

	# Hiasan tidak boleh menghalangi input mouse.
	for child in get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for nama in SAMPAH:
		var item := get_node(NodePath(nama)) as TextureRect
		item.mouse_filter = Control.MOUSE_FILTER_STOP
		item.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		item.set_drag_forwarding(
			_mulai_drag.bind(item, SAMPAH[nama]), Callable(), Callable()
		)
	for kategori in tong:
		var bin: TextureRect = tong[kategori]
		bin.mouse_filter = Control.MOUSE_FILTER_STOP
		bin.set_drag_forwarding(
			Callable(), _boleh_drop, _masuk_tong.bind(bin, kategori)
		)
	if not GameState.ada_save:
		GameState.mulai_baru()
	skor = GameState.skor
	for nama in GameState.terpilah:
		var item := get_node_or_null(NodePath(nama)) as TextureRect
		if item:
			item.hide()
	$Score.text = "SCORE: %d   |   NYAWA: %d" % [skor, GameState.nyawa]
	_acak_posisi_sampah()
	_tombol_menu()
	_samakan_font_label_tong()


func _mulai_drag(_pos: Vector2, item: TextureRect, kategori: String) -> Variant:
	if _game_selesai:
		return null
	var preview := Control.new()
	var gambar := TextureRect.new()
	gambar.texture = item.texture
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gambar.size = item.size
	gambar.position = - item.size / 2.0
	gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(gambar)
	item.set_drag_preview(preview)
	sedang_diseret = item
	item.self_modulate.a = 0.0
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return {"item": item, "kategori": kategori}


func _boleh_drop(_pos: Vector2, data: Variant) -> bool:
	if _game_selesai or not data is Dictionary:
		return false
	return data.get("item") == sedang_diseret and is_instance_valid(sedang_diseret)


func _masuk_tong(_pos: Vector2, data: Variant, bin: TextureRect, kategori: String) -> void:
	if _game_selesai:
		return
	var item: TextureRect = data["item"]
	var posisi_efek := bin.global_position + Vector2(bin.size.x / 2.0, 0)
	if data["kategori"] == kategori:
		item.hide()
		GameState.catat_sampah(String(item.name), SAMPAH.size())
		skor = GameState.skor
		$Score.text = "SCORE: %d   |   NYAWA: %d" % [skor, GameState.nyawa]
		$FeedbackVisual.show_correct(posisi_efek, 10, bin)
		AudioManager.play_trash_success()

		# Menang jika seluruh sampah berhasil dipilah sebelum nyawa habis.
		if GameState.terpilah.size() >= SAMPAH.size():
			_akhiri_game(true)
	else:
		GameState.catat_salah()
		skor = GameState.skor
		$Score.text = "SCORE: %d   |   NYAWA: %d" % [skor, GameState.nyawa]
		$FeedbackVisual.show_wrong(posisi_efek, bin, "-5  |  NYAWA -1")

		if GameState.nyawa <= 0:
			_akhiri_game(false)


func _acak_posisi_sampah() -> void:
	var anim := get_node_or_null("AnimasiSampahBuah") as AnimationPlayer
	if anim:
		anim.stop()

	var slots: Array[Vector2] = [
		Vector2(170, 134),
		Vector2(330, 134),
		Vector2(490, 134),
		Vector2(650, 134),
		Vector2(805, 134),
		Vector2(65, 230),
		Vector2(249, 230),
		Vector2(433, 230),
		Vector2(617, 230),
		Vector2(801, 230),
		Vector2(980, 230),
	]
	slots.shuffle()

	var items: Array[TextureRect] = []
	for nama in SAMPAH:
		var item := get_node_or_null(NodePath(nama)) as TextureRect
		if item:
			items.append(item)
	items.shuffle()

	for i in mini(items.size(), slots.size()):
		var item := items[i]
		var pos := slots[i] + Vector2(randf_range(-18.0, 18.0), randf_range(-12.0, 12.0))
		item.position = pos
		item.pivot_offset = item.size * 0.5
		item.rotation_degrees = randf_range(-10.0, 10.0)

		if item.has_method("mulai"):
			item.set("_y_awal", pos.y)
			item.call("mulai")
		else:
			_mulai_melayang(item, pos.y)


func _mulai_melayang(item: TextureRect, y_awal: float) -> void:
	var tinggi := randf_range(8.0, 13.0)
	var durasi := randf_range(0.95, 1.35)
	var rot_awal := item.rotation_degrees
	var rot_target := rot_awal + randf_range(-7.0, 7.0)
	var tw := item.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.set_parallel(true)
	tw.tween_property(item, "position:y", y_awal - tinggi, durasi)
	tw.tween_property(item, "rotation_degrees", rot_target, durasi)
	tw.chain().tween_property(item, "position:y", y_awal, durasi)
	tw.parallel().tween_property(item, "rotation_degrees", rot_awal, durasi)


func _akhiri_game(menang: bool) -> void:
	_game_selesai = true
	await get_tree().create_timer(0.75).timeout
	if not is_inside_tree():
		return
	GameManager.finish_game_with_result(skor, menang, GameState.terpilah.size(), GameState.salah)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and is_instance_valid(sedang_diseret):
		sedang_diseret.self_modulate.a = 1.0
		sedang_diseret.mouse_filter = Control.MOUSE_FILTER_STOP
		sedang_diseret = null


func _tombol_menu() -> void:
	var b := Button.new()
	b.text = "MENU"
	b.position = Vector2(20, 85)
	b.custom_minimum_size = Vector2(130, 48)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	b.add_theme_font_override(
		"font",
		preload("res://assets/font/fredoka/Fredoka-Bold.ttf")
	)
	b.add_theme_font_size_override("font_size", 24)

	b.add_theme_color_override("font_color", Color("#543c25"))
	b.add_theme_color_override("font_hover_color", Color("#234b36"))
	b.add_theme_color_override("font_pressed_color", Color("#234b36"))
	b.add_theme_color_override("font_focus_color", Color("#234b36"))

	var warna := {
		"normal": Color("#eac28c"),
		"hover": Color("#f6dba9"),
		"pressed": Color("#b7d79a"),
	}

	for keadaan in warna:
		var gaya := StyleBoxFlat.new()
		gaya.bg_color = warna[keadaan]
		gaya.border_color = Color("#79603c")
		gaya.set_border_width_all(3)
		gaya.set_corner_radius_all(10)
		gaya.content_margin_left = 16
		gaya.content_margin_right = 16
		gaya.content_margin_top = 6
		gaya.content_margin_bottom = 6
		gaya.shadow_color = Color(0.10, 0.20, 0.12, 0.24)
		gaya.shadow_size = 4
		gaya.shadow_offset = Vector2(0, 3)

		b.add_theme_stylebox_override(keadaan, gaya)

	var fokus := StyleBoxFlat.new()
	fokus.bg_color = Color.TRANSPARENT
	fokus.border_color = Color("#5b9d4a")
	fokus.set_border_width_all(3)
	fokus.set_corner_radius_all(10)
	b.add_theme_stylebox_override("focus", fokus)

	add_child(b)
	b.pressed.connect(_kembali_menu)


func _kembali_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_kembali_menu()

func _samakan_font_label_tong() -> void:
	var font_menu := preload(
		"res://assets/font/fredoka/Fredoka-Bold.ttf"
	)

	var daftar := [
		["LabelOrganik", "ORGANIK", Color("#62c6a3"), Color.WHITE],
		["LabelAnorganik", "ANORGANIK", Color("#fff000"), Color.BLACK],
		["LabelB3", "B3", Color("#f50008"), Color.WHITE],
	]

	for data in daftar:
		var wadah := get_node(NodePath(data[0])) as TextureRect

		# Ganti gambar tulisan lama dengan teks berfont main menu.
		wadah.texture = null
		wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var gaya := StyleBoxFlat.new()
		gaya.bg_color = data[2]
		gaya.border_color = Color("#14241c")
		gaya.set_border_width_all(3)
		gaya.set_corner_radius_all(12)

		var panel := Panel.new()
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_theme_stylebox_override("panel", gaya)
		wadah.add_child(panel)
		panel.set_anchors_and_offsets_preset(
			Control.PRESET_FULL_RECT
		)

		var tulisan := Label.new()
		tulisan.text = data[1]
		tulisan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tulisan.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tulisan.mouse_filter = Control.MOUSE_FILTER_IGNORE

		tulisan.add_theme_font_override("font", font_menu)
		tulisan.add_theme_font_size_override("font_size", 26)
		tulisan.add_theme_color_override("font_color", data[3])

		panel.add_child(tulisan)
		tulisan.set_anchors_and_offsets_preset(
			Control.PRESET_FULL_RECT
		)

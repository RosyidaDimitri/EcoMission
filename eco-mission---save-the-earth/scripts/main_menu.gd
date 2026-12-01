extends Control

const GAME := "res://scenes/gameplay.tscn"
const HIJAU := Color("#234b36")
var lanjut: Button
var settings: ColorRect
var menu_buttons: Array[Button] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tema := Theme.new()
	tema.default_font = preload("res://assets/font/fredoka/Fredoka-Bold.ttf")
	tema.default_font_size = 26
	theme = tema
	var bg := TextureRect.new()
	bg.texture = preload("res://assets/background/backgroundreal.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tint := ColorRect.new()
	tint.color = Color(0.91, 0.98, 0.88, 0.46)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var kolom := VBoxContainer.new()
	kolom.custom_minimum_size.x = 390
	kolom.add_theme_constant_override("separation", 12)
	center.add_child(kolom)
	_label(kolom, "ECO MISSION", 54)
	_label(kolom, "SAVE THE EARTH", 22)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color("#f5efd7"), HIJAU, 18))
	kolom.add_child(panel)
	var tombol := VBoxContainer.new()
	tombol.add_theme_constant_override("separation", 12)
	panel.add_child(tombol)
	_button(tombol, "PLAY", _play)
	lanjut = _button(tombol, "CONTINUE", _continue)
	lanjut.disabled = not GameState.ada_save
	_button(tombol, "SETTINGS", _settings)
	_button(tombol, "EXIT", func(): get_tree().quit())
	for b in tombol.get_children():
		menu_buttons.append(b)
	var info := "Pilah sampah, jaga bumi kita!"
	if GameState.ada_save:
		info = "Progres tersimpan: %d sampah | Skor %d" % [GameState.terpilah.size(), GameState.skor]
	_label(kolom, info, 18)
	tombol.get_child(0).grab_focus()


func _style(warna: Color, garis: Color, radius: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = warna
	s.border_color = garis
	s.set_border_width_all(3)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(0.10, 0.20, 0.12, 0.24)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 4)
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = 16
	s.content_margin_bottom = 16
	return s


func _label(parent: Node, teks: String, ukuran: int) -> Label:
	var l := Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", HIJAU)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _button(parent: Node, teks: String, aksi: Callable) -> Button:
	var b := Button.new()
	b.text = teks
	b.custom_minimum_size = Vector2(340, 58)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_color_override("font_color", Color("#543c25"))
	b.add_theme_color_override("font_hover_color", HIJAU)
	b.add_theme_color_override("font_pressed_color", HIJAU)
	b.add_theme_color_override("font_focus_color", HIJAU)
	b.add_theme_color_override("font_disabled_color", Color("#8b8d7a"))
	b.add_theme_stylebox_override("normal", _style(Color("#eac28c"), Color("#79603c")))
	b.add_theme_stylebox_override("hover", _style(Color("#f6dba9"), HIJAU))
	b.add_theme_stylebox_override("pressed", _style(Color("#b7d79a"), HIJAU))
	b.add_theme_stylebox_override("disabled", _style(Color("#dcdcc9"), Color("#999d87")))
	var fokus := StyleBoxFlat.new()
	fokus.bg_color = Color.TRANSPARENT
	fokus.border_color = Color("#5b9d4a")
	fokus.set_border_width_all(3)
	fokus.set_corner_radius_all(10)
	b.add_theme_stylebox_override("focus", fokus)
	parent.add_child(b)
	if aksi.is_valid():
		b.pressed.connect(aksi)
	return b


func _play() -> void:
	GameState.mulai_baru()
	get_tree().change_scene_to_file(GAME)


func _continue() -> void:
	if GameState.ada_save:
		get_tree().change_scene_to_file(GAME)


func _settings() -> void:
	if is_instance_valid(settings):
		return
	settings = ColorRect.new()
	settings.color = Color(0.06, 0.15, 0.10, 0.65)
	add_child(settings)
	settings.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	settings.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color("#f5efd7"), HIJAU, 18))
	center.add_child(panel)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 16)
	panel.add_child(kolom)
	_label(kolom, "SETTINGS", 34)
	var efek := _button(kolom, "", Callable())
	efek.toggle_mode = true
	efek.set_pressed_no_signal(AudioManager.sfx_on)
	efek.text = "Efek suara: " + ("ON" if AudioManager.sfx_on else "OFF")
	efek.toggled.connect(func(on: bool):
		AudioManager.set_sfx(on)
		efek.text = "Efek suara: " + ("ON" if on else "OFF")
	)
	var musik := _button(kolom, "", Callable())
	musik.toggle_mode = true
	musik.set_pressed_no_signal(AudioManager.music_on)
	musik.text = "Backsound: " + ("ON" if AudioManager.music_on else "OFF")
	musik.toggled.connect(func(on: bool):
		AudioManager.set_music(on)
		musik.text = "Backsound: " + ("ON" if on else "OFF")
	)
	_button(kolom, "KEMBALI", _tutup_settings)
	for b in menu_buttons:
		b.focus_mode = Control.FOCUS_NONE
	efek.grab_focus()


func _tutup_settings() -> void:
	settings.queue_free()
	settings = null
	for b in menu_buttons:
		b.focus_mode = Control.FOCUS_ALL
	if not lanjut.disabled:
		lanjut.grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and is_instance_valid(settings):
		_tutup_settings()

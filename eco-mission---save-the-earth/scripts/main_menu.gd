extends Control

# ============================================================
# Eco Mission - Menu awal
# Alur: Cover (START) -> How to Play (PLAY) -> Gameplay
# ============================================================

const GAME := "res://scenes/gameplay.tscn"

# Colorpalette
const HIJAU := Color("#245C45") # Forest Green
const DAUN := Color("#8BCB88") # Leaf Green
const KREM := Color("#F5EFD7") # Warm Cream
const KUNING := Color("#F6D66B") # Soft Yellow
const BEIGE := Color("#EAC28C") # Beige
const COKELAT := Color("#543c25") # teks tombol / isi panduan

const FONT_JUDUL := preload("res://assets/font/fredoka/Fredoka-Bold.ttf")
const FONT_ISI := preload("res://assets/font/nunito/Nunito-Regular.ttf")

enum Halaman { COVER, CARA_MAIN }

var halaman: Halaman = Halaman.COVER
var layar: Control            # wadah isi screen yang sedang tampil
var lanjut: Button            # tombol continue
var settings: ColorRect       # overlay settings
var menu_buttons: Array[Button] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tema := Theme.new()
	tema.default_font = FONT_JUDUL
	tema.default_font_size = 26
	theme = tema

	# Background + tint (dipakai di screen)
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

	# Wadah screen: isinya diganti setiap pindah halaman
	layar = Control.new()
	layar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layar)
	layar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_tampilkan_cover()


# ------------------------------------------------------------
# Pergantian screen
# ------------------------------------------------------------

func _bersihkan_layar() -> void:
	menu_buttons.clear()
	lanjut = null
	for anak in layar.get_children():
		layar.remove_child(anak)   
		anak.queue_free()


func _buat_tengah() -> VBoxContainer:
	# CenterContainer + VBox: isi selalu di tengah, berapa pun ukuran window
	var center := CenterContainer.new()
	layar.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 12)
	center.add_child(kolom)
	return kolom


# ------------------------------------------------------------
# Screen 1: Cover
# ------------------------------------------------------------

func _tampilkan_cover() -> void:
	halaman = Halaman.COVER
	_bersihkan_layar()
	var kolom := _buat_tengah()
	kolom.custom_minimum_size.x = 390

	var judul := _label(kolom, "ECO MISSION", 68)
	judul.add_theme_color_override("font_outline_color", KREM)
	judul.add_theme_constant_override("outline_size", 10)
	var sub := _label(kolom, "SAVE THE EARTH", 28)
	sub.add_theme_color_override("font_outline_color", KREM)
	sub.add_theme_constant_override("outline_size", 6)
	_garis_pixel(kolom)
	var tagline := _label(kolom, "Ayo kita pilah sampah untuk selamatkan bumi!", 22, FONT_ISI)
	tagline.add_theme_color_override("font_outline_color", KREM)
	tagline.add_theme_constant_override("outline_size", 6)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(KREM, HIJAU, 18))
	kolom.add_child(panel)
	var tombol := VBoxContainer.new()
	tombol.add_theme_constant_override("separation", 12)
	panel.add_child(tombol)
	_button(tombol, "START", _buka_cara_main, true)
	lanjut = _button(tombol, "CONTINUE", _continue)
	lanjut.disabled = not GameState.ada_save
	_button(tombol, "SETTINGS", _settings)
	_button(tombol, "EXIT", func(): get_tree().quit())
	for b in tombol.get_children():
		menu_buttons.append(b)

	if GameState.ada_save:
		var info := "Progres tersimpan: %d sampah | Skor %d" % [GameState.terpilah.size(), GameState.skor]
		var l := _label(kolom, info, 18, FONT_ISI)
		l.add_theme_color_override("font_outline_color", KREM)
		l.add_theme_constant_override("outline_size", 5)
	menu_buttons[0].grab_focus()


# ------------------------------------------------------------
# Screen 2: How to Play
# ------------------------------------------------------------

func _buka_cara_main() -> void:
	_tampilkan_cara_main()


func _tampilkan_cara_main() -> void:
	halaman = Halaman.CARA_MAIN
	_bersihkan_layar()
	var kolom := _buat_tengah()
	kolom.add_theme_constant_override("separation", 14)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(KREM, HIJAU, 18))
	kolom.add_child(panel)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation", 12)
	panel.add_child(isi)

	_label(isi, "CARA BERMAIN", 36)
	_garis_pixel(isi)

	var langkah: Array[String] = [
		"Tarik objek sampah menggunakan mouse.",
		"Lepaskan sampah ke tempat sampah yang sesuai.",
		"Jika benar, skor bertambah 10 poin.",
		"Jika salah, skor berkurang 5 poin dan nyawa berkurang 1.",
	]
	for i in langkah.size():
		_baris_langkah(isi, i + 1, langkah[i])

	_label(isi, "Kategori tempat sampah", 20, FONT_ISI)
	var kategori := HBoxContainer.new()
	kategori.add_theme_constant_override("separation", 10)
	kategori.alignment = BoxContainer.ALIGNMENT_CENTER
	isi.add_child(kategori)
	_chip_kategori(kategori, "ORGANIK", "Sayur, buah, daun", DAUN)
	_chip_kategori(kategori, "ANORGANIK", "Plastik, kaleng, kaca", KUNING)
	_chip_kategori(kategori, "B3", "Baterai, oli, obat", BEIGE)

	# Tombol di bawah halaman: BACK (kiri) dan PLAY (kanan)
	var bawah := HBoxContainer.new()
	bawah.add_theme_constant_override("separation", 16)
	bawah.alignment = BoxContainer.ALIGNMENT_CENTER
	kolom.add_child(bawah)
	var kembali := _button(bawah, "BACK", _tampilkan_cover, false, 180)
	var main := _button(bawah, "PLAY", _play, true, 260)
	menu_buttons.append(kembali)
	menu_buttons.append(main)
	main.grab_focus()


func _baris_langkah(parent: Node, nomor: int, teks: String) -> void:
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 12)
	parent.add_child(baris)
	var lencana := PanelContainer.new()
	lencana.add_theme_stylebox_override("panel", _style(DAUN, HIJAU, 8, 3, 4))
	lencana.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	baris.add_child(lencana)
	var n := _label(lencana, str(nomor), 20)
	n.custom_minimum_size.x = 18
	var isi := _label(baris, teks, 20, FONT_ISI)
	isi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.custom_minimum_size.x = 440
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	isi.add_theme_color_override("font_color", COKELAT)


func _chip_kategori(parent: Node, nama: String, contoh: String, warna: Color) -> void:
	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", _style(warna, HIJAU, 12, 3, 10))
	chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(chip)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	chip.add_child(v)
	_label(v, nama, 22)
	var c := _label(v, contoh, 14, FONT_ISI)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.custom_minimum_size.x = 130
	c.add_theme_color_override("font_color", COKELAT)


# ------------------------------------------------------------
# Helper UI (gaya lama dipertahankan)
# ------------------------------------------------------------

func _style(warna: Color, garis: Color, radius: int = 10, tebal: int = 3, margin_v: int = 16) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = warna
	s.border_color = garis
	s.set_border_width_all(tebal)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(0.10, 0.20, 0.12, 0.24)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 4)
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = margin_v
	s.content_margin_bottom = margin_v
	return s


func _label(parent: Node, teks: String, ukuran: int, font: Font = null) -> Label:
	var l := Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", HIJAU)
	if font != null:
		l.add_theme_font_override("font", font)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _garis_pixel(parent: Node) -> void:
	# Dekorasi sederhana: deretan kotak kecil ala pixel art
	var baris := HBoxContainer.new()
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	baris.add_theme_constant_override("separation", 6)
	baris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(baris)
	var warna := [DAUN, KUNING, HIJAU, KUNING, DAUN]
	for w in warna:
		var kotak := ColorRect.new()
		kotak.color = w
		kotak.custom_minimum_size = Vector2(12, 12)
		kotak.mouse_filter = Control.MOUSE_FILTER_IGNORE
		baris.add_child(kotak)


func _button(parent: Node, teks: String, aksi: Callable, utama: bool = false, lebar: float = 340) -> Button:
	var b := Button.new()
	b.text = teks
	b.custom_minimum_size = Vector2(lebar, 58)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_color_override("font_color", COKELAT)
	b.add_theme_color_override("font_hover_color", HIJAU)
	b.add_theme_color_override("font_pressed_color", HIJAU)
	b.add_theme_color_override("font_focus_color", HIJAU)
	b.add_theme_color_override("font_disabled_color", Color("#8b8d7a"))
	# Tombol utama (START / PLAY) memakai kuning; tombol biasa memakai beige
	var warna_normal := KUNING if utama else BEIGE
	var warna_hover := Color("#fbe7a0") if utama else Color("#f6dba9")
	b.add_theme_stylebox_override("normal", _style(warna_normal, Color("#79603c")))
	b.add_theme_stylebox_override("hover", _style(warna_hover, HIJAU))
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


# ------------------------------------------------------------
# Aksi tombol
# ------------------------------------------------------------

func _play() -> void:
	GameState.mulai_baru()
	get_tree().change_scene_to_file(GAME)


func _continue() -> void:
	if GameState.ada_save:
		get_tree().change_scene_to_file(GAME)


# ------------------------------------------------------------
# Settings (overlay di atas cover)
# ------------------------------------------------------------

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
	panel.add_theme_stylebox_override("panel", _style(KREM, HIJAU, 18))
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
	if lanjut != null and not lanjut.disabled:
		lanjut.grab_focus()
	elif menu_buttons.size() > 0:
		menu_buttons[0].grab_focus()


# ------------------------------------------------------------
# Keyboard: Escape
#   - Settings terbuka  -> tutup settings
#   - How to Play       -> kembali ke cover
# ------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if is_instance_valid(settings):
		_tutup_settings()
	elif halaman == Halaman.CARA_MAIN:
		_tampilkan_cover()

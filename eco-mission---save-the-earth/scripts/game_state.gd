extends Node
## Menyimpan progres permainan, skor, kesalahan, dan nyawa pemain.

const SAVE_PATH := "user://eco_progress.cfg"
const STARTING_LIVES: int = 3
const POINTS_CORRECT: int = 10
const POINTS_WRONG: int = -5

var skor: int = 0
var salah: int = 0
var nyawa: int = STARTING_LIVES
var terpilah := PackedStringArray()
var ada_save: bool = false


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		var data: Variant = cfg.get_value("game", "terpilah", PackedStringArray())
		if data is PackedStringArray:
			terpilah = data
			if cfg.has_section_key("game", "nyawa"):
				salah = int(cfg.get_value("game", "salah", 0))
				nyawa = clampi(int(cfg.get_value("game", "nyawa", STARTING_LIVES)), 0, STARTING_LIVES)
			else:
				# Migrasi save versi lama: pertahankan sampah yang sudah benar,
				# tetapi mulai sistem nyawa baru dari kondisi penuh.
				salah = 0
				nyawa = STARTING_LIVES
			skor = terpilah.size() * POINTS_CORRECT + salah * POINTS_WRONG
			ada_save = bool(cfg.get_value("game", "aktif", false)) and nyawa > 0
			if ada_save:
				_simpan()


func mulai_baru() -> void:
	skor = 0
	salah = 0
	nyawa = STARTING_LIVES
	terpilah = PackedStringArray()
	ada_save = true
	_simpan()


func catat_sampah(nama: String, total: int) -> void:
	if terpilah.has(nama):
		return
	terpilah.append(nama)
	skor = terpilah.size() * POINTS_CORRECT + salah * POINTS_WRONG
	ada_save = terpilah.size() < total and nyawa > 0
	_simpan()


func catat_salah() -> void:
	salah += 1
	nyawa = maxi(0, nyawa - 1)
	skor = terpilah.size() * POINTS_CORRECT + salah * POINTS_WRONG
	ada_save = nyawa > 0
	_simpan()


func selesaikan_game() -> void:
	ada_save = false
	_simpan()


func _simpan() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "terpilah", terpilah)
	cfg.set_value("game", "salah", salah)
	cfg.set_value("game", "nyawa", nyawa)
	cfg.set_value("game", "aktif", ada_save)
	if cfg.save(SAVE_PATH) != OK:
		push_warning("Progres belum berhasil disimpan.")

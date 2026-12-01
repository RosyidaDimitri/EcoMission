extends Node

const SAVE_PATH := "user://eco_progress.cfg"
var skor: int = 0
var terpilah := PackedStringArray()
var ada_save: bool = false


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		var data: Variant = cfg.get_value("game", "terpilah", PackedStringArray())
		if data is PackedStringArray:
			terpilah = data
			skor = terpilah.size() * 10
			ada_save = bool(cfg.get_value("game", "aktif", false))


func mulai_baru() -> void:
	skor = 0
	terpilah = PackedStringArray()
	ada_save = true
	_simpan()


func catat_sampah(nama: String, total: int) -> void:
	if terpilah.has(nama):
		return
	terpilah.append(nama)
	skor = terpilah.size() * 10
	ada_save = terpilah.size() < total
	_simpan()


func _simpan() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "terpilah", terpilah)
	cfg.set_value("game", "aktif", ada_save)
	if cfg.save(SAVE_PATH) != OK:
		push_warning("Progres belum berhasil disimpan.")

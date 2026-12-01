extends Node

const SETTINGS_PATH := "user://eco_audio.cfg"
var backsound: AudioStreamPlayer
var pop: AudioStreamPlayer
var sfx_on: bool = true
var music_on: bool = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		sfx_on = bool(cfg.get_value("audio", "sfx", true))
		music_on = bool(cfg.get_value("audio", "music", true))
	var musik := load("res://assets/audio/backsound.mp3") as AudioStreamMP3
	musik.loop = true
	backsound = AudioStreamPlayer.new()
	backsound.stream = musik
	backsound.volume_db = -18.0
	add_child(backsound)
	var efek := load("res://assets/audio/pop.mp3") as AudioStreamMP3
	efek.loop = false
	pop = AudioStreamPlayer.new()
	pop.stream = efek
	pop.volume_db = -4.0
	pop.max_polyphony = 8
	add_child(pop)
	backsound.play()
	backsound.stream_paused = not music_on


func play_trash_success() -> void:
	if sfx_on:
		pop.play()


func set_sfx(value: bool) -> void:
	sfx_on = value
	if not value:
		pop.stop()
	_simpan()


func set_music(value: bool) -> void:
	music_on = value
	backsound.stream_paused = not value
	_simpan()


func _simpan() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "sfx", sfx_on)
	cfg.set_value("audio", "music", music_on)
	if cfg.save(SETTINGS_PATH) != OK:
		push_warning("Pengaturan audio belum berhasil disimpan.")


func _exit_tree() -> void:
	backsound.stop()
	pop.stop()

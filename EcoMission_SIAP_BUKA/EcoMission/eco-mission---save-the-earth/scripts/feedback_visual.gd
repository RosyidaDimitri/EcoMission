extends Control
## Feedback visual sederhana untuk jawaban BENAR / SALAH.
## Dibuat oleh: Putri Griselda (Asset Visual & Gameplay UI)
##
## Cara pakai:
##   1. Instance scene "res://scenes/feedback_visual.tscn" ke dalam scene Gameplay
##      (taruh paling bawah di daftar node supaya tampil paling depan).
##   2. Dari script gameplay, panggil:
##        $FeedbackVisual.show_correct(posisi, 10, $SpriteSampahOrganik)
##        $FeedbackVisual.show_wrong(posisi, $SpriteSampahB3)
##      - posisi    : Vector2 posisi layar (mis. global_position sampah / tempat sampah)
##      - poin      : angka yang muncul, mis. 10 -> "+10"
##      - bin (opsional): node tempat sampah yang dituju, akan ikut bergoyang/berkedip

const ICON_BENAR := preload("res://assets/ui/icons/benar.svg")
const ICON_SALAH := preload("res://assets/ui/icons/salah.svg")
const KILAU := preload("res://assets/ui/fx/kilau.svg")
const FONT := preload("res://assets/font/fredoka/Fredoka-Bold.ttf")

const WARNA_BENAR := Color(0.24, 0.73, 0.42)
const WARNA_SALAH := Color(0.90, 0.28, 0.30)

@export var icon_size := 96.0
@export var text_size := 44
@export var flash_layar_saat_salah := true

var _flash: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash = ColorRect.new()
	_flash.color = Color(WARNA_SALAH, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_flash)


## Tampilkan efek jawaban BENAR: ikon centang, teks "+poin", kilauan, bin melompat hijau.
func show_correct(at: Vector2, points: int = 10, bin: CanvasItem = null) -> void:
	AudioManager.play_trash_success()
	_pop_icon(ICON_BENAR, at)
	_float_text("+%d" % points if points > 0 else "Benar!", at, WARNA_BENAR)
	_sparkles(at)
	if bin:
		_bin_bounce(bin)


## Tampilkan efek jawaban SALAH: ikon silang, teks "Salah!", bin bergoyang merah, layar berkedip.
func show_wrong(at: Vector2, bin: CanvasItem = null, text: String = "Salah!") -> void:
	_pop_icon(ICON_SALAH, at)
	_float_text(text, at, WARNA_SALAH)
	if bin:
		_bin_shake(bin)
	if flash_layar_saat_salah:
		_screen_flash()


# ------------------------------------------------------------------ internal

func _to_local_pos(at: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * at


func _pop_icon(tex: Texture2D, at: Vector2) -> void:
	var icon := TextureRect.new()
	icon.texture = tex
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size = Vector2.ONE * icon_size
	icon.pivot_offset = icon.size / 2.0
	icon.position = _to_local_pos(at) - icon.size / 2.0 + Vector2(0, -icon_size * 0.6)
	icon.scale = Vector2.ZERO
	add_child(icon)

	var tw := create_tween()
	tw.tween_property(icon, "scale", Vector2.ONE * 1.25, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(icon, "scale", Vector2.ONE, 0.10)
	tw.tween_interval(0.45)
	tw.set_parallel(true)
	tw.tween_property(icon, "modulate:a", 0.0, 0.25)
	tw.tween_property(icon, "position:y", icon.position.y - 20, 0.25)
	tw.chain().tween_callback(icon.queue_free)


func _float_text(text: String, at: Vector2, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", text_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.WHITE)
	label.add_theme_constant_override("outline_size", 12)
	add_child(label)
	label.size = Vector2(240, text_size * 1.4)
	var start := _to_local_pos(at) + Vector2(-120, -icon_size * 1.7)
	label.position = start

	var tw := create_tween().set_parallel(true)
	tw.tween_property(label, "position:y", start.y - 70, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tw.chain().tween_callback(label.queue_free)


func _sparkles(at: Vector2, count: int = 8) -> void:
	var center := _to_local_pos(at) + Vector2(0, -icon_size * 0.6)
	var colors := [Color("#f6d66b"), Color("#ffffff"), Color("#9be7b4")]
	for i in count:
		var s := TextureRect.new()
		s.texture = KILAU
		s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sz := randf_range(18.0, 32.0)
		s.size = Vector2(sz, sz)
		s.pivot_offset = s.size / 2.0
		s.modulate = colors[i % colors.size()]
		s.position = center - s.size / 2.0
		add_child(s)

		var angle := TAU * i / count + randf_range(-0.25, 0.25)
		var target := s.position + Vector2.from_angle(angle) * randf_range(70.0, 110.0)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(s, "position", target, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(s, "rotation", randf_range(-PI, PI), 0.55)
		tw.tween_property(s, "scale", Vector2.ZERO, 0.3).set_delay(0.3)
		tw.chain().tween_callback(s.queue_free)


func _bin_bounce(bin: CanvasItem) -> void:
	if bin is Control:
		bin.pivot_offset = bin.size * Vector2(0.5, 1.0)
	var base_scale: Vector2 = _base(bin, "scale")
	var tw := _new_bin_tween(bin)
	tw.tween_property(bin, "scale", base_scale * Vector2(1.12, 0.88), 0.08)
	tw.tween_property(bin, "scale", base_scale * Vector2(0.92, 1.10), 0.10)
	tw.tween_property(bin, "scale", base_scale, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tint(bin, Color(0.75, 1.25, 0.8))


func _bin_shake(bin: CanvasItem) -> void:
	var base_pos: Vector2 = _base(bin, "position")
	var tw := _new_bin_tween(bin)
	for offset in [-14, 12, -9, 6, -3]:
		tw.tween_property(bin, "position:x", base_pos.x + offset, 0.04)
	tw.tween_property(bin, "position", base_pos, 0.04)
	_tint(bin, Color(1.6, 0.45, 0.45))


# Simpan posisi/skala asli bin supaya tidak "bergeser" kalau efek dipanggil beruntun.
func _base(bin: CanvasItem, prop: String) -> Variant:
	var key := "_fx_base_" + prop
	if not bin.has_meta(key):
		bin.set_meta(key, bin.get(prop))
	return bin.get_meta(key)


func _new_bin_tween(bin: CanvasItem) -> Tween:
	if bin.has_meta("_fx_tween"):
		var old: Tween = bin.get_meta("_fx_tween")
		if old and old.is_valid():
			old.kill()
	bin.position = _base(bin, "position")
	bin.scale = _base(bin, "scale")
	var tw := create_tween()
	bin.set_meta("_fx_tween", tw)
	return tw


func _tint(node: CanvasItem, color: Color) -> void:
	var tw := create_tween()
	tw.tween_property(node, "self_modulate", color, 0.08)
	tw.tween_property(node, "self_modulate", Color.WHITE, 0.35)


func _screen_flash() -> void:
	var tw := create_tween()
	tw.tween_property(_flash, "color:a", 0.22, 0.06)
	tw.tween_property(_flash, "color:a", 0.0, 0.30)

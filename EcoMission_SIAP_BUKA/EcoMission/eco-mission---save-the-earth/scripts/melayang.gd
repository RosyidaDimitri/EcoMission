extends CanvasItem
## Bikin gambar bergerak naik-turun sambil sedikit miring.
## Bisa dipasang ke TextureRect MAUPUN Sprite2D.
## Cara pakai: drag file ini ke node gambar di panel Scene. Selesai.
## Atur gerakannya di panel Inspector (Tinggi, Durasi, Miring Derajat).
## Dibuat oleh: Putri Griselda

@export var tinggi := 15.0          ## seberapa tinggi naik (pixel)
@export var durasi := 1.0           ## detik untuk naik (turun juga sama)
@export var miring_derajat := 10.0  ## seberapa miring saat di atas (0 = tidak miring)
@export var mulai_acak := true      ## biar tiap sampah tidak gerak barengan

var _tween: Tween
var _y_awal: float


func _ready() -> void:
	_y_awal = get("position").y
	if is_class("Control"):
		set("pivot_offset", get("size") / 2.0)  # supaya miringnya dari tengah
	if mulai_acak:
		await get_tree().create_timer(randf_range(0.0, durasi)).timeout
	mulai()


func mulai() -> void:
	berhenti()
	_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.set_parallel(true)
	_tween.tween_property(self, "position:y", _y_awal - tinggi, durasi)
	_tween.tween_property(self, "rotation_degrees", miring_derajat, durasi)
	_tween.chain().tween_property(self, "position:y", _y_awal, durasi)
	_tween.parallel().tween_property(self, "rotation_degrees", 0.0, durasi)


## Panggil ini kalau sampah mau di-drag / dipindah supaya tidak "ditarik balik".
func berhenti() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	set("rotation_degrees", 0.0)

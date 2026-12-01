class_name TrashData
extends RefCounted
## Daftar semua asset sampah beserta kategorinya.
## Dibuat oleh: Putri Griselda (Asset Visual & Gameplay UI)
##
## Contoh pakai (di script gameplay):
##   var item = TrashData.get_random()
##   $SampahSprite.texture = load(item.texture)
##   if bin_category == item.category: benar  else: salah

const ORGANIK := "organik"
const ANORGANIK := "anorganik"
const B3 := "b3"

const ITEMS: Array[Dictionary] = [
	# ---------- ORGANIK ----------
	{"id": "buah", "nama": "Sisa Buah", "category": ORGANIK, "texture": "res://assets/trash/buah.svg"},
	{"id": "daun", "nama": "Daun Kering", "category": ORGANIK, "texture": "res://assets/trash/daun.svg"},
	{"id": "sayur", "nama": "Sisa Sayur", "category": ORGANIK, "texture": "res://assets/trash/sayur.svg"},
	{"id": "kulit_pisang", "nama": "Kulit Pisang", "category": ORGANIK, "texture": "res://assets/trash/kulit pisang.svg"},
	{"id": "cangkang_telur", "nama": "Cangkang Telur", "category": ORGANIK, "texture": "res://assets/trash/cangkang telur.svg"},
	{"id": "tulang_ikan", "nama": "Tulang Ikan", "category": ORGANIK, "texture": "res://assets/trash/tulang ikan.svg"},
	# ---------- ANORGANIK ----------
	{"id": "plastik_botol", "nama": "Botol Plastik", "category": ANORGANIK, "texture": "res://assets/trash/plastik botol.svg"},
	{"id": "plastik_cup", "nama": "Gelas Plastik", "category": ANORGANIK, "texture": "res://assets/trash/plastik cup.svg"},
	{"id": "kaleng", "nama": "Kaleng Minuman", "category": ANORGANIK, "texture": "res://assets/trash/kaleng.svg"},
	{"id": "kantong_plastik", "nama": "Kantong Plastik", "category": ANORGANIK, "texture": "res://assets/trash/kantong plastik.svg"},
	{"id": "botol_kaca", "nama": "Botol Kaca", "category": ANORGANIK, "texture": "res://assets/trash/botol kaca.svg"},
	# ---------- B3 ----------
	{"id": "obat", "nama": "Obat Kedaluwarsa", "category": B3, "texture": "res://assets/trash/obat.svg"},
	{"id": "jarum_suntik", "nama": "Jarum Suntik", "category": B3, "texture": "res://assets/trash/jarum suntik.svg"},
	{"id": "oli", "nama": "Oli Bekas", "category": B3, "texture": "res://assets/trash/oli.svg"},
	{"id": "baterai", "nama": "Baterai Bekas", "category": B3, "texture": "res://assets/trash/baterai.svg"},
	{"id": "lampu", "nama": "Lampu Bekas", "category": B3, "texture": "res://assets/trash/lampu.svg"},
	{"id": "kaleng_semprot", "nama": "Kaleng Semprot", "category": B3, "texture": "res://assets/trash/kaleng semprot.svg"},
]

## Tekstur tempat sampah dan papan label per kategori.
const BINS := {
	ORGANIK: {"bin": "res://assets/bins/organik.png", "label": "res://assets/ui/labels/label_organik.png"},
	ANORGANIK: {"bin": "res://assets/bins/anorganik.png", "label": "res://assets/ui/labels/label_anorganik.png"},
	B3: {"bin": "res://assets/bins/B3.png", "label": "res://assets/ui/labels/label_b3.png"},
}


static func get_random() -> Dictionary:
	return ITEMS.pick_random()


static func get_by_category(category: String) -> Array[Dictionary]:
	return ITEMS.filter(func(item): return item.category == category)


static func get_by_id(id: String) -> Dictionary:
	for item in ITEMS:
		if item.id == id:
			return item
	return {}

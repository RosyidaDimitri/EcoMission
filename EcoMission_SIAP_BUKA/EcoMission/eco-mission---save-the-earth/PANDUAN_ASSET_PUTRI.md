# Asset Visual & Gameplay UI — Putri Griselda

Isi tambahan untuk bagian **Asset Visual & Gameplay UI**. Tidak ada file lama yang diubah,
jadi aman di-merge dengan pekerjaan anggota lain.

## 1. Asset sampah baru (`assets/trash/`)
Gaya: flat + outline hitam tebal, menyamakan dengan sprite tempat sampah.

| Kategori  | Sudah ada                      | Tambahan baru                                  |
|-----------|--------------------------------|------------------------------------------------|
| Organik   | buah, daun, sayur              | kulit pisang, cangkang telur, tulang ikan      |
| Anorganik | plastik botol, plastik cup     | kaleng, kantong plastik, botol kaca            |
| B3        | obat, jarum suntik, oli        | baterai, lampu, kaleng semprot                 |

## 2. Ikon & asset pendukung (`assets/ui/`)
- `icons/` : benar, salah, bintang, hati, hati kosong, timer, pause, play, home, ulang
  (bisa dipakai juga oleh Hanifah untuk menu dan Joyce untuk Result: Play Again = `ulang`, Back to Menu = `home`)
- `labels/` : papan label `ORGANIK`, `ANORGANIK`, `B3` (font Fredoka Bold) untuk ditaruh di bawah tempat sampah
- `fx/kilau.svg` : bentuk kilauan untuk efek jawaban benar

## 3. Data sampah — `scripts/trash_data.gd`
Daftar semua sampah + kategorinya, supaya Rosyida tidak perlu menulis ulang:
```gdscript
var item = TrashData.get_random()        # {"id", "nama", "category", "texture"}
$Sampah.texture = load(item.texture)
if kategori_bin == item.category:        # TrashData.ORGANIK / ANORGANIK / B3
    benar
```

## 4. Feedback visual benar/salah — `scenes/feedback_visual.tscn`
1. Drag `feedback_visual.tscn` ke scene **Gameplay**, taruh paling bawah (biar tampil paling depan).
2. Panggil dari script gameplay saat sampah dimasukkan:
```gdscript
# BENAR: centang hijau + "+10" + kilauan + tempat sampah memantul
$FeedbackVisual.show_correct(posisi_layar, 10, $SpriteSampahOrganik)

# SALAH: silang merah + "Salah!" + tempat sampah bergoyang merah + layar berkedip
$FeedbackVisual.show_wrong(posisi_layar, $SpriteSampahB3)
```
`posisi_layar` bisa pakai `bin.global_position + Vector2(bin.size.x / 2, 0)`.

## 5. Scene demo — `scenes/demo_feedback.tscn`
Buka scene ini lalu tekan **F6**. Klik tempat sampah yang sesuai dengan sampah di tengah
untuk mencoba semua asset dan efeknya. Scene ini cuma untuk tes, bukan scene final.

## Sumber asset
- Asset tambahan di atas dibuat sendiri (SVG), bebas dipakai untuk project ini.
- Asset sampah lama berasal dari SVG Repo (svgrepo.com); cantumkan di Credits.

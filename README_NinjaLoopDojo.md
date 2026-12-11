# Ninja Loop Dojo (Godot 4, export Web)

Game action-puzzle 2D bertema perulangan (for, while, nested loop), dibuat di atas template NinjaAdventure.

## Cara menjalankan
1. Buka folder ini dengan Godot 4.x (project.godot). Biarkan Godot meng-import aset (pertama kali).
2. Tekan F5. Main scene: main.tscn.
3. Renderer sudah diubah ke **GL Compatibility** (wajib untuk export Web).

## Export Web
Project > Export > Add > Web > Export Project (nama file: index.html). Jalankan lewat server lokal
atau unggah ke itch.io (zip, centang "SharedArrayBuffer" bila diminta). Tidak bisa dibuka dengan double-click.

## Isi nama & foto di About
Edit konstanta PENGEMBANG dan DOSEN di `system/ui/about_screen.gd`, lalu ganti
`content/about/pengembang.png` dan `content/about/dosen.png` dengan foto asli.

## Kontrol
WASD/Panah: jalan, Spasi: tebas, K atau Q (atau tombol JURUS): buka Gulungan Jurus, Esc/P: jeda.
Layar sentuh: D-pad dan tombol TEBAS muncul otomatis di perangkat sentuh.

## Alur level
1. Desa Terlupakan: FOR (5 peti + 4 babi, jumlah pasti).
2. Rawa Kabut: WHILE + break (3 gelombang, jumlah musuh acak, awas infinite loop).
3. Kuil Mimpi Infinite: nested loop (for ronde + while pasukan) melawan bos.

## Struktur kode baru
- system/game_state.gd (autoload): ekonomi, progres, data level, soal ujian
- system/sfx.gd (autoload) + audio/sfx/*.wav (dibuat sendiri)
- system/loop/: level_game, loop_player, loop_enemy, loop_crate, pickup, gate, hud, jurus_panel
- system/ui/: level_select (+Toko Sensei), end_session (kuis + menang/kalah), about_screen
- main.gd: pengatur alur layar

Catatan: periksa lisensi Ninja Adventure Asset Pack pada paket aslinya dan cantumkan di About.

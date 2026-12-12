# Visual PRD - Scary Neighbor

Tanggal: 2026-12-13. Stage: outline, diagram, PRD untuk area awal (menu, lobby, HUD, basement).
Dokumen ini arah desain, bukan bukti implementasi. Implementasi dinilai di Studio oleh Owner.

## 1. Visi

Rumah tua dua lantai di ujung gang saat hujan malam. Lampu teras amber. Interior hangat yang mulai rusak. Basement dingin kehijauan. UI seperti kartu, label kunci, dan catatan kertas dari rumah itu sendiri.

Target: ilusi HD semi-realistis dalam batas Roblox. Bukan blocky lego jadul, bukan panel hitam statis, bukan UI template AI.

## 2. Palet

| Peran | Warna | Pakai |
| --- | --- | --- |
| Night indigo | 18,22,42 | langit, panel utama, bayangan |
| Night raised | 34,40,66 | kartu, panel sekunder |
| Porch amber | 255,205,112 | CTA, lampu teras, lock selesai |
| Rain teal | 112,225,205 | objective, fokus, petunjuk aman |
| Paper | 244,238,222 | teks utama, catatan |
| Muted blue grey | 190,196,214 | teks sekunder |
| Danger red | 255,112,105 | timer kritis, grabbed, monster |
| Ready green | 105,225,145 | ready, escape, stamina sehat |

Aturan: satu CTA amber penuh per layar. Merah hanya bahaya. Warna selalu ditemani simbol, huruf, atau bentuk. Saturasi ruangan ditahan agar kunci dan karakter fokus.

## 3. Tipografi

Display: Gotham Black untuk judul. Aksi: Gotham Bold. Isi: Gotham Medium. Minimum efektif 12 px. Teks ID dan EN terpanjang diuji overflow.

## 4. Matriks kamera

| State | FOV | Max zoom | Catatan |
| --- | --- | --- | --- |
| Lobby | 66 | 26 | orbit diorama teras |
| Countdown | 68 | 20 | roster + tips |
| RoleReveal | 68 | 20 | gerak lambat, kartu privat |
| Kid landscape | 70 | 16 | portrait 76 |
| Neighbor menyamar | sama Kid | 17 | HUD paritas |
| Monster | +4 | 19 | offset +0.35 |
| Hidden | - | 8 | offset -0.55 |
| Captured | 62 | tetap | kamera kurungan |
| Spectator | 70 | terclamp | landmark, director, free terbatas |

Angka hipotesis, divalidasi screenshot dan playtest.

## 5. HUD per state

- Lobby: slot peserta (6), nama, host atau BOT, kelas, level, Ready, panel setting tunggal, kartu kelas.
- Countdown: angka besar, roster, tips, Batal Siap.
- RoleReveal: kartu privat, simbol role, objective maksimal tiga baris, fade.
- Playing Kid: timer atas tengah (merah di bawah 60 detik), objective capsule 34 sampai 36 persen viewport, enam lock dot berwarna dan bersimbol, role chip kecil, stamina tipis kontekstual, inventory 4 slot 232 px compact atau 264 px desktop, ability cooldown, feed maksimal 3 fade dedupe, notify satu baris antre prioritas, pause kecil.
- Neighbor menyamar: identik Kid. Tidak ada outline, nameplate, prompt khusus.
- Monster: Grab muncul saat valid, Transform terbaca, objective berubah.
- Held: objective digenggam, wiggle bila aturan mengizinkan.
- Captured: kamera kurungan tetap, objective tunggu rescue.
- Spectator: director, landmark, free camera terclamp, grayscale lokal, roster dan status lock.
- Ended: hasil besar, Neighbor terungkap, statistik singkat, rematch, lobby, menu.

Larangan HUD Playing: minimap, objective permanen, feed ramai, panel tutorial permanen, tombol berserakan.

## 6. Matriks ruangan

| Ruangan | Landmark | Cahaya | Identitas warna |
| --- | --- | --- | --- |
| Teras dan lobby | enam podium, papan judul, string light | amber praktis | halaman malam basah |
| Foyer | tangga besar, jam dinding, cermin retak | lampu gantung hangat | kayu tua |
| Ruang tamu | sofa besar, perapian atau piano | lampu hangat | merah anggur desaturasi |
| Dapur | kulkas, meja makan | putih kehijauan berkedip | krem dingin |
| Kamar biru | tempat tidur berlapis, lemari hide | lampu meja, moonlight | biru desaturasi |
| Kamar mandi | bak, cermin, pipa | dingin | keramik |
| Kamar merah | furnitur berat, jendela | lampu redup | merah tua (bukan danger) |
| Ruang baca | rak buku, kursi baca | lampu baca | cokelat hangat |
| Loteng | celah atap, peti, balok | celah cahaya | debu |
| Basement | pintu enam lock, kurungan, generator | hijau pucat | dingin kehijauan |

## 7. Hierarki glow (affordance)

Tier 0 decor tanpa Neon gameplay. Tier 1 landmark rute. Tier 2 interactable lokal (item siluet, lemari celah teal tipis, lore note kertas). Tier 3 objective (kunci ring warna dan simbol, lock silinder, rescue lever amber, escape zona hijau transparan). Tier 4 danger publik (Monster coat dan mata merah kecil, held dan captured highlight merah, trap pelat dan tanda seru, grab windup merah transparan, transform partikel ungu lokal).

## 8. Register concept image

Concept image adalah kompas, bukan aset. Tidak disalin ke game.

| ID | File | Isi | Status |
| --- | --- | --- | --- |
| C1 | `docs/design/concepts/c1-exterior-lobby.png` | eksterior rumah dan teras lobby malam hujan | dihasilkan |
| C2 | `docs/design/concepts/c2-basement-door.png` | pintu basement enam lock, kurungan, generator | dihasilkan |
| C3 | `docs/design/concepts/c3-hud-playing.png` | HUD Playing ramping di atas gameplay koridor rumah | dihasilkan |
| C4 | `docs/design/concepts/c4-topdown-map.png` | peta top-down lantai utama dan basement | dihasilkan |

Aturan angle produksi: tiap ruangan minimal entry, chase, objective, reverse angle. Tiap role minimal lobby, playing, threat angle. Tiap interaksi minimal before, during, after.

## 9. Acceptance criteria (area ini)

- Pemain baru bisa menjawab dalam 3 detik: saya di ruangan apa, objective saya apa, benda ini bisa diambil atau dekorasi, kunci cocok lock mana, lemari ini hide atau tidak, rekan ini held atau captured atau normal, Monster windup atau jalan, basement terbuka atau belum, tombol utama layar ini apa.
- Tidak ada nameplate saat Playing.
- Tidak ada highlight untuk rekan normal atau Neighbor menyamar.
- HUD tidak menutup joystick, jump, ability, inventory.
- Satu CTA per layar.
- Teks ID dan EN tidak overflow.

## 10. Batas jujur

- Concept image AI bukan screenshot Roblox.
- MeshPart hero, SurfaceAppearance, tekstur PBR, decal, audio butuh upload, moderasi, asset ID nyata.
- Photorealistic penuh tidak dijanjikan. Avatar tetap bahasa bentuk Roblox.
- Semua angka FOV, stud, clearance menunggu playtest.

---
name: sn-game-design
description: Prinsip desain Scary Neighbor (social deduction horror 6 pemain, role Kid dan Neighbor, kunci berwarna dan basement, pacing 7 sampai 9 menit, informasi asimetris, bot adil). Gunakan saat mendesain mekanik, role, balance, atau economy ronde.
---

# Game Design

## Fantasi

Enam pemain masuk rumah tua saat hujan malam. Lima Kid, satu Neighbor menyamar. Kid mencari kunci berwarna, membuka lock basement, rescue, escape. Neighbor berbaur, sabotase, transform Monster, grab, trap, mencegah escape.

Ketegangan utama: ketidakpastian sosial, bukan jumpscare. Siapa yang terlalu diam, siapa yang gelangnya kembar, siapa yang membantu terlalu sempurna.

## Peserta

- Ronde ideal 6: 5 Kid, 1 Neighbor.
- Solo dan 2 pemain hanya playtest, bukan mode kompetitif.
- Bot mengisi slot, berlabel BOT, tidak memulai ronde, tidak menghitung gate manusia.
- Jumlah kunci dan threshold kemenangan diskalakan per peserta.

## Win condition

Kid menang bila mayoritas Kid awal escape atau masuk basement sesuai aturan final. Escape minoritas bukan kemenangan penuh. Neighbor menang bila Kid tersisa tertangkap sebelum mayoritas escape, atau waktu habis sebelum threshold. Disconnect, AFK, spectator, captured, escaped, held masuk denominator eksplisit.

## Objective Kid

1 Cari kunci berwarna dan bersimbol. 2 Bawa fisik, kapasitas terbatas. 3 Pasang ke lock yang cocok. 4 Rescue rekan held atau captured. 5 Masuk basement atau escape. 6 Identifikasi Neighbor menyamar dari perilaku, gelang, rute, bluff.

## Objective Neighbor

1 Menyamar dan berbaur. 2 Ambil, sembunyikan, atau sabotase kunci terbatas. 3 Fake action agar terlihat membantu. 4 Transform Monster saat siap. 5 Grab, bawa ke kurungan, trap, jaga basement. 6 Kembali menyamar dengan cooldown dan risiko saksi.

## Pacing

Timer 7 sampai 9 menit untuk map prosedural kecil, kecuali balance manusia membuktikan perlu berubah. Fase awal menyamar, fase tengah berpencar, fase akhir basement berbahaya. Timer memerah di bawah 60 detik. Petunjuk kunci terakhir hanya saat satu lock tersisa atau waktu sedikit, tanpa bocor posisi exact terlalu awal.

## Kelas Kid

Scout (cepat, buka rute), Detective (hint terkuantisasi, bukan oracle), Bagger (kapasitas kunci 2), Brave (pertahanan, stun, rescue), Leader (dukungan, ping publik terbatas). Gelang kelas terlihat. Neighbor menyamar memakai gelang kelas yang benar-benar hadir, dengan paritas mekanik penuh.

## Anti-slop desain

Jangan menambah mekanik checklist. Tanya dulu: apakah pemain merasakannya? apakah terbaca dalam tiga detik? apakah menghapus mekanik lain? Jangan ada panel tutorial permanen, minimap, atau objective feed ramai.

## Metode ideation (diadopsi dari creative-ideation)

Saat butuh ide, pilih satu metode bernama dan jalankan dengan sengaja, bukan brainstorming bebas:

- Constraint removal: hapus satu batasan inti, lihat apa yang terbuka.
- Inversion: balik tujuan atau role, lalu periksa apakah masih seru.
- Mashup: gabungkan dua loop dari genre berbeda, uji apakah konflik atau sinergi.
- Player fantasy: mulai dari kalimat "pemain ingin terasa seperti...", turunkan mekanik.
- Worst idea: tulis ide terburuk, cari benih yang bisa diselamatkan.
- Reference abstraction: ambil satu game referensi, tulis hanya kurva pacing dan bentuk loop-nya, buang seluruh ekspresinya, lalu bangun ulang dengan dunia sendiri.

Setiap ide dicatat dengan metode asalnya dan dinilai: clarity, fit Roblox, distinctiveness, fun menit pertama, replay/social, feasibility, mobile, safety, IP, testability. Simpan yang menang di `docs/design/concepts/`, bukan di chat.

# Round 006

Tanggal: 2026-12-13
Target area: ClassSelect per pemain, HUD matrix penuh per fase, kamera per state
Stage awal -> stage akhir: 8 Audit POV statis -> 5 Plan Lock bersyarat (PLAN round, Builder ditahan)
Jenis: PLAN round

## Yang dikerjakan

- Baca rantai loop penuh: LOOP_BRIEF, LOOP_CONTRACT, STATE, STATUS_MATRIX, DECISIONS, LESSONS, MAN_QUESTIONS, round 004 dan 005, ROUND_TEMPLATE. Muat skill `sn-loop-protocol`.
- Delegasi Planner: `sn-producer` petakan tiket prioritas blocker dan gate Builder, `sn-gameplay` rancang ClassSelect per pemain lawan global, `sn-design` susun PRD HUD Fase A dan B plus profil kamera dan kritik anti-slop 9 temuan.
- Orchestrator verifikasi baseline mandiri sebelum tulis plan: test Luau dan Rojo build dijalankan nyata, bukan percaya klaim round 5.
- Tulis plan di `docs/design/classselect-hud-camera-plan-round6.md`: keputusan ClassSelect per pemain, diagram dua dimensi RoundState kali PersonalView, tabel transisi 9 event, validasi intent OpenClassCard CloseClass SelectClass, field participant viewingClass dan selectedClassId, softlock guard, HUD Fase A data nyata lawan Fase B payload server, tabel kamera 19 state berlabel HIPOTESIS, kritik anti-slop, migrasi RoundState.ClassSelect dihapus, gate Builder, acceptance criteria T-FLOW-101 sampai 112 plus kriteria statis dan Studio.
- Plan Lock bersyarat, bukan Plan Lock penuh. Bagian dikunci orchestrator: view per pemain, hapus opener, intent dan idempotensi, pilihan tidak pernah publik, bot tidak ubah kelas manusia, paksa tutup view saat ReadyGate, HUD pisah fase, kamera Kid dan Neighbor wajib sama persis. Bagian ditahan untuk Owner: konflik resolver, kelas samaran Neighbor, UX auto unready, persistensi pilihan, paritas kamera final, pause MainMenu, Spectator director.
- Tidak ada kode game disentuh. Tidak poles map, tidak poles HUD penuh, tidak sentuh angka kamera final. Semua angka kamera dan ukuran berlabel HIPOTESIS menunggu screenshot MAN-R5-01.
- Tutup putaran: STATUS_MATRIX flow dan UI, STATE, DECISIONS, LESSONS, MAN_QUESTIONS MAN-R6-01 sampai 04, round log ini.

## Bukti

- File: `docs/design/classselect-hud-camera-plan-round6.md`, delegasi `sn-producer` sesi `ses_d92827724ffendKAQRJtxzOB8h`, `sn-gameplay` sesi `ses_d92827722ffepYfworN7Szcz65`, `sn-design` sesi `ses_d92827721ffeiFnywSV1kwCpaG`.
- Perintah: `C:\Users\LENOVO\.aftman\bin\luau-full\luau.exe tests/luau/run.luau`. Luau tidak ada di PATH mesin ini, jalan lewat folder aftman luau-full yang ditemukan dari `Get-Command` dan listing folder.
- Output: 39 passed, 0 failed (event_bus 7, flow 27, hud_matrix 5), exit 0. Rojo: `rojo build default.project.json -o` ke temp, exit 0, 49844 byte. `git status --short` kosong sebelum tulis dokumen putaran ini.
- Test lokal dan build lokal adalah gate lokal. Bukan bukti visual bagus, bukan bukti enak dimainkan, bukan bukti layak publish, bukan bukti HUD atau kamera benar di Studio.

## Celah ditemukan

- QA-06 belum putus Owner. Plan sekarang kunci opsi A per pemain sebagai Plan Lock bersyarat. Konflik resolver tetap terbuka: dua pemain kelas sama, kelas samaran Neighbor, UX auto unready, persistensi pilihan. Tanpa jawaban itu, resolver RolePayload tidak boleh diimplementasikan final.
- QA-01 HUD penuh: client belum require HudMatrix. Plan pisah Fase A yang boleh dibangun dari data nyata sekarang lawan Fase B wajib payload server dulu. Timer ronde butuh `roundEndsAtServer`, lockDot butuh progress publik, inventory dan ability butuh payload privat, feed dan notify butuh event terstruktur tersaring. Belum ada satu pun di server sekarang.
- QA-02 kamera: tidak ada profil di kode. Semua FOV dan zoom di PRD lama hipotesis. Zoom Neighbor menyamar 17 tertulis lawan Kid 16 ditandai oracle baru: beda 1 zoom bisa jadi penanda role lewat jarak kamera. Plan batalkan kunci angka itu, wajib sama persis sesudah screenshot berdampingan.
- Substate pemain runtime (Hidden, Transforming, Channeling, Stunned, Held, Captured, Escaped, Spectator, QueueSpectator) tetap hanya enum dan baris matrix. Kamera dan HUD untuk mereka tidak boleh dikunci sebelum server punya runtime-nya dan screenshot dua client ada.
- MAN-R5-01 screenshot Studio per state plus ponsel portrait, landscape pendek, desktop belum ada dari Owner. Separuh temuan QA-01 QA-02 QA-11 tetap dugaan geometri sampai pandang nyata ada.

## Yang diperbaiki

- Dokumen plan round 6 tertulis lengkap stage 1 sampai 5 untuk area ClassSelect, HUD, kamera: outline, diagram mermaid, PRD, acceptance criteria, kritik anti-slop 9 temuan, Plan Lock bersyarat. Ini tugas administratif tertulis yang terbukti, bukan fitur game selesai.
- Keputusan tercatat di DECISIONS: opsi A per pemain, tolak global sadar risiko dan siapa pun tutup, HUD fase A dan B urutan timer lockDot inventory ability stamina feed notify substate, paritas kamera Kid Neighbor dibatalkan angka zoom 17 lama.
- Pelajaran baru di LESSONS: state global satu pemain tidak boleh kunci gate orang lain, beda kecil kamera adalah oracle wajib assert paritas, matrix V tidak berarti boleh dibangun tanpa data, baseline wajib direproduksi mandiri.
- Pertanyaan Owner baru MAN-R6-01 sampai 04 dengan opsi A dan B atau C, rekomendasi, dan dampak bila dibiarkan.
- Status matrix flow dan UI naik penanda plan saja ke stage 5 Sedang dimaksimalkan dengan celah jujur. Bukan klaim HUD atau kamera sudah dibangun.

## Celah tersisa

- Implementasi server ClassSelect per pemain belum ada: tidak ada field viewingClass atau selectedClassId, tidak ada intent SelectClass, tidak ada OwnSelection privat, tidak ada resolver preferensi, tidak ada test T-FLOW-101 sampai 112 ditulis.
- RoundState.ClassSelect masih global di kode dan test T-FLOW-002 020 021 masih ekspektasi lama. Migrasi ke PersonalView belum dikerjakan, ditahan gate Builder seksi 9 plan.
- HUD Fase A belum dibangun: client masih panel tengah statis tanpa HudMatrix. Kamera profil belum ada file CameraProfile. Tidak ada CurrentCamera di src sampai Builder kamera jalan.
- Validator payload allowlist QA-08, seed ronde Random.new QA-09, urutan broadcast dan private QA-05, teks error internal: plan seksi 8 tandai boleh Plan Lock teknis tanpa screenshot, belum diimplementasikan putaran ini karena jenis PLAN.
- Clock server lawan client untuk countdown dan timer ronde belum terbukti dua client. Toleransi usulan kurang dari 1 detik HIPOTESIS.
- Gamepad, portrait layout final, teks terpanjang ID dan EN overflow: semua menunggu screenshot.

## Blocker atau keputusan yang butuh Owner

- MAN-R5-01: Owner screenshot Studio per state plus POV ponsel dan desktop belum ada. Blokir HUD penuh final, kamera final, polish map.
- MAN-R6-01 konflik preferensi kelas dan MAN-R6-02 kelas samaran Neighbor: blokir Plan Lock penuh resolver ClassSelect.
- MAN-R6-03 auto unready dan persistensi pilihan, MAN-R6-04 paritas kamera dan pause MainMenu dan Spectator director: default plan tertulis, butuh Owner putuskan sebelum final.
- Blocker lama tetap: image generation 403 dan 429, concept image C1 sampai C4 tertunda. Kerja teks dan kode tidak terblokir.

## Audit berikutnya

- Urutan aman: Owner jawab MAN-R6-01 dan 02, lalu putaran 7 Builder server deterministik tanpa screenshot (allowlist QA-08, seed QA-09, urutan broadcast QA-05). Builder ClassSelect dan HUD Fase A hanya sesudah itu plus screenshot untuk angka final.
- Audit Studio sesudah screenshot: paritas kamera Kid lawan Neighbor berdampingan, HUD Fase A per state ponsel dan desktop, kamera tidak tembus dinding, Spectator dan QueueSpectator tidak bisa intip kunci.
- Status fitur tetap Sedang dimaksimalkan. Kata selesai hanya untuk dokumen plan tertulis di round ini.

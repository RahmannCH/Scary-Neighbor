# Decisions

Format: tanggal, konteks, opsi, pilihan, alasan, dampak, pemutus.

## 2026-12-13 - Acuan desain

Konteks: BRIEF.md lokal (mulai dari nol) konflik dengan brief Hermes (desain lengkap).
Pilihan: brief Hermes jadi acuan desain, pipeline fase lokal jadi proses.
Alasan: brief Hermes paling lengkap dan sudah memuat keputusan Owner sebelumnya.
Dampak: `private/HERMES_FULL_BRIEF.md` dibaca loop. Pipeline lokal dipakai untuk urutan fase.
Pemutus: Owner (via percakapan) lalu orchestrator menetapkan detail.

## 2026-12-13 - Repo publik dan sanitasi

Konteks: `RahmannCH/Scary-Neighbor` PUBLIC dan kosong.
Pilihan: sanitasi. Brief asli dan konteks pribadi masuk `private/` yang gitignored.
Alasan: melindungi privasi Owner.
Dampak: dokumen publik memakai sapaan netral "Owner".
Pemutus: Owner.

## 2026-12-13 - Loop berhenti

Pilihan: berhenti saat jumlah putaran ATAU jam ATAU sentinel `loop/STOP` ATAU `BLOCKER: MAN`.
Pemutus: Owner.

## 2026-12-13 - Otonomi driver

Pilihan: `--auto` dibatasi project dir, commit dan push tiap putaran.
Pemutus: Owner.

## 2026-12-13 - Dua gerakan per putaran

Pilihan: tiap putaran Planner lalu Builder dengan gate Plan Lock. Tangga kematangan stage 1 sampai 9.
Alasan: Owner ingin logic bertahap matang dulu sebelum eksekusi kode.
Pemutus: Owner.

## 2026-12-13 - Model agent

Pilihan: semua agent ikut model default session (`9router/Bansos`) sampai Owner mengganti per agent di `opencode.json`.
Alasan: konfigurasi minimal dulu, mudah diubah nanti.
Pemutus: orchestrator (asumsi).

## 2026-12-13 - Brief OpenCode 32-33 menjadi acuan aktif

Konteks: Owner menyerahkan `OPENCODE_FULL_BRIEF_SCARY_NEIGHBOR.md` dengan revisi arah 13 Desember dini hari (bagian 32) dan siang (bagian 33).
Pilihan: brief baru mengalahkan arah visual dan flow lama bila bertentangan. Hierarki: instruksi Owner terbaru, brief baru, brief lama, pipeline loop lokal. Aturan keamanan, IP, larangan asset ID karangan, dan larangan cap selesai tidak pernah kalah.
Alasan: revisi memuat keputusan eksplisit Owner: Play sheet dan server browser, lobby kecil 6, HUD v2, realistic pipeline, bot prioritas terakhir, screenshot Play layar penuh.
Dampak: tiket Play sheet dan server browser menjadi prioritas; HUD v2 menunggu screenshot; bot stub dibekukan; brief mentah disimpan di `private/` karena publik repo.
Pemutus: Owner.

## 2026-12-13 - Driver loop diberi lock, heartbeat, dan process tree kill

Konteks: driver sebelumnya bisa mati diam diam karena warning git diperlakukan fatal, child process yatim setelah timeout, dan dua driver bisa rebutan STATE dan git.
Pilihan: lockfile PID `loop/driver.lock`, heartbeat `loop/heartbeat.json`, batas jam eksplisit, `taskkill /T /F` saat timeout, error git Continue.
Alasan: loop harus terbukti jalan dari PID, heartbeat, commit, bukan klaim.
Dampak: `scripts/run-loop.ps1`.
Pemutus: orchestrator.

## 2026-12-13 - Boot UI sebelum remote
Konteks: brief 33.3 mencatat kegagalan v0.8 karena client menunggu remotes sebelum ScreenGui, server membuat remotes sesudah map.
Pilihan: server membuat remotes sebelum map dan lighting. Client merender menu dulu lalu menunggu remotes di task terpisah dan mencetak `[SN] Client UI ready`.
Dampak: `src/client/Main.client.luau`, `src/server/Main.server.luau`.
Pemutus: orchestrator dari temuan brief.


Konteks: area flow adalah akar kegagalan v0.7 (lobby tidak terasa, bot auto-start, UI bertumpuk, notifikasi ganda).
Opsi: (A) langsung kode dengan asumsi, (B) dokumen outline saja, (C) PRD plus diagram plus kritik anti-slop lalu Plan Lock.
Pilihan: C.
Alasan: tangga kematangan wajib, stage 5 harus dicapai sebelum Builder. Kritik anti-slop menemukan 16 masalah nyata sebelum kode ditulis.
Dampak: 20 keputusan terkunci (L1-L20) di `docs/design/flow-plan-lock.md`, 11 hal ditunda untuk Owner, putaran berikut masuk implement.
Pemutus: orchestrator di bawah aturan loop, Owner untuk hal yang ditunda.

## 2026-12-13 - Objective capsule mengecil, bukan banner permanen

Konteks: visual PRD menetapkan capsule 34 sampai 36 persen viewport, brief melarang objective permanen.
Pilihan: capsule penuh 4 detik setelah berubah, lalu ikon plus satu baris 22 persen, maksimal dua perubahan per 10 detik.
Alasan: menjaga keterbacaan tanpa menutupi layar.
Dampak: ukuran final HUD menunggu Studio playtest.
Pemutus: orchestrator (keputusan desain, bisa diubah Owner).

## 2026-12-13 - Satu event bus untuk feed dan notify

Konteks: v0.7 gagal karena event yang sama muncul di banner dan feed.
Pilihan: satu event bus, satu kunci dedupe. Feed hanya event dunia, notify hanya event personal.
Alasan: mencegah duplikasi secara struktural, bukan dengan if tambahan.
Pemutus: orchestrator dari pelajaran v0.7.

## 2026-12-13 - Kurasi skills Hermes

Konteks: registry 252 skill dari 3 sumber. `.agents` (119) otomatis terbaca opencode, hermes (147) tidak.
Pilihan: kurasi, bukan daftar semua folder. Yang relevan diadopsi ke skill `sn-*` proyek. Detail per skill di `docs/design/skills-audit.md`.
Alasan: mencegah double job, tabrakan nama (overlap nama hanya 12), dan noise deskripsi asing di tiap sesi. Enam skill L0-L5 tidak ada filenya di disk sehingga hanya metodenya yang diadopsi ke `sn-loop-protocol`.
Dampak: `sn-roblox-studio` baru. `sn-luau-roblox`, `sn-audit-qa`, `sn-ui-ux`, `sn-game-design`, `sn-loop-protocol` diperkaya. Tabel routing skill ditambahkan ke `AGENTS.md` agar pemuatan deterministik.
Pemutus: orchestrator berdasarkan arahan Owner untuk mengaudit dan mengimplementasikan dengan logika yang tidak bertabrakan.

## 2026-12-13 - Softlock guard berbasis manusia, bukan roster

Konteks: audit QA round 2 menemukan Ended terkunci saat end screen kosong, ReadyGate dan ClassSelect terkunci saat manusia terakhir keluar tetapi bot tetap ada, dan RoleReveal kosong bisa masuk Playing.
Pilihan: hitung manusia untuk settle room, ClassSelect dilepas saat pembuka keluar, Ended ditinggalkan bila tidak ada manusia yang bisa bertindak, RoleReveal tanpa manusia tidak pernah masuk Playing.
Alasan: roster berisi bot bukan bukti ada manusia yang bisa melanjutkan ronde. AC-05 melarang softlock pada roster kosong dan semua spectator.
Dampak: `RoundStateMachine.luau` (`settleEmptyRoom`, `leaveEndedIfUnreachable`, `_classOpener`), test T-FLOW-014, 016, 017, 019, 020.
Pemutus: orchestrator dari audit QA, tetap bisa diubah Owner lewat playtest.

## 2026-12-13 - Role acak dengan seed server, manusia didahulukan

Konteks: assignment deterministik membuat manusia pertama selalu Neighbor, bocor lewat urutan roster publik.
Pilihan: Park-Miller LCG terinjeksi (`seededRandom`), Neighbor selalu manusia bila ada manusia, seed tidak pernah masuk payload publik atau privat.
Alasan: identitas Neighbor tidak boleh bisa diprediksi dari payload publik (AC-06, AC-20).
Dampak: `defaultAssignRoles` menerima fungsi random, test T-FLOW-018 membuktikan distribusi atas 40 seed.
Pemutus: orchestrator dari audit QA.

## 2026-12-13 - Audit POV statis round 5, fix deterministik saja

Konteks: putaran 4 sudah punya client playtest panel dan map runtime, tetapi belum ada audit POV dari kode. PRD round 5 di `docs/design/audit-pov-prd-round5.md` kunci scope audit statis dulu.
Opsi: (A) poles map dan HUD penuh sekarang dari koordinat saja, (B) rombak ClassSelect jadi per pemain sekarang, (C) audit statis client dan map, fix hanya deterministik R5-03 di client, temuan besar ditunda sampai screenshot Studio. Opsi A dan B ditolak untuk round ini.
Pilihan: C.
Alasan: panel tengah, kamera absen, ClassSelect global, dan map basement tertutup adalah keputusan desain dan bukti pandang. Poles buta dari angka koordinat mengulang kesalahan v0.7. Fix R5-03 cukup dari kode: `countdownText()` tanpa render penuh, `b.Active = false` sebelum fire, notice clear hanya bila state berubah, fallback role teks menunggu.
Dampak: file baru `docs/design/audit-client-pov-round5.md` dan `docs/design/audit-map-pov-round5.md`. QA verdict tidak ada P0 atau P1 baru dari fix, P2 baru tombol mati jalur budget server, kunci per tombol, notice burst. MAN-R5-01 screenshot Studio jadi penentu polish berikutnya.
Pemutus: orchestrator (asumsi di bawah Plan Lock round 5), keputusan ClassSelect QA-06 tetap milik Owner.

## 2026-12-13 - Plan Lock bersyarat ClassSelect per pemain, HUD Fase A dan B, paritas kamera (putaran 6)

Konteks: QA-06 ClassSelect global jebakan non-opener dan QA-12 pilih kelas mati dari audit round 5. Delegasi `sn-gameplay` usulkan ClassSelect turun jadi tampilan per pemain di atas RoundState Lobby. Delegasi `sn-design` pisah HUD Fase A (data nyata sekarang) lawan Fase B (butuh payload server). Delegasi `sn-producer` kunci gate Builder: screenshot dan keputusan Owner jadi syarat HUD penuh dan kamera.
Opsi: (A) ClassSelect per pemain, pilihan privat OwnSelection, hapus opener global. (B) pertahankan global sadar risiko. (C) siapa pun tutup kartu. Orchestrator pilih A sebagai Plan Lock bersyarat, tolak B dan C untuk implementasi.
Pilihan: A bersyarat. Bagian dikunci orchestrator: view per pemain bukan RoundState, hapus opener, nama intent OpenClassCard CloseClass SelectClass (ConfirmClass tidak dibuat), idempotensi double tap, selectedClassId tidak pernah publik, bot tidak bisa ubah kelas manusia, paksa tutup view saat ReadyGate. HUD dibagi Fase A boleh sekarang tanpa payload baru dan Fase B wajib payload server dulu urutan timer lockDot inventory ability stamina feed notify substate. Kamera Kid dan Neighbor menyamar wajib sama persis. Angka zoom 17 tertulis lama untuk Neighbor menyamar dibatalkan sebagai oracle, nilai final tunggu screenshot.
Alasan: gate tidak boleh dibekukan satu pembaca kartu, jebakan non-opener hilang secara struktur bukan timeout, pilihan kelas tidak bocor karena tidak pernah masuk payload publik, paritas kamera menutup oracle timing dan jarak.
Dampak: plan di `docs/design/classselect-hud-camera-plan-round6.md`. Test baru terdaftar T-FLOW-101 sampai 112 belum ditulis. Keputusan Owner masih terbuka dan blokir Plan Lock penuh untuk resolver: konflik preferensi kelas boleh sama atau unik, kelas samaran Neighbor dari Kid hadir atau katalog penuh, UX auto unready, persistensi pilihan. Screenshot MAN-R5-01 tetap syarat HUD penuh, kamera final, polish map.
Pemutus: orchestrator di bawah aturan loop putaran 6 PLAN. Keputusan resolver tetap milik Owner.

## 2026-12-13 - Server deterministik dulu tanpa screenshot (putaran 7)

Konteks: QA-05 urutan broadcast dan private, QA-08 guard payload nama field saja, QA-09 seed waktu plus roundId. Plan round 6 seksi 8 langkah 1 tandai tiket ini boleh jalan tanpa screenshot, ClassSelect dan HUD penuh dan kamera tetap ditahan MAN-R6 plus MAN-R5-01.
Opsi: (A) poles HUD dan kamera dulu dari koordinat saja, (B) tiket deterministik server dulu tanpa screenshot, (C) tunggu screenshot untuk semua kerja. Orchestrator pilih B.
Pilihan: B. `Random.new` inject dari Main.server, fallback CLI persisten per mesin di RoundStateMachine `new()`. `Payloads.assertPublic` allowlist bentuk PublicSnapshot persis plus denylist lapis dua plus tolak name token rahasia. `publicSnapshot` kirim `queueCount` saja, bukan queue id mentah. Semua jalur private-first konsisten, `broadcast()` return boolean, flag `publicDirty` retry tiap tick driver sampai sukses. Error intent ke client teks generik Indonesia, alasan internal hanya warn server.
Alasan: tiga tiket ini murni deterministik dari kode dan test, tidak butuh pandang Studio. Bocor queue id, pick deterministik pertama, dan broadcast reject permanen adalah bug struktur yang bisa ditutup sekarang tanpa tebakan visual.
Dampak: test T-FLOW-022/023/024, 42 passed 0 failed, Rojo 53015 byte exit 0. Audit QA verdict QA-05/08/09 tutup sebagian. P2 allowlist domain nilai, normalisasi name, payload siklik, rolePayloadFor stale tetap terbuka. ClassSelect per pemain, HUD penuh, kamera belum disentuh.
Pemutus: orchestrator di bawah aturan loop putaran 7 BUILD. Keputusan resolver ClassSelect tetap milik Owner.

## 2026-12-13 - P2 allowlist domain ditunda (putaran 7)

Konteks: audit QA temukan allowlist bentuk kunci belum tutup domain nilai state, number, gate. Di luar diff minimal tiket QA-08 putaran ini.
Pilihan: tunda ke putaran berikut, catat sebagai P2 terbuka. Tiket putaran 7 berhenti di allowlist bentuk plus denylist lapis dua.
Alasan: diff minimal tiket deterministik, domain nilai butuh putaran kecil terpisah dengan acceptance criteria sendiri.
Dampak: celah P2 tercatat di round-007 dan STATUS_MATRIX. Wajib ditutup sebelum Fase B HUD.
Pemutus: orchestrator (asumsi di bawah Plan Lock round 6), bisa diubah Owner lewat audit berikutnya.


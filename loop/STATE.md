# State

Round terakhir: 6
Area aktif: Plan Lock bersyarat ClassSelect per pemain, HUD matrix Fase A dan B, kamera per state di `docs/design/classselect-hud-camera-plan-round6.md`. PLAN round, kode belum disentuh.
Stage aktif: 5 Plan Lock bersyarat. Builder ditahan sampai konflik kelas dan kelas samaran Neighbor diputus Owner dan MAN-R5-01 screenshot Studio masuk untuk HUD penuh dan kamera. Gate lokal round 6 terverifikasi mandiri: 39 test lulus, Rojo build 49844 byte. Gate lokal bukan bukti visual bagus atau enak dimainkan.
Blocker: image generation (403 cx/gpt-image, 429 gemini image, provider 9Router sedang tidak tersedia). Concept image C1-C4 tertunda. Kerja teks dan kode tidak terblokir. Screenshot Studio per state plus POV ponsel dan desktop menunggu Owner (MAN-R5-01). Keputusan konflik resolver ClassSelect menunggu Owner (MAN-R6-01 dan MAN-R6-02).
Rencana putaran berikut: putaran 7 Builder server deterministik bila Plan Lock teknisnya beres (validator allowlist QA-08, seed Random.new QA-09, urutan broadcast dan private QA-05), tanpa screenshot. Builder ClassSelect, HUD Fase A, dan kamera hanya sesudah Owner jawab MAN-R6 dan screenshot MAN-R5-01 masuk. Jangan poles map atau HUD penuh sebelum screenshot. Jangan menyatakan fitur selesai sebelum bukti Studio ada.

## Sesi playtest 2026-12-13

- Mulai loop: 11.20 WITA. Batas loop: 12.30 WITA.
- Paket playtest: `ScaryNeighbor.rbxlx` di root proyek, client `src/client/Main.client.luau`, map runtime dibangun server di `Main.server.luau`.
- Catatan Rojo: project file dengan node Part di Workspace ditolak Rojo 7.7.1 di mesin ini (Failed to deserialize JSON). Map dibuat runtime oleh server sebagai gantinya. Jangan taruh Part di `default.project.json`.
- Catatan project file: line ending harus LF, bukan CRLF, setelah python dump atau edit PowerShell. Git checkout versi LF bekerja normal.

## Sesi 8 jam

- Mulai: 2026-12-13 01:31 WITA.
- Batas: 2026-12-13 09:31 WITA (8 jam).
- Driver: `scripts/run-loop.ps1 -Rounds 100 -UntilHour 09:31 -MaxMinutesPerRound 45`.
- Tiap putaran Planner dulu (outline, diagram, PRD, kritik, Plan Lock) baru Builder (implement, test, audit POV, polish).
- Commit dan push tiap putaran.

## Catatan

- P0 selesai: loop engine terpasang. Kurasi skills selesai. Visual PRD ada di `docs/design/visual-prd.md`.
- Round 2: fondasi implementasi flow (Rojo scaffold, shared contracts, server state machine, 30 test). Round 3: server driver tick, fix Ended tanpa manusia, cleanup EventBus. Round 4: paket playtest (client UI, map runtime, .rbxlx). Sesi lanjutan setelah restart: tambah test regresi BLOCKER menjadi 38 test, buat round log 002 dan 003 yang hilang. Round 5: audit POV statis (stage 8), fix closeClass hanya opener (T-FLOW-021, 39 test), timer Countdown client, fallback role jujur, `.luaurc` tambah globals Roblox.
- Timeout pada round driver 1 (20261213-021423). Periksa `loop/logs/round-20261213-021423.out.log`.
- StyLua masih melaporkan diff format pada `Main.server.luau` dan `RoundStateMachine.luau` dari kerja playtest sebelum restart. Belum diformat ulang agar tidak menabrak kerja sesi playtest. Agenda format terpisah.
- Timeout pada round driver 1 (20261213-113021). Periksa D:\Programming\Scary Neighbor\loop\logs\round-20261213-113021.out.log.
- Timeout pada round driver 3 (20261213-114448). Periksa D:\Programming\Scary Neighbor\loop\logs\round-20261213-114448.out.log.

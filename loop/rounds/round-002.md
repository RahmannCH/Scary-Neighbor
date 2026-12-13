# Round 002

Tanggal: 2026-12-13
Target area: Flow menu, lobby, class select, ready, countdown, role reveal, playing, ended, rematch (implementasi fondasi)
Stage awal -> stage akhir: 5 Plan Lock -> 6 Implement, 7 Test lokal
Jenis: BUILD round

## Yang dikerjakan

- Scaffold Rojo di `default.project.json`: ReplicatedStorage/Shared dari `src/shared`, ServerScriptService/Server dari `src/server`, StarterPlayerScripts/Client dari `src/client`. Map runtime belum ada di putaran ini.
- Shared contract di `src/shared/StateNames.luau` (enum ronde dan substate pemain, prioritas base, aturan overlay), `src/shared/Payloads.luau` (daftar payload publik dan privat, larangan field role di payload publik), `src/shared/EventBus.luau` (satu bus feed dan notify dengan dedupe key), `src/shared/HudMatrix.luau` (visibility matrix per state sebagai data).
- Server round state machine murni di `src/server/RoundStateMachine.luau`: transisi R1 sampai R14 dengan guard, snapshot roster saat countdown, cancel dengan alasan, antrean QueueSpectator, rematch dengan denominator akhir layar, dan RolePayload yang hanya privat per pemain.
- Glue Roblox di `src/server/Main.server.luau`: remote `RoundIntent`, `RoundPublic`, `RoundPrivate`, validasi intent dan rate limit 10 per detik, bot stub lobby, fan-out snapshot publik yang lolos `Payloads.assertPublic`.
- Test Luau di `tests/luau/run.luau`, `flow_test.luau`, `event_bus_test.luau`, `hud_matrix_test.luau`.

## Bukti

- File: `default.project.json`, `src/shared/StateNames.luau`, `src/shared/Payloads.luau`, `src/shared/EventBus.luau`, `src/shared/HudMatrix.luau`, `src/server/RoundStateMachine.luau`, `src/server/Main.server.luau`, `tests/luau/*.luau`.
- Perintah: `rojo build default.project.json -o build-test.rbxlx`, `luau.exe tests/luau/run.luau`, `luau-analyze.exe` pada file `src`, StyLua `--check src tests`.
- Output: Rojo build sukses. Test 30 passed, 0 failed (20 flow, 5 event bus, 5 HUD). Analyze exit 0 pada shared dan state machine. StyLua exit 0.

## Celah ditemukan

- Audit adversarial QA setelah implementasi pertama menemukan 4 BLOCKER: tidak ada driver server untuk Countdown dan RoleReveal, Ended bisa terkunci permanen, ReadyGate dan ClassSelect terkunci bila manusia terakhir keluar sementara bot tetap ada, dan role Neighbor deterministik dari urutan join (oracle).
- GAP yang belum tertutup: substate pemain dan denominator Spectator saat Playing (AC-13, P15), belum ada UI client, guard payload hanya berbasis nama field, EndResult belum lengkap, test glue server belum ada.

## Yang diperbaiki

- Semua BLOCKER diatas diperbaiki di putaran lanjutan yang sama dan sudah ter-commit sebagai round 3 leftover. Detailnya dicatat di round log 003.
- Validasi awal di putaran ini: `Payloads.assertPublic` menolak field terlarang di payload publik di kedalaman apa pun.

## Celah tersisa

- Belum ada UI client di putaran ini (client playtest masuk kemudian di round 4).
- Substate pemain saat Playing belum ada: Active, Hidden, Channeling, Transforming, Stunned, Held, Captured, Escaped, Spectator. Kid yang disconnect saat Playing belum masuk Spectator permanen dan belum tetap di denominator mayoritas.
- `assertRolePayload` belum dipanggil di jalur kirim privat. `PUBLIC_PAYLOADS` dan `PRIVATE_PAYLOADS` masih dokumentasi, belum validator bentuk.
- EndResult belum membawa outcome, reveal Neighbor, statistik, dan MVP.
- Test glue server (rate limit, intent salah bentuk, intent dari non roster) belum ada.
- Angka durasi Countdown (15 detik) dan RoleReveal (4.5 detik) masih default, menunggu keputusan Owner dan playtest.

## Blocker atau keputusan yang butuh Owner

- Tidak ada blocker baru. Keputusan yang masih ditunda ada di `loop/MAN_QUESTIONS.md` poin 6.

## Audit berikutnya

- Putaran 3 lanjutan: driver server, fix softlock, fix oracle role, fix EventBus unsubscribe, tambah test regresi.
- Lalu audit POV client dan map runtime setelah playtest Studio.

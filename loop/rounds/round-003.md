# Round 003

Tanggal: 2026-12-13
Target area: Flow menu, lobby, class select, ready, countdown, role reveal, playing, ended, rematch (perbaikan BLOCKER hasil audit QA, lanjutan round 2)
Stage awal -> stage akhir: 6 Implement -> 7 Test lokal
Jenis: BUILD round

## Yang dikerjakan

- Server driver di `src/server/Main.server.luau` baris 235-262: `task.spawn` loop 0.1 detik yang memanggil `finishCountdown` saat waktu countdown habis dan `revealDone` saat waktu reveal habis, lalu broadcast snapshot dan payload privat. `endRound` dari win condition belum ada, tetap stub sampai win condition ditulis.
- `RoundStateMachine.luau` diperbaiki: `leaveEndedIfUnreachable` mencegah Ended terkunci saat tidak ada manusia yang bisa bertindak, `settleEmptyRoom` berbasis hitungan manusia (bukan panjang roster), ClassSelect dilepas saat pembuka keluar (`removeFromOrder` plus `_classOpener`), RoleReveal kosong tidak bisa masuk Playing, dan antrean QueueSpectator menyimpan identitas bot (`admitQueued` tidak lagi selalu `isBot = false`).
- Role assignment tidak lagi deterministik dari urutan join: `seededRandom` (Park-Miller) terinjeksi, Neighbor selalu manusia bila ada manusia, bot tidak pernah jadi Neighbor saat ada manusia, seed tidak pernah masuk payload.
- `EventBus.luau` diperbaiki: unsubscribe mencari listener berdasarkan referensi (bukan index yang bergeser), `drain` membebaskan key yang sudah terkuras, eviction memakai antrean urutan sisip.
- Test regresi permanen ditambahkan di sesi lanjutan: T-FLOW-016 (Ended tidak softlock saat end screen kosong), T-FLOW-017 (tidak ada manusia di ReadyGate kembali ke Lobby), T-FLOW-018 (role tidak bisa diprediksi dari urutan join, 40 seed), T-FLOW-019 (RoleReveal tanpa manusia tidak masuk Playing), T-FLOW-020 (ClassSelect dilepas saat pembuka keluar), test QueueSpectator bot setelah admit, dan dua test EventBus (unsubscribe berdua, key setelah drain). Nama test HUD yang kembar diganti unik T-HUD-001a sampai 001e.

## Bukti

- File: `src/server/RoundStateMachine.luau`, `src/server/Main.server.luau`, `src/shared/EventBus.luau`, `tests/luau/flow_test.luau`, `tests/luau/event_bus_test.luau`, `tests/luau/hud_matrix_test.luau`.
- Perintah: probe perilaku BLOCKER 1-4 di luar repo (sudah dihapus), `luau.exe tests/luau/run.luau`, `rojo build default.project.json -o build-test.rbxlx`, `luau-analyze.exe` pada shared dan state machine.
- Output: probe BLOCKER 1-4 semua OK (distribusi Neighbor 20 alice, 20 bob atas 40 seed). Test 38 passed, 0 failed dari sesi ini (26 flow, 7 event bus, 5 HUD), ditambah 1 test dari sesi playtest paralel (T-FLOW-021 opener-only close) menjadi 39 passed saat diverifikasi ulang. Rojo build sukses. Analyze exit 0 pada shared dan state machine. StyLua masih melaporkan diff format pada `Main.server.luau` dan `RoundStateMachine.luau` dari kerja playtest sebelum restart, file itu milik sesi playtest dan tidak diformat ulang di putaran ini agar tidak menabrak kerja sesi lain.

## Celah ditemukan

- Audit QA sebelum perbaikan: 4 BLOCKER dan 7 GAP. BLOCKER terbukti dengan probe sebelum perbaikan (Ended terkunci, ReadyGate terkunci, RoleReveal kosong bisa masuk Playing, Neighbor oracle).
- Sesi sebelumnya sempat timeout tanpa round log. Log ini dibuat belakangan dari bukti commit `6a0c8fa` dan hasil probe ulang.

## Yang diperbaiki

- Semua BLOCKER 1 sampai 4 tertutup di level state machine dan driver. EventBus unsubscribe dan reuse key setelah drain diperbaiki dan kini punya test.
- QueueSpectator bot mempertahankan identitas bot setelah admit, kini punya test.

## Celah tersisa

- Substate pemain saat Playing dan guard chat anti-ghosting belum ada. Disconnect Kid saat Playing belum jadi Spectator permanen di denominator (AC-13, P15).
- Guard payload masih berbasis nama field. Payload dengan nilai role di field netral bisa lolos. `assertRolePayload` belum terhubung ke jalur kirim privat.
- EndResult belum lengkap (outcome, reveal Neighbor, statistik, MVP).
- Test glue server (rate limit, intent salah bentuk) belum ada.
- Client playtest sudah ada dari round 4, tetapi belum terbukti di Studio dan belum punya kartu QueueSpectator, kamera director, atau HUD matrix nyata. Angka FOV dan ukuran HUD masih hipotesis.

## Blocker atau keputusan yang butuh Owner

- Tidak ada blocker baru. Durasi Countdown dan RoleReveal masih default sesuai catatan di `loop/MAN_QUESTIONS.md` poin 6.

## Audit berikutnya

- Audit POV client dan map runtime setelah Owner playtest di Studio.
- Lalu substate pemain, guard chat fail-closed, dan EndResult.

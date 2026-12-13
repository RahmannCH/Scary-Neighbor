# Round 9 (sinkronisasi brief OpenCode 32-33)

Tanggal: 2026-12-13
Target area: acuan brief, boot UI, driver loop
Jenis: SYNC + BUILD round

## Yang dikerjakan

- Brief baru `OPENCODE_FULL_BRIEF_SCARY_NEIGHBOR.md` dibaca penuh dan disalin ke `private/` (tidak dipublikasikan karena memuat konteks pribadi).
- Hierarki acuan ditetapkan: instruksi Owner terbaru, lalu brief baru 32-33, lalu brief lama, lalu pipeline loop lokal. Aturan keamanan, IP, larangan asset ID karangan, dan larangan cap selesai tidak pernah kalah.
- Boot UI diperbaiki: server membuat `RoundIntent`, `RoundPublic`, `RoundPrivate` sebelum map dan lighting. Client merender menu lebih dulu, mencetak `[SN] Client UI ready`, lalu menunggu remotes di task terpisah.
- Driver `scripts/run-loop.ps1` diperbaiki: lockfile PID `loop/driver.lock`, heartbeat `loop/heartbeat.json`, batas jam eksplisit tanpa geser satu hari, timeout memakai `taskkill /T /F` untuk seluruh process tree, error git atau push bersifat Continue bukan fatal.
- `loop/STOP` dibersihkan.

## Bukti

- Driver syntax OK (PowerShell parser).
- Uji driver 0 putaran: heartbeat `{"pid":19452,"round":0,"status":"exited"...}`, lockfile dilepas setelah exit.
- Test Luau: 55 passed, 0 failed.
- Rojo build: sukses, `ScaryNeighbor.rbxlx` 81807 byte.

## Diff keputusan brief baru vs lama (ringkas)

| Area | Lama | Baru (32-33) | Dampak |
| --- | --- | --- | --- |
| Entry flow | Main Menu langsung ke lobby | Main Menu, Play, Play sheet Quick Join, Create Server, Join Server | Play sheet dan server browser jadi tiket desain berikutnya |
| Lobby | Lobby teras enam slot | Lobby kecil 6 peserta, kode, akses, host START, minimal atau full | Lobby server state perlu ditambah |
| Role acak | Saat countdown selesai | Setelah peserta terkunci, sebelum reveal | Sudah sesuai urutan server kita, tetap diverifikasi |
| HUD | HUD ramping Kid | HUD v2: timer atas, 6 lock dot, portrait kiri bawah, 4 slot tengah bawah, prompt kanan bawah, objective capsule singkat | HUD penuh dikerjakan setelah screenshot |
| Visual | HD layering | Realistic pipeline: PBR plus LightingStyle Realistic plus post-processing hemat, EditableMesh atau GLB bila akun mendukung | Part blocky harus diakui jujur sampai aset didukung |
| Bot | Prioritas utama | Prioritas terakhir, jaga tidak merusak build | Bot stub dibekukan, fokus non-bot |
| Bukti | Screenshot edit Studio | Wajib screenshot Play layar penuh | Semua klaim visual menunggu screenshot Owner |

## Celah tersisa

- Play sheet, server browser, kode lobby, password lobby, Create dan Join server belum ada di kode.
- HUD v2 penuh belum ada. Client masih panel playtest.
- Lobby server (kode, akses, host start, minimal atau full) belum ada.
- Multi-place, reserved server, MemoryStore, MessagingService hanya fondasi opt-in, belum diuji.
- EditableMesh, GLB import, PBR upload butuh akun dan izin Owner.
- Belum ada screenshot Play layar penuh. Status visual tetap menunggu Studio playtest.

## Blocker atau keputusan yang butuh Owner

- Screenshot Play layar penuh per state.
- Jawaban MAN-R6-01 sampai 04 (resolver ClassSelect, kamera paritas).
- Keputusan DataStore, audio, report inbox, icon, thumbnail, maturity, server size, reserved server.

## Audit berikutnya

- Loop semalam: Play sheet plan lalu implement, lobby server, HUD v2 Fase A, QA adversarial tiap putaran.

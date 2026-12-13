# Round 005

Tanggal: 2026-12-13
Target area: audit POV client dan map runtime statis, fix client deterministik R5-03
Stage awal -> stage akhir: 5 Plan Lock -> 8 Audit POV statis
Jenis: BUILD round (audit tertulis plus fix deterministik)

## Yang dikerjakan

- Audit POV statis client playtest, acuan PRD round 5 di `docs/design/audit-pov-prd-round5.md`. Hasil di `docs/design/audit-client-pov-round5.md`.
- Audit POV map runtime dari koordinat server, hasil di `docs/design/audit-map-pov-round5.md`. Semua kesimpulan visual berlabel dugaan sampai screenshot Studio ada.
- Fix client R5-03 di `src/client/Main.client.luau`: helper `countdownText()` dipakai loop body.Text tiap 1 detik tanpa render penuh dan tanpa rebuild tombol, `b.Active = false` sebelum fire intent, notice dibersihkan hanya bila state berubah, fallback role teks menunggu dipertahankan ("Menunggu role..." dan "Role belum diterima").
- QA regression verdict: tidak ada P0 atau P1 baru dari fix R5-03. Dokumen audit client dan map itu tugas administratif tertulis. Bukan bukti fitur layak publish.

## Bukti

- File: `docs/design/audit-pov-prd-round5.md`, `docs/design/audit-client-pov-round5.md`, `docs/design/audit-map-pov-round5.md`, `src/client/Main.client.luau`.
- Perintah: luau di `C:\Users\LENOVO\.aftman\bin\luau-full\luau.exe`, lalu `luau.exe tests/luau/run.luau`. Rojo 7.7.1 build ke `ScaryNeighbor.rbxlx`.
- Output nyata QA R5-04: 39 passed, 0 failed (event_bus 7, flow 27, hud_matrix 5). Rojo build OK, `ScaryNeighbor.rbxlx` 49844 byte.
- Test lokal dan build lokal adalah gate lokal. Bukan bukti visual bagus, bukan bukti enak dimainkan, bukan bukti layak publish.

## Celah ditemukan

- P1 ditunda QA-01: panel tengah 42x52 persen tampil di semua state termasuk Playing. Client tidak require HudMatrix. Timer, lockDot, inventory, ability, feed, pause hilang dari kode. roleChip dan objective hanya teks body.
- P1 ditunda QA-02: kamera per state absen. Pencarian `CurrentCamera`, `FieldOfView`, `CameraMinZoom`, `CameraMaxZoom` di `src/` nol hasil.
- P1 ditunda QA-06: ClassSelect adalah state global satu server dan hanya opener boleh tutup kartu setelah patch disk sesi sebelum. Non-opener terjebak di layar kartu tanpa tombol Ready atau keluar. Butuh keputusan Owner: ClassSelect per pemain atau global.
- P1 ditunda QA-10: anti-ghosting belum ada, bukan aman. Tidak ada guard chat, ping, kamera spectator, atau kontrol nameplate di kode.
- P1 dugaan QA-11: mobile tombol piksel tetap, utama 280x54 dan sekunder 200x40, panel `ClipsDescendants` bisa potong target sentuh. Label dugaan sampai screenshot ponsel portrait dan landscape pendek ada.
- Map: basement tertutup fondasi dan baseplate tanpa lubang atau tangga, roof slab rata 60x1x48, interior gelap hanya 2 PointLight (teras dan basement glow tersegel), semua Part default SmoothPlastic tanpa Material eksplisit.
- P2 baru dari fix R5-03: tombol mati jalur drop budget server 10 intent per detik (tap pertama fire intent, tap kedua mati tanpa retry UI), kunci per tombol bukan per panel (dua tombol beda masih bisa dobel intent dalam satu render), notice burst lintas state (dua snapshot cepat bisa campur isi notice).

## Yang diperbaiki

- Countdown: `countdownText()` hitung sisa dari `countdownEndsAt`, guard `endsAt <= 0` tampil "Menghitung mundur...". Loop `task.wait(1)` hanya tulis `body.Text`, tidak panggil `render()` penuh, tombol Batal Siap tidak dibuat ulang tiap detik.
- Tombol: `b.Active = false` sebelum `fire(intent)` di `src/client/Main.client.luau`. Satu instance mati permanen, render berikutnya bangun tombol baru yang aktif.
- Notice: handler publik simpan `prevState`, kosongkan `noticeText` hanya bila state berubah.
- Fallback role: RoleReveal tanpa payload tampil "Menunggu role...", Playing tampil "Role belum diterima". Tidak klaim Kid palsu.
- Tidak ada P0 atau P1 baru dari fix menurut verdict QA R5-04.

## Celah tersisa

- HUD penuh per matrix, kamera per state, ClassSelect per pemain vs global, anti-ghosting, layout mobile responsif, validator payload allowlist, seed ronde dari waktu, QueueSpectator UI: semua ditunda, lihat seksi Ditunda di `docs/design/audit-client-pov-round5.md` dan seksi 4 di `docs/design/audit-map-pov-round5.md`.
- Pilih kelas masih mati: lima kartu kelas teks statis, tidak ada intent pilih kelas, semua Kid hardcoded Scout.
- Client countdown sumber waktu masih `os.clock()` server vs client, belum terbukti meleset tanpa Studio dua client.
- Urutan broadcast publik vs privat belum disamakan di server. Error text mentah Inggris internal masih tampil ke pemain lewat notice.
- Substate pemain runtime (Held, Captured, Spectator, Hidden, Channeling, Transforming, Stunned, Escaped) belum ada. Baru enum dan baris matrix.
- Patch disk belum commit dari sesi sebelum round 5 tetap di working tree: `.luaurc` tambah globals Roblox, `tests/luau/*` diperluas (event_bus, flow, hud_matrix), server `closeClass(id)` opener-only di `Main.server.luau` dan `RoundStateMachine.luau`, plus edit loop STATE, STATUS_MATRIX, DECISIONS, LESSONS dari sesi lanjut. Itu bukan kerja baru round 5. Jangan salah kira sebagai bukti round 5.
- Round log 002 dan 003 hilang pada awal round 5 (`loop/rounds/` hanya 001 dan 004 sebelum round ini). Saat tutup round 5, file `loop/rounds/round-002.md` dan `round-003.md` sudah ada di disk sebagai untracked dari sesi sebelum, isinya rujukan commit lama. Tetap catat hilang asal, jangan buat ulang dari tebakan. Belum commit.

## Blocker atau keputusan yang butuh Owner

- MAN-R5-01: Owner screenshot Studio per state plus POV ponsel dan desktop belum ada. Blokir visual tetap. Tanpa itu, map dan HUD penuh tidak dipoles buta.
- Keputusan Owner QA-06: ClassSelect per pemain vs global, sebelum HUD penuh dikerjakan.
- Blocker lama tetap: image generation 403 dan 429, concept image C1-C4 tertunda. Kerja teks dan kode tidak terblokir.

## Audit berikutnya

- Urutan aman: Owner screenshot Studio dulu, lalu polish map dari bukti pandang. Atau putaran 6 PLAN untuk ClassSelect per pemain vs global plus HUD matrix penuh plus kamera per state, baru implement.
- Audit POV Studio sesudah screenshot: spawn, teras, dalam foyer dan living, orbit lobby, tiap state di ponsel dan desktop.
- Status fitur tetap Sedang dimaksimalkan atau Menunggu Studio playtest sesuai baris matrix. Kata selesai hanya untuk dokumen audit tertulis di round ini.

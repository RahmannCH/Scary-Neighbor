# Round 4 (paket playtest)

Tanggal: 2026-12-13
Target area: client UI playtest, map runtime, file .rbxlx
Stage awal -> stage akhir: 5 Plan Lock (flow) -> 7 Test (build)
Jenis: BUILD round

## Yang dikerjakan

- Client playtest `src/client/Main.client.luau`: panel tengah per state (MainMenu sampai Ended), tombol intent valid, roster dan gate dari snapshot publik, RoleReveal dari payload privat. Nameplate dan highlight tidak disentuh.
- Map runtime di `src/server/Main.server.luau`: Lighting malam, baseplate, porch, fondasi rumah, lantai foyer dan ruang tamu, pintu dan pit basement, dinding depan berlubang pintu 9 stud, dinding samping dan belakang, atap, hedge, SpawnLocation lobby, dua PointLight.
- `ScaryNeighbor.rbxlx` dibangun ke root proyek (49 KB). Workspace di project file tetap kosong karena Rojo 7.7.1 menolak node Part di mesin ini. Detail diagnosis di `loop/STATE.md`.

## Bukti

- Test: `luau.exe tests/luau/run.luau` 30 passed, 0 failed.
- Build: `rojo build default.project.json -o ScaryNeighbor.rbxlx` sukses, 48964 byte.
- File: `ScaryNeighbor.rbxlx`, `src/client/Main.client.luau`, `src/server/Main.server.luau`.

## Celah ditemukan

- Rojo 7.7.1 di path ini menolak project file berisi Part di Workspace, termasuk versi minimal. Python dump dan CRLF membuat diagnosis lebih sulit. Solusi: map runtime dari server.
- Python `json.dump` menulis project file yang ditolak Rojo meski valid secara JSON. Hindari menulis `default.project.json` lewat Python di mesin ini.
- Client memakai `Activated:Connect` per render dengan Destroy tombol lama. Risiko double-fire bila render cepat tidak teruji di Studio.

## Yang diperbaiki

- Semua Part project file dihapus, diganti map runtime deterministik.
- Client direstrukturisasi: tombol dibuat ulang dan dibersihkan per render, tidak menumpuk.
- STATE diperbarui sampai round 3, leson Rojo dicatat.

## Celah tersisa

- Belum ada playtest Studio. Visual, collision, spawn, kamera, dan rasa flow belum terbukti dari POV pemain.
- Playing masih label teks. Kunci, lock, basement, grab, rescue, escape, trap, hide belum ada.
- Bot hanya stub lobby 2 id. Tidak ada bot gameplay.
- Client belum diuji dengan server nyata. Urutan remote di Studio Catatan queue: client menampilkan queue count dari snapshot, server sudah admit queue saat cancel atau ended.

## Blocker atau keputusan yang butuh Owner

- Concept image C1-C4 tertunda (provider 9Router image error).
- Owner perlu buka `ScaryNeighbor.rbxlx` di Studio, Play, lalu kirim screenshot tiap state.

## Audit berikutnya

- Putaran 5: audit POV client dan map runtime, periksa spawn dan kamera.
- Lalu gameplay kunci dan lock basement, bot stub, visual HD awal.

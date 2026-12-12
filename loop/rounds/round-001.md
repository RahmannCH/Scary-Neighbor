# Round 001

Tanggal: 2026-12-13
Target area: Flow menu, lobby, class select, ready, countdown, role reveal, playing HUD, ended, rematch
Stage awal -> stage akhir: 1 Outline -> 5 Plan Lock
Jenis: PLAN round

## Yang dikerjakan

- `sn-gameplay` menulis `docs/design/flow-state-machine.md` (361 baris): state kanonik, diagram ASCII dan mermaid, tabel transisi R1-R15 dan P1-P18 dengan syarat masuk, syarat batal, payload, HUD, kamera, prompt, chat atau ping, bot decision, test. Termasuk HUD visibility matrix, aturan bot, edge case, anti-ghosting per state, 20 acceptance criteria, dan daftar test T-FLOW/T-PLAY/T-GHOST/T-HUD/T-BOT.
- `sn-design` menulis `docs/design/flow-prd.md` (998 baris): per layar tujuan, hierarki, layout responsive, copy, state interaksi, animasi, accessibility, acceptance criteria. Ditutup kritik anti-slop 16 temuan (K1-K16).
- Orchestrator memverifikasi kedua dokumen (baris, em dash nol, struktur) lalu menulis `docs/design/flow-plan-lock.md` berisi 20 keputusan terkunci (L1-L20), 11 hal yang ditunda untuk Owner, urutan implementasi, dan gate putaran berikut.

## Bukti

- File: `docs/design/flow-state-machine.md`, `docs/design/flow-prd.md`, `docs/design/flow-plan-lock.md`
- Perintah: `(Get-Content f).Count`, regex hitung em dash, grep heading
- Output: flow-state-machine 361 baris, emdash 0, 2 blok mermaid. flow-prd 998 baris, emdash 0, 14 heading bagian, temuan K1-K16. flow-plan-lock 20 keputusan.

## Celah ditemukan

- Objective capsule 34 sampai 36 persen viewport bertabrakan dengan larangan objective permanen.
- Lobby menumpuk roster, kartu kelas, dan setting dalam satu layar.
- Feed dan notify masih bisa menampilkan event yang sama (bug v0.7).
- QueueSpectator belum punya UI sehingga bisa membeku tanpa arah.
- Portrait hanya diberi FOV, belum layout.
- HUD scale 115 persen bisa menutup kontrol di layar sempit.
- Disconnect saat Held atau Captured belum punya aturan final.
- Rejoin dalam ronde yang sama belum diputuskan.

## Yang diperbaiki

- Plan level: K1 tampil sebagai L8 (capsule mengecil), K2 sebagai L9, K6 sebagai L10, K11 sebagai L11, K13 sebagai L12, K4 sebagai L13, K5 sebagai L14, K14 sebagai L18.
- Semua temuan anti-slop punya keputusan plan atau masuk daftar ditunda.

## Celah tersisa

- Belum ada kode. Belum ada `default.project.json`, `src/`, atau `tests/luau`.
- 11 keputusan ditunda (durasi state, disconnect Held/Captured, rejoin, rematch threshold, host public, AFK Playing, Neighbor disconnect, ready reset, denominator solo, FOV Held dan MainMenu, voice chat).
- Angka FOV, zoom, dan ukuran HUD masih hipotesis menunggu Studio playtest.
- Blocker image generation masih aktif, concept image belum dibuat.

## Blocker atau keputusan yang butuh Owner

- Tidak ada blocker untuk putaran ini. Daftar keputusan ditunda masuk `loop/MAN_QUESTIONS.md`.
- Blocker lama: image generation (403 cx/gpt-image, 429 gemini image).

## Audit berikutnya

- Putaran 2: masuk stage 6 untuk area flow. Scaffold Rojo, shared contract (enum state, tipe payload, event bus dedupe), server round state machine dengan test T-FLOW lebih dulu.
- Audit POV flow dan security payload setelah implementasi pertama.

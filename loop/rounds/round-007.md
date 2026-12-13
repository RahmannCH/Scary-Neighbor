# Round 007

Tanggal: 2026-12-13
Target area: server deterministik QA-05, QA-08, QA-09
Stage awal -> stage akhir: 5 Plan Lock bersyarat -> 6 Implement plus 7 Test lokal untuk tiket deterministik saja. Builder ClassSelect, HUD, kamera tetap ditahan gate.
Jenis: BUILD round

## Yang dikerjakan

- Target dari `docs/design/classselect-hud-camera-plan-round6.md` seksi 8 langkah 1: tiket server deterministik QA-05, QA-08, QA-09 boleh jalan tanpa screenshot. ClassSelect per pemain, HUD Fase A, kamera tidak disentuh (gate MAN-R6 plus MAN-R5-01).
- Baseline awal putaran: 39 passed 0 failed, Rojo 49844 byte, HEAD 067b602.
- QA-09 matematika ronde: `Main.server` inject `Random.new():NextInteger(1,n)`. `RoundStateMachine` hapus seed waktu plus roundId, fallback CLI persisten per mesin di `new()` (counter maju lintas ronde), `finishCountdown` pakai `self._random` persisten. Test T-FLOW-022 diperkuat: pick ikut suntikan bukan clock, tanpa suntikan pick bervariasi lintas 10 ronde.
- QA-08 guard payload: `Payloads.assertPublic` jadi allowlist bentuk PublicSnapshot persis plus denylist lapis dua plus tolak name token rahasia. `publicSnapshot` queue id mentah jadi `queueCount`. Client `queueLines` baca `queueCount`. Test T-FLOW-023, 024.
- QA-05 urutan kirim: semua jalur private-first konsisten (intent, PlayerAdded, boot, driver). `broadcast()` return boolean. Error intent ke client teks generik Indonesia, alasan internal hanya warn server. Fix audit: flag `publicDirty` retry broadcast tiap tick driver sampai sukses, semua jalur hormati return plus warn.
- Di tengah putaran, commit sesi lain atau driver `15dd3da` (pesan salah label "loop: round-006") masuk berisi batch 1 kerja R7: Payloads allowlist, RoundStateMachine queueCount plus fallback awal, Main.server Random.new plus urutan private-first batch 1, client queueCount, test T-FLOW-022/023/024, PLUS file probe QA `tests/luau/_probe_r7.luau` yang tidak terdaftar di `run.luau`. Working tree sekarang berisi fix batch 2 plus penghapusan probe.

## Bukti

- File: sesi subagent `sn-code` ses_d927d3f89ffevU5PPqrssvIm7n, `sn-qa` ses_d9277cbf3ffe5o2xv0gNzoMSeP, `sn-code` fix ses_d92724ab8ffeAsvbQABiG3l2WK. Kode: `src/server/Main.server.luau`, `src/server/RoundStateMachine.luau`, `src/shared/Payloads.luau`, `src/client/Main.client.luau`, `tests/luau/flow_test.luau`.
- Perintah: `luau.exe tests/luau/run.luau`. Rojo build `default.project.json`.
- Output: 42 passed 0 failed (flow 30, event_bus 7, hud_matrix 5). Rojo build 53015 byte exit 0. Test hijau adalah gate lokal, bukan bukti enak dimainkan, bukan bukti visual bagus, bukan bukti layak publish.
- Catatan commit: `15dd3da` dari sesi lain berisi batch 1 plus probe `_probe_r7.luau`. Probe dihapus di working tree putaran 7, tidak terdaftar di `run.luau` dan tidak masuk verifikasi 42 test.

## Celah ditemukan

- Audit QA `sn-qa` verdict: QA-05, QA-08, QA-09 ketiganya "tutup sebagian". Dua P1 laten diperbaiki di batch 2 (fallback deterministik, broadcast reject permanen). Sisa QA dicatat di bawah.
- P2 allowlist domain nilai: allowlist bentuk kunci belum tutup domain nilai state, number, gate. Nilai di luar enum atau range bisa lolos bila bentuk kunci benar.
- P2 normalisasi name: token rahasia ditolak persis, varian normalisasi belum bukti tertutup.
- P2 payload siklik: `findForbidden` stack overflow pada payload siklik belum bukti tertutup.
- P2 `rolePayloadFor` stale untuk rejoin QueueSpectator belum bukti tertutup.
- Jalur `nil` random `defaultAssignRoles` mati tapi masih ada di kode. Bukan jalur aktif putaran ini, tetap celah audit.
- Urutan RemoteEvent antar event belum bukti Studio. `Random.new` non-determinisme antar server belum bukti Studio dua client.

## Yang diperbaiki

- Tugas administratif terbukti: test T-FLOW-022, 023, 024 tertulis, 42 passed 0 failed, kabel QA-05 private-first plus `publicDirty` retry, kabel QA-08 allowlist plus `queueCount`, kabel QA-09 `Random.new` inject plus fallback persisten. Ini bukti test dan kode lokal, bukan klaim fitur game selesai.
- Probe QA `_probe_r7.luau` dihapus dari working tree. Pesan commit `15dd3da` salah label "loop: round-006" dicatat sebagai fakta sesi, bukan hasil putaran 7.

## Celah tersisa

- QA-05, QA-08, QA-09 tutup sebagian menurut audit QA. P2 allowlist domain nilai, normalisasi name, payload siklik, `rolePayloadFor` stale rejoin QueueSpectator belum tertutup.
- ClassSelect per pemain belum ada. HUD penuh belum ada. Kamera belum ada. Semua tetap ditahan gate MAN-R6 dan MAN-R5-01.
- Urutan RemoteEvent dan `Random.new` lintas server belum bukti Studio dua client.

## Blocker atau keputusan yang butuh Owner

- MAN-R5-01 screenshot Studio per state plus POV ponsel dan desktop belum ada. Blokir HUD penuh final, kamera final, polish map.
- MAN-R6-01 sampai 04 (konflik preferensi kelas, kelas samaran Neighbor, auto unready dan persistensi, paritas kamera) belum diputus Owner. Blokir Plan Lock penuh resolver ClassSelect.
- Image generation masih bermasalah. Concept image C1 sampai C4 tertunda. Kerja teks dan kode tidak terblokir.

## Audit berikutnya

- Owner jawab MAN-R6 lalu Builder ClassSelect.
- Perbaiki P2 allowlist domain nilai, payload siklik, `rolePayloadFor` stale sebelum Fase B.
- Playtest Studio dua client untuk urutan RemoteEvent plus `Random.new` lintas server.

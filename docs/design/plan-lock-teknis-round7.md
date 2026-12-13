# Plan Lock Teknis Round 7: Validator Nilai, Seed Neighbor, Urutan Kirim

Tanggal: 2026-12-13. Jenis: PLAN + BUILD round. Stage awal 5 Plan Lock bersyarat -> stage akhir 5 Plan Lock teknis, lalu 7 Test lokal untuk tiket ini saja. Bukan Plan Lock penuh ClassSelect, bukan HUD Fase A, bukan kamera, bukan klaim fitur selesai.

Dasar: `docs/design/classselect-hud-camera-plan-round6.md` seksi 8 langkah 1, `docs/design/audit-client-pov-round5.md` QA-05 QA-08 QA-09, `tests/luau/_probe_r7.luau`, baseline HEAD `15dd3da`.

Delegasi Planner putaran ini: `sn-producer` sesi `ses_d9273df1fffeLlfviAcqFMAKAH`, `sn-gameplay` sesi `ses_d9273df1effeiNJZHYWyz5jpSi`, `sn-qa` sesi `ses_d9273df1cffeJmXtnkFQkgb2Ir`. Orchestrator putuskan konflik antar spike di dokumen ini.

## Status disk yang diverifikasi orchestrator

- Baseline: `luau.exe tests/luau/run.luau` 42 passed 0 failed, bukan 39. Selisih dari 3 test flow tambahan di commit `15dd3da`.
- Probe `_probe_r7.luau` jalan nyata: nilai state, angka, dan nama roster yang berisi token secret lolos validator sekarang. Tabel siklus bikin stack overflow di `findForbidden`.
- QA-09 jalur Roblox sudah tidak pakai seed waktu: `src/server/Main.server.luau:121-128` inject `Random.new():NextInteger(1, n)`. Sisa celah: `fallbackRandom` CLI dibuat baru tiap `finishCountdown` di `src/server/RoundStateMachine.luau:401`, jadi pick pertama selalu `16807 % n + 1`. Cabang tanpa random di baris 57 jatuh ke `(roundId - 1) % #humans + 1`, padahal roundId dan urutan roster keduanya publik.
- QA-05 urutan di disk sudah private-first di semua jalur: intent `Main.server.luau:217-218`, PlayerAdded `:223-224`, boot `:233-239`, driver `:264-269`. Error ke pemain sudah teks generik baris 215, reason mentah hanya masuk `warn` server baris 214.
- QA-08 validator di `src/shared/Payloads.luau:44-127` sudah allowlist nama field, bentuk roster, gate shape, dan token secret persis. Belum ada: enum state, integer dan finite, relasi gate, normalisasi nama, array rapat, batas panjang, pelindung siklus.

## Keputusan yang dikunci orchestrator

### D1. Validator nilai `assertPublic`

1. `state` wajib salah satu nilai `RoundState` kanonik dari `StateNames`, termasuk `ClassSelect` selama enum itu masih ada di disk. Dilarang hardcode daftar state di `Payloads.luau` karena akan drift saat migrasi ClassSelect round berikutnya. Pola require lintas shared memang belum ada di `Payloads.luau`, tapi `RoundStateMachine.luau:82` sudah membuktikan `require("../shared/StateNames")` jalan di CLI, dan di Roblox kedua file sama sama di `ReplicatedStorage.Shared` sehingga require relatif wajib memakai nama modul saja. Builder wajib buktikan require ini jalan di CLI dan tidak bikin siklus modul. Bila require relatif gagal di CLI, fallback satu satunya yang boleh: salinan beku enum plus test penjaga drift yang membandingkan set validator dengan `StateNames.RoundState` dan gagal keras bila beda. Jangan diam diam terima drift.
2. Urutan cek: pelindung struktur dulu (batas kedalaman dan anggaran simpul, deteksi siklus, bukan tabel ditolak), baru denylist, baru bentuk dan nilai. Semua penolakan kembali `false, path`, tidak pernah throw untuk input tabel berbentuk apa pun.
3. Angka: helper finite (`x == x`, bukan inf) jalan sebelum perbandingan. `roundId` integer `>= 0` dan `<= 2147483647`. `queueCount`, `readyCount`, `humanCount` integer `0..64`, dan `readyCount <= humanCount`. `countdownEndsAt` nil atau finite `>= 0` dan `< 2^53`, fraksional sah karena `os.clock` fraksional.
4. Nama roster: string 1 sampai 128 byte, tanpa spasi dan tab di mana pun, karakter hanya huruf, angka, `_`, `-`, `.`. Tolak bila huruf kecil hasil nama persis `neighbor`, `kid`, `scout`, `detective`, `bagger`, `brave`, `leader`. Nama `kid1` dan `bot1` wajib lolos. Pola karakter ini menolak kalimat secret sekaligus tanpa normalisasi kata mandiri yang rumit. Konsekuensi sadar: nama masa depan dari DisplayName berisi spasi akan ditolak, migrasi nama wajib ikut revisi validator.
5. Roster: array rapat mulai index 1, jumlah key numerik sama dengan panjang, maksimum 64 entri. Roster kosong sah untuk MainMenu. Field wajib `state`, `roundId`, `roster`, `queueCount`, `gate` tidak boleh nil.
6. Korelasi antar field seperti gate sama dengan hitungan ulang roster tidak ditegakkan di tiket ini. Nilai individual plus relasi `readyCount <= humanCount` cukup. Korelasi penuh diduplikasi dari logika mesin dan rawan false reject.

### D2. Seed Neighbor gagal tertutup tanpa injeksi

1. `fallbackRandom` dihapus. Tanpa `random` suntikan, `defaultAssignRoles` kembalikan nil, bukan tabel role.
2. Rumus `(roundId - 1) % #humans + 1` dihapus permanen. roundId ada di snapshot publik sehingga rumus itu oracle penuh bila urutan gabung juga publik.
3. `finishCountdown` batalkan ke Lobby lewat `cancelCountdown` yang sudah ada bila hasil assign nil: tidak masuk RoleReveal, tidak ada role payload, ready reset.
4. assignRoles kustom yang tidak butuh random tetap dipercaya sebagai kode server. Yang gagal hanya jalur default tanpa sumber acak.
5. `Main.server.luau` nol diff. Inject `Random.new()` baris 121-128 adalah jalur produksi dan tidak disentuh.
6. `newMachine` di test inject stub LCG deterministik satu tempat. Subkasus T-FLOW-022 tanpa injeksi dibalik jadi harapan gagal tertutup. Alasan pilih gagal tertutup lawan LCG persisten per mesin: modul murni tidak punya sumber rahasia, LCG baru tetap punya pick pertama yang bisa ditebak dan diam diam lemah bila inject hilang saat refactor.

### D3. Urutan privat lawan publik

1. Invariant dikunci apa adanya di disk: mutasi mesin tuntas dulu, error generik bila intent gagal, `sendPrivate` pemilik, baru `broadcast` lewat `assertPublic`. Driver: transisi mesin, `sendPrivate` ke semua pemain, baru `broadcast`.
2. Broadcast ditolak = fail closed: publik tidak terkirim, tidak ada rollback, tidak ada recall privat, tidak ada retry loop baru. Snapshot sama dikirim ulang pasti ditolak lagi. Perbaikan nyata datang dari pemicu broadcast berikutnya dengan isi berubah atau perbaikan producer dari log path.
3. `Main.server.luau` nol diff di tiket ini. Pre-check atomik ditolak karena tetap meninggalkan layar basi bila mutasi sudah terjadi.
4. Urutan panggilan server terbukti statis. Urutan tiba lintas dua RemoteEvent berbeda tetap belum terbukti tanpa Studio dua client.

### D4. Batas diff

File putih: `src/shared/Payloads.luau`, `src/server/RoundStateMachine.luau` hanya klaster fallback dan `finishCountdown`, `tests/luau/payload_test.luau` baru, `tests/luau/run.luau` tambah satu suite, `tests/luau/flow_test.luau` helper dan subkasus T-FLOW-022. Dilarang sentuh: `Main.server.luau`, `StateNames.luau`, client, `HudMatrix`, RoundState.ClassSelect, intent kelas, HUD, kamera, map.

## Diagram urutan kirim final

```mermaid
sequenceDiagram
  participant A as Actor
  participant S as Main.server
  participant M as RoundStateMachine
  participant P as Payloads
  A->>S: RoundIntent
  S->>M: applyIntent
  alt intent gagal
    M-->>S: false, reason internal
    S->>S: warn log server saja
    S-->>A: RoundPrivate teks generik statis
  else intent sukses
    M-->>S: true
  end
  S-->>A: RoundPrivate role milik actor bila ada
  S->>P: assertPublic snapshot
  alt snapshot lulus
    P-->>S: ok
    S-->>A: RoundPublic snapshot
  else snapshot ditolak
    P-->>S: false, path
    S->>S: warn path, publik basi sampai pemicu berikut
  end
```

Driver sama polanya: transisi mesin dulu, loop `sendPrivate` semua pemain, baru `broadcast`. Broadcast ditolak tidak memutar balik private yang sudah terkirim.

## Acceptance criteria

Bisa dites CLI:

- [ ] T-PAY-001 snapshot nyata mesin lolos untuk MainMenu, Lobby, ReadyGate, Countdown, RoleReveal, Playing, Ended, termasuk ClassSelect selama enum masih ada, roster kosong, `roundId` 0, `countdownEndsAt` nil dan fraksional.
- [ ] T-PAY-002 state bukan enum ditolak: Neighbor, kalimat secret, kosong, FakeState123, huruf kecil, spasi pinggir, PlayerState, bukan string, 100k karakter.
- [ ] T-PAY-003 angka: roundId dan queueCount negatif, fraksional, NaN, inf, -inf, string, nil ditolak. Batas valid lolos.
- [ ] T-PAY-004 countdownEndsAt: NaN, inf, -inf, negatif, string ditolak. Nil, 0, fraksional lolos.
- [ ] T-PAY-005 gate: negatif, fraksional, NaN, inf, readyCount melebihi humanCount, di atas 64 ditolak. 0/0 dan ready sama human lolos.
- [ ] T-PAY-006 nama roster: kosong, spasi, tab, kalimat secret, 100k karakter, token kelas persis case apa pun ditolak. `kid1`, `bot1`, UserId numerik lolos.
- [ ] T-PAY-007 roster: sparse, lubang, index 0 atau negatif atau fraksional, field hilang, key ekstra, 65 entri ditolak. Tepat 64 entri dan roster kosong lolos.
- [ ] T-PAY-008 struktur hostile: siklus top level, siklus di entri, rantai dalam 1000, field ekstra, key numerik ekstra, field terlarang bersarang tetap ditolak tanpa error lewat pcall.
- [ ] T-FLOW-022 direvisi: subkasus tanpa injeksi wajib gagal tertutup ke Lobby tanpa role. Subkasus injeksi tetap membuktikan pick tidak bergantung jam dan roundId.
- [ ] T-FLOW-025 distribusi injeksi: atas himpunan seed stub dan manusia 2 dan 5 plus bot, tepat satu Neighbor selalu manusia, tiap manusia muncul sebagai Neighbor pada himpunan seed.
- [ ] T-FLOW-026 reason internal tidak nempel: string reason dari transisi gagal tidak muncul sebagai nilai di snapshot publik atau payload privat mesin.

Inspeksi statis, karena `Main.server.luau` tidak jalan di CLI:

- [ ] AUDIT-URUTAN-01: pencarian `FireClient` di `src/server` hanya payload role pemilik dan teks generik. Variabel reason hanya masuk `warn`. Urutan intent dan driver private-first tidak berubah.
- [ ] AUDIT-URUTAN-02: pencarian `seededRandom` dan konstanta fallback lama di `src/server` nol hasil. `Random.new()` dan `NextInteger` tetap ada di `Main.server.luau`.

Wajib Studio dua client, CLI tidak membuktikan:

- [ ] S-PAY-001 snapshot publik sama di dua client, payload role hanya di layar pemilik.
- [ ] S-PAY-002 transisi Countdown ke RoleReveal ke Playing: private tiba aman, tidak ada teks role salah atau Kid tebakan.
- [ ] STUDIO-ERROR-01 intent ditolak dari client selalu tampil teks generik, reason internal hanya di log server.

## Gate berhenti Builder

Berhenti dan lapor orchestrator bila: T-PAY-001 gagal, validator menolak snapshot nyata. Bila T-PAY-008 masih throw. Bila diff menyentuh file di luar daftar putih. Bila jumlah test lama turun dari 42. Bila require validator bikin siklus atau gagal di CLI dan Rojo. Bila tanpa injeksi masih bisa masuk RoleReveal.

## Risiko sisa jujur

- Semantik `#` tabel bolong bisa beda CLI lawan Roblox. Test menutup lewat hitung key numerik, perilaku border Studio tetap belum pernah dilihat.
- Batas 64 dan pola nama id mengasumsikan kapasitas dan bentuk id sekarang. Naikkan kapasitas pemain atau ganti nama ke DisplayName wajib revisi validator satu commit.
- Urutan tiba dua RemoteEvent dan kualitas `Random.new()` server nyata tidak dibuktikan CLI.
- Biaya validator pada roster 64 belum diukur di Studio.
- `assertRolePayload` masih hanya cek role string dan belum dipasang di `sendPrivate`. Itu pagar privat masa depan, di luar tiket ini.

Status tetap: Flow Sedang dimaksimalkan menuju Menunggu Studio playtest. Dokumen ini adalah Plan Lock teknis tertulis, bukan bukti fitur enak dimainkan atau layak publish.

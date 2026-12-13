# Play sheet, Server Browser, dan Entry Rules, Plan Round 9

Tanggal: 2026-12-13. Stage: 3 PRD dan acceptance criteria, 4 Kritik anti-slop, 5 Plan Lock bersyarat untuk inti entry rules murni.

Acuan: brief OpenCode 32.2, 32.3, 33.2 (di `private/`), `AGENTS.md`, `docs/design/flow-plan-lock.md`, `docs/design/classselect-hud-camera-plan-round6.md`, `loop/MAN_QUESTIONS.md`, `loop/DECISIONS.md`.

Status jujur: bukan fitur selesai. UI Play sheet dan Server Browser belum ada. Angka ukuran UI semuanya HIPOTESIS sampai screenshot Studio Owner.

## 1. Keputusan yang dikunci

| Kode | Keputusan | Alasan |
| --- | --- | --- |
| E1 | Play sheet adalah lapisan view per pemain di atas MainMenu, bukan RoundState baru. | Preseden ClassSelect round 6. State global yang dibuka satu pemain tidak boleh mengunci semua orang. |
| E2 | Fase entry per pemain hidup di server saja: Idle, Searching, Creating/Joining satu tick, Admitted. Tidak pernah masuk PublicSnapshot. | Client hanya intent. Tidak ada oracle pencarian. |
| E3 | Quick Join tanpa argumen target dari client. Server yang memilih atau membuat lobby. | Client tidak bisa memaksa join lobby tertentu atau pemain lain. |
| E4 | Batal memakai searchToken. Konfirmasi match yang datang setelah batal dibuang. | Brief 33.2 poin 4. |
| E5 | Kode lobby dibuat server, alfabet tanpa 0 O 1 I, unik di antara kode aktif, regenerate saat bentrok, expired 30 menit dan mati saat Countdown. | Kode cukup acak dan tidak ambigu saat dibaca pemain. |
| E6 | Password lobby buatan game, bukan password akun. Disimpan hash di memori server saja, tidak pernah di payload, log, atau echo. | Brief 32.2. Hash Luau bukan kriptografi kuat, perlindungan utama rate limit dan umur pendek. |
| E7 | Semua kegagalan join (kode salah, password salah, friends only, penuh, sudah mulai, kedaluwarsa) menjawab dengan satu teks generik yang sama. Alasan rinci hanya warn server. | Menutup oracle enumerasi kode. |
| E8 | Rate limit join terpisah dari budget intent: 5 gagal per 60 detik per pemain dan per kode, kunci 60 detik. | Budget intent 10 per detik terlalu longgar untuk menebak kode. |
| E9 | Friends only dicek server dengan predicate terinjeksi `isFriends(joinerId, hostId)`. Client tidak menghitung. | Testable lokal, API asli hanya glue. |
| E10 | Host keluar: kepemimpinan ke manusia paling awal tersisa, kode dan password lama dicabut. | Kode orang yang pergi tidak boleh tetap membuka lobby. |
| E11 | Bot tidak pernah host, pembuat lobby, pemegang kode, atau dihitung manusia di gate ready. | L3 tetap. Bot prioritas terakhir. |
| E12 | EntrySnapshot browser dikirim privat hanya ke peminta, maksimal 20 entri, entryId umur 30 detik. Tanpa kode, password, hostUserId, atau role. | Browser lintas server butuh registry, ditunda. |
| E13 | UI: satu CTA amber per layar, kartu terpilih ring plus chevron, fokus gamepad tidak direset, komponen dibuat sekali lalu update properti. | Fokus hilang tiap snapshot adalah temuan round 5. |
| E14 | Ukuran UI dari clamp(min(vw, vh) / 720, 0.85, 1.15), minimum 44 px setelah UIScale. Tidak ada UDim2.fromOffset tetap. | Angka px tanpa kondisi viewport adalah presisi palsu. |
| E15 | Server Browser hanya menampilkan lobby Publik dan Password. Friends only lewat kode. | Jangan mengiklankan lobby privat. |

## 2. Alur

```
MAIN MENU --Play--> PLAY SHEET
  Quick Join --> status Mencari/Membuat/Masuk + elapsed + Batal --> Lobby
  Create Server --> form --> Lobby (host)
  Join Server --> kode (+password bila diminta) --> Lobby
                 +--> Lihat server publik --> SERVER BROWSER --> Lobby
Back selalu satu langkah. Gamepad B sama dengan Back.

EntryPhase server (per pemain, tidak masuk snapshot):
Idle --QuickJoin--> Searching{token, deadline} --match--> Admitted (enterLobby)
  ^                    |--CancelSearch--> Idle (token naik)
  |                    |--deadline--> Idle
  +--CreateLobby/JoinLobby gagal--> Idle + teks generik
```

RoundState global tidak berubah: `MainMenu, Lobby, ClassSelect, ReadyGate, Countdown, RoleReveal, Playing, Ended`.

## 3. Contract server dan payload

Intent baru (pemilik selalu pengirim, tidak ada argumen target pemain lain): `QuickJoin`, `CancelSearch`, `CreateLobby(setting terbatas)`, `JoinLobby(entryId atau kode, password opsional)`, `RefreshBrowser`.

Payload:
- `PublicSnapshot` boleh ditambah subtable `lobby` (capacity, minPlayers, access, codeRequired, passwordRequired, friendsOnly, acceptingJoin, displayName) pada putaran yang menambah validator domain dan test drift. Belum dikerjakan putaran ini.
- `EntrySnapshot` privat untuk browser.
- Denylist `Payloads.luau` wajib menolak `code`, `lobbyCode`, `password`, `passwordHash`, `accessCode`, `reservedAccessCode`, `hostUserId`, `searchToken` di semua kedalaman PublicSnapshot.

Yang tidak pernah masuk payload: kode, password, hash, reserved access code, host UserId, token pencarian, alasan penolakan per lobby, role, kelas.

## 4. Interaksi bot

Kapasitas 6 menghitung manusia dan bot. Quick Join mengurutkan kandidat berdasarkan jumlah manusia, lalu total peserta. Lobby yang penuh oleh bot tetap boleh dimasuki manusia. Bot tidak membuat `humanCount` palsu dan tidak membuka gate ready.

## 5. Kritik anti-slop (ringkas, 10 temuan)

1. Play sheet ala dashboard KPI. Perbaikan: tiga kartu aksi, tanpa angka statistik.
2. Kartu dalam kartu. Perbaikan: satu lapisan panel, kartu adalah tombol.
3. CTA ganda. Perbaikan: satu amber per layar, Back selalu sekunder ikon.
4. Teks AI ("seamless", "delve"). Perbaikan: kalimat konkret tentang apa yang terjadi.
5. Bukan GUI Roblox sungguhan. Perbaikan: CoreUISafeInsets, ring fokus, avatar ViewportFrame, latar dunia nyata.
6. Main Menu penuh panel permanen. Perbaikan: Play plus tombol ghost, fitur lain di layar sendiri.
7. Browser tabel delapan kolom. Perbaikan: dua baris per entri, Join kanan dengan alasan saat nonaktif.
8. Error seragam merah panjang. Perbaikan: simbol berbeda, aksi berikutnya jelas, merah hanya untuk error.
9. Ukuran tetap mockup desktop. Perbaikan: fungsi skala clamp.
10. Spinner tanpa jalan keluar. Perbaikan: Batal besar yang otoritatif server.

## 6. Acceptance criteria putaran ini (lokal, deterministik)

Scope Builder round 9: modul entry murni plus test. Belum UI, belum wiring Main.server, belum registry lintas server.

- T-ENTRY-001 QuickJoin dari Idle masuk Searching dengan token baru, pencarian kedua membatalkan yang pertama.
- T-ENTRY-002 CancelSearch menaikkan token, konfirmasi token lama ditolak tanpa enterLobby.
- T-ENTRY-003 Deadline lewat kembali ke Idle.
- T-ENTRY-010 Pick hanya kandidat publik, belum penuh, belum mulai, belum kedaluwarsa, bukan friends only, bukan password. Manusia terbanyak menang, tie-break id.
- T-ENTRY-011 Kandidat kosong menghasilkan create, bukan diam.
- T-ENTRY-013 Kapasitas 6: peserta ketujuh ditolak.
- T-ENTRY-020 Kode tidak muncul di PublicSnapshot dan `assertPublic` menolak field kode, password, hash, access code, hostUserId, searchToken.
- T-ENTRY-021 Teks error kelima kasus join identik.
- T-ENTRY-022 Expiry: sebelum batas, tepat batas, lewat batas, dan mati saat sudah mulai.
- T-ENTRY-024 Lima gagal dalam 60 detik mengunci percobaan berikut, pulih setelah jendela lewat.
- T-ENTRY-025 Friends predicate false ditolak, true diterima, teks sama.
- T-ENTRY-027 Kode unik, bentrok memicu regenerate.

## 7. Ditahan

- UI Play sheet, browser, form, input kode: butuh screenshot dan keputusan angka final. Stage 3 sampai 5, bukan Plan Lock penuh.
- `lobby` subtable di PublicSnapshot dan EntrySnapshot: putaran berikut bersama validator domain.
- Wiring intent di Main.server dan tabel akses host: putaran berikut sesudah modul murni stabil.
- MemoryStore registry, TeleportService reserved server, MessagingService, uji dua akun: butuh experience terpublish dan akun Owner. Menunggu Studio playtest.
- DataStore, server size 6, Preferred Players 6: keputusan Owner dan Creator Dashboard.
- Kamera MainMenu, FOV, pause overlay: MAN-R6-04 masih terbuka, angka HIPOTESIS.

## 8. Keputusan Owner yang masih terbuka (catat, tidak memblokir inti)

1. Format final kode lobby (panjang, alfabet) bila 8 karakter tanpa 0 O 1 I tidak cocok.
2. Panjang minimum dan maksimum password lobby.
3. Default dan rentang minimum pemain, kunci, waktu, trap.
4. Lobby berpassword boleh tampil di browser publik atau hanya lewat kode.
5. Nama host ditampilkan penuh di browser atau disamarkan.
6. Kebijakan antrean saat join ke ronde yang sudah mulai.
7. MAN-R6-01 sampai MAN-R6-04 tetap terbuka dan tidak diubah putaran ini.

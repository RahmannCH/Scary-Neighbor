# ClassSelect, HUD Matrix, Kamera Plan Round 6

Tanggal: 2026-12-13. Jenis: PLAN round. Stage awal 8 Audit POV statis -> stage akhir 5 Plan Lock bersyarat untuk ClassSelect per pemain dan HUD Fase A. Bukan Plan Lock penuh, bukan implementasi, bukan klaim fitur selesai.

Dasar: `docs/design/flow-state-machine.md` R2 R3 R4 seksi 4 dan 5, `docs/design/flow-plan-lock.md` L1 L3 L5 L7 L8 L12 L13 L14 L15 L17 L19 L20, `docs/design/visual-prd.md` seksi 4 dan 5, `docs/design/audit-client-pov-round5.md` QA-01 QA-02 QA-06 QA-11 QA-12 QA-13, `loop/MAN_QUESTIONS.md` MAN-R5-01 dan QA-06.

Delegasi putaran ini: `sn-producer` peta tiket, `sn-gameplay` desain ClassSelect, `sn-design` PRD HUD dan kamera plus kritik anti-slop. Orchestrator verifikasi baseline sendiri: `luau.exe tests/luau/run.luau` 39 passed 0 failed, `rojo build default.project.json` OK 49844 byte, `git status --short` kosong sebelum tulis dokumen ini.

## 1. Keputusan ClassSelect (QA-06)

Pilihan untuk Plan Lock bersyarat: **ClassSelect turun jadi tampilan per pemain di atas RoundState Lobby, bukan RoundState global.**

Alasan:

- Gate Ready hanya peduli manusia ready dan roster stabil. Satu orang membaca kartu tidak boleh bekukan gate orang lain. Inilah jebakan QA-06 sekarang: non-opener ikut lihat layar kartu global, tombol tutup ditolak server, tidak bisa Ready, tidak punya jalan keluar sah.
- Countdown batal kembali ke Lobby. Pilihan kelas tersimpan tetap, tampilan kartu tertutup. Tidak ada view lama yang dipulihkan.
- Opener disconnect tidak lagi kunci layar. Konsep opener global dihapus.
- Pemain join baru masuk Lobby dengan tampilan kosong. Viewer lama tidak terusik.

Alternatif ditolak:

- Global plus timeout opener: tetap blokir semua orang, tetap butuh aturan siapa boleh Ready saat kartu terbuka.
- Global tapi pemain lain boleh Ready: RoundState jadi bohong, dua kelompok di fase berbeda.
- Siapa pun boleh tutup kartu (opsi C MAN_QUESTIONS): griefing layar semua orang kembali. Tidak direkomendasikan.

Yang belum boleh dikunci sebelum Owner jawab (lihat seksi 7): konflik preferensi kelas, kelas samaran Neighbor, UX auto unready, persistensi pilihan antar ronde, isi visual kartu final. Bagian yang bisa dikunci orchestrator sekarang: view per pemain, hapus opener, nama intent, idempotensi, pilihan tidak pernah publik, bot tidak bisa mengubah kelas manusia.

## 2. Diagram dan transisi

Dua dimensi ortogonal, jangan dicampur.

```mermaid
stateDiagram-v2
  [*] --> MainMenu
  MainMenu --> Lobby: EnterLobby
  Lobby --> ReadyGate: gate terpenuhi
  ReadyGate --> Countdown
  Countdown --> RoleReveal
  RoleReveal --> Playing
  Playing --> Ended
  Countdown --> Lobby: cancel, ready reset
  Ended --> Lobby: Rematch
  Ended --> MainMenu: Menu
```

```mermaid
stateDiagram-v2
  [*] --> NoView
  NoView --> ClassCard: OpenClassCard saat Lobby
  ClassCard --> ClassCard: SelectClass untuk diri sendiri
  ClassCard --> NoView: CloseClass
  ClassCard --> NoView: Ready diterima
  ClassCard --> NoView: Leave, disconnect, paksa tutup saat ReadyGate
```

| Event | Syarat server | Payload publik | Payload privat OwnSelection | Efek gate | Efek orang lain |
|---|---|---|---|---|---|
| OpenClassCard | RoundState Lobby, manusia peserta | Tidak ada event baru | viewingClass true, selectedClassId sekarang, katalog 5 kelas | Tidak berubah | Tidak ada. RoundState tetap Lobby |
| CloseClass | RoundState Lobby, viewingClass true | Tidak ada | viewingClass false, pilihan tetap | Tidak berubah | Tidak ada |
| SelectClass belum ready | Lobby, classId whitelist, manusia | Tidak ada distribusi kelas | selectedClassId baru, viewing tetap | Tidak berubah | Tidak ada kelas orang lain terkirim |
| SelectClass sudah ready | Lobby, classId whitelist | GateStatus hitungan ready baru, tanpa nama kelas | selectedClassId baru, ready false, viewing tetap | Ready dicabut atomik, stabilitas reset | Hanya hitungan ready publik berubah, bukan kelas |
| Ready dari dalam kartu | Lobby, manusia | GateStatus baru | viewingClass false, ready true | Naik satu | Viewer lain tidak dipaksa tutup |
| Leave atau Menu dari kartu | Lobby, peserta | LobbyRoster tanpa pengirim | Tidak ada balasan ke pengirim | Roster berubah, stabilitas reset | Viewer lain tetap |
| Masuk ReadyGate | Gate terpenuhi server | RoundState ReadyGate, GateStatus | Tiap viewer: viewingClass false alasan GateStarted, pilihan tetap | Gate jalan normal | Semua viewer ditutup paksa server |
| Join baru saat orang lain viewing | Lobby, atau antre bila ronde jalan | LobbyRoster tambah pemain tanpa kelas | Pemain baru viewing false, pilihan nil | Stabilitas reset karena roster | Viewer lama tidak berubah |
| Countdown batal ke Lobby | Batal dari server | Lobby, GateStatus ready nol | viewing false, ready false, pilihan tetap | Gate kosong | Tidak ada view dipulihkan |

Payload publik tidak boleh berisi `selectedClassId`, `viewingClass`, atau distribusi kelas agregat. Chat dan ping tidak membawa pilihan kelas. Bot decision tidak membaca pilihan manusia. Kamera tetap kamera Lobby per client, server tidak kirim perintah kamera khusus ClassSelect.

## 3. Intent dan validasi server

Intent kanonik usulan, nama lama dipertahankan supaya diff kecil:

- `OpenClassCard`: buka kartu diri sendiri.
- `CloseClass`: tutup kartu tanpa mengubah pilihan.
- `SelectClass`: pilih atau ganti kelas diri sendiri, payload `{classId}`. `ConfirmClass` tidak dibuat. Select langsung commit ke server, draft lokal plus confirm hanya tambah state yang hilang saat disconnect dan kasus double tap.

Validasi wajib:

1. Identitas pengirim dari koneksi server. Target dari client diabaikan atau ditolak. Tidak ada jalur buka kartu orang lain.
2. Pengirim peserta aktif dan manusia. Bot ditolak tanpa ubah state. Bot tidak punya jalur intent client.
3. RoundState harus Lobby. Di luar Lobby intent ditolak, pilihan lama tidak berubah.
4. `classId` wajib satu dari Scout, Detective, Bagger, Brave, Leader. Kosong, tipe salah, string asing ditolak.
5. Tidak perlu cooldown khusus. Spam kena budget remote generik server yang sudah ada (10 intent per detik di `Main.server.luau`).
6. Idempotensi: Open saat sudah viewing kirim ulang OwnSelection sama. Close saat tidak viewing NOOP sukses. Select classId sama dua kali nilai tetap, tidak reset stabilitas, tidak kirim event publik kelas.
7. SelectClass saat ready mencabut ready dan simpan kelas dalam satu transisi atomik.
8. Ready saat viewingClass menutup view dan set ready dalam satu transisi.

## 4. Field Participant dan penerapan pilihan

Field baru server per participant:

- `viewingClass: boolean`, default false.
- `selectedClassId: string?`, default nil belum memilih eksplisit.

Aturan:

- Pilihan hanya preferensi, bukan jaminan dapat kelas itu.
- Diterapkan hanya saat server buat RolePayload di RoleReveal. Sebelum itu tidak ada kelas pilihan di payload publik mana pun.
- Saat reveal, resolver baca preferensi snapshot. Kid tanpa konflik dapat preferensinya di RolePayload milik sendiri. Konflik dan kelas samaran Neighbor menunggu keputusan Owner seksi 7.
- Boleh ganti berkali kali selama Lobby dan belum ready. Sesudah ready hanya lewat jalur auto unready pada SelectClass. Sesudah ReadyGate pilihan terkunci.
- Countdown batal: ready reset, viewing false semua, pilihan dipertahankan.
- EnterLobby baru: pilihan reset nil, viewing false. Persistensi antar rematch menunggu Owner.
- `selectedClassId` tidak pernah masuk payload publik, GateStatus, chat, atau payload orang lain. Dampak publik yang diterima: hitungan ready turun saat auto unready, setara perilaku Unready yang sudah ada sekarang.

Softlock guard:

- Viewer disconnect: participant dicabut termasuk viewing dan pilihan, Lobby tetap jalan.
- Viewer AFK lama: hanya berarti belum ready. Pemain lain tetap bisa penuhi gate, ReadyGate paksa tutup view.
- Semua manusia keluar: tidak ada state global ClassSelect tertinggal.
- Viewer klik Ready atau Leave: diterima, tidak terjebak.

## 5. HUD matrix Fase A dan Fase B

Matrix `src/shared/HudMatrix.luau` tetap sumber tunggal 19 state kali 12 field. Client saat ini tidak require HudMatrix sama sekali (QA-01). Field V pada matrix tidak otomatis dibangun bila sumber datanya belum ada.

Fase A (data server sudah nyata sekarang, boleh dirancang tanpa payload baru):

| State | Boleh dibangun Fase A | Ditunda |
|---|---|---|
| MainMenu | notify K dari notice yang ada, pause V hanya bila overlay pause lokal nyata dibuat | timer, objective, lockDot, roleChip, inventory, ability, stamina, feed, nameplate, highlight |
| Lobby | notify V, pause V lokal, nameplate V bila Studio buktikan aktif | feed K, timer, objective, lockDot, roleChip, inventory, ability, stamina, highlight |
| ReadyGate | Sama Lobby, label ikut snapshot gate | Sama Lobby |
| Countdown | notify V dari teks countdown, pause K lokal, nameplate V | feed K dan semua field gameplay |
| RoleReveal | objective K privat, roleChip V, notify V, pause K lokal | timer, lockDot, inventory, ability, stamina, feed, nameplate, highlight |
| Playing dasar | objective V privat, roleChip V, notify V, pause V lokal. Highlight K hanya bila server buat highlight publik nyata | timer, lockDot, inventory, ability, stamina K, feed. Nameplate tetap H |
| Ended | roleChip V, notify V, pause V lokal, nameplate V bila terbukti | feed K |

ClassSelect sebagai overlay per pemain di atas Lobby: kartu teks sekarang diganti tombol pilih per kartu, tombol Tutup, dan tombol Ready terlihat. Tanpa tombol Ready di dalam kartu, kasus viewer klik Ready tidak bisa dipakai pemain nyata. State nama ClassSelect global di ronde dihapus (seksi 8 migrasi).

Fase B (wajib payload server dulu, urutan aman):

1. Timer ronde: `roundEndsAtServer` berbasis waktu server yang bisa dibandingkan client, bukan tebakan `os.clock` antar mesin. Dua client di Studio wajib buktikan selisih kecil. Merah di bawah 60 detik selalu ditemani angka dan ikon.
2. Lock progress publik: 6 entri id, huruf atau simbol, status terkunci atau terbuka. Posisi kunci dan pemilik tidak boleh masuk.
3. Inventory privat 4 slot: bentuk sama untuk Kid dan Neighbor menyamar, Monster H.
4. Ability privat: kerangka dan timing cooldown identik Kid dan Neighbor menyamar.
5. Stamina privat 0 sampai 1, hanya kontekstual.
6. Feed publik tersaring per penonton dan notify terstruktur satu antrean prioritas, maks 3 fade. Spectator terima versi P umum.
7. Form dan substate pemain privat, hanya sesudah server punya runtime-nya.

Highlight, inventory, ability, stamina, feed, timer ronde, lockDot: jangan buat slot palsu dari data kosong agar terlihat penuh.

Per state Fase A, satu CTA per layar:

- MainMenu: Masuk Lobby satu CTA amber.
- Lobby dan ReadyGate: Siap satu CTA utama. Belum Siap dan Lihat Kelas aksi sekunder.
- Countdown: nol CTA primer. Batal Siap satu aksi sekunder.
- RoleReveal: nol CTA, nol tombol. Pengecualian disengaja per piloting L19.
- Playing dasar: nol CTA panel. Aksi dunia lewat prompt.
- Ended: Rematch satu CTA amber penuh per L16. Menu sekunder.

Prinsip boleh dikunci tanpa screenshot: dunia terlihat sebelum panel, warna ditemani simbol atau huruf, fokus gamepad tidak hilang saat snapshot baru, panel bisa scroll saat sempit, teks terpanjang ID dan EN masuk daftar uji. Angka piksel final, posisi terhadap joystick dan tombol lompat, tinggi panel portrait: semua wajib screenshot MAN-R5-01.

## 6. Kamera per state (semua angka HIPOTESIS)

Mekanisme client pemilik kamera: Classic terkunci (`CameraType` Custom, `CameraMode` Classic, `FieldOfView`, `CameraMinZoomDistance` dan `CameraMaxZoomDistance`, `Humanoid.CameraOffset`) atau Scriptable (`CameraType` Scriptable, `CFrame` ke titik fokus) untuk menu, captured, spectator director, overview. Transisi TweenService. Server tidak mengatur kamera client lain.

| State | Mekanisme | Nilai awal tertulis | Bukti untuk mengunci |
|---|---|---|---|
| MainMenu | Scriptable diorama | FOV dan CFrame TBD HIPOTESIS | Screenshot diorama portrait, landscape, desktop |
| Lobby | Classic terkunci | FOV 66, zoom 26 HIPOTESIS | Screenshot teras beberapa sudut, tidak tembus dinding |
| ReadyGate | Sama Lobby | FOV 66, zoom 26 HIPOTESIS | Bukti Lobby berlaku |
| Countdown | Classic terkunci | FOV 68, zoom 20 HIPOTESIS | Screenshot hitung mundur, karakter dalam frame |
| RoleReveal | Classic terkunci | FOV 68, zoom 20 HIPOTESIS | Screenshot reveal, overlay tidak tutup karakter |
| Playing Kid | Classic terkunci | FOV 70, zoom 16, portrait 76 HIPOTESIS | Screenshot koridor, pintu, basement, portrait |
| Playing Neighbor menyamar | Wajib sama persis Kid | Tertulis zoom 17 HIPOTESIS, belum boleh dikunci karena beda 1 dari Kid jadi oracle | Screenshot berdampingan Kid dan Neighbor, nilai final sama persis |
| Playing Monster | Classic plus offset bahu | Tambah 4, zoom 19, offset 0.35 HIPOTESIS | Screenshot transformasi dan koridor sempit dua client |
| Hidden | Classic jarak dekat | Zoom 8, offset negatif 0.55 HIPOTESIS | Wajib runtime Hidden server dulu plus screenshot |
| Transforming | Classic, Tween ke profil Monster | Ikut Monster HIPOTESIS | Video atau screenshot berurutan dua client |
| Channeling, Stunned, Held | Classic ikut form aktif | Profil dasar HIPOTESIS | Bukti substate runtime server dulu |
| Captured | Scriptable tetap ke kurungan | FOV 62 HIPOTESIS, CFrame TBD | Wajib substate Captured plus screenshot kurungan |
| Escaped | Classic santai atau Scriptable pintu keluar | TBD HIPOTESIS | Bukti momen escaped |
| Spectator murni | Scriptable director terclamp ikut pemain hidup | FOV 70 HIPOTESIS | Dua client, uji tembus dinding dan ganti target |
| QueueSpectator | Scriptable viewpoint tetap berganti, bukan free scout per L11 | FOV 70 HIPOTESIS, viewpoint TBD | Screenshot semua viewpoint, tidak bisa intip kunci |
| Ended | Scriptable overview atau Classic jauh | TBD HIPOTESIS | Screenshot overview akhir |

Tidak boleh dikunci sebelum substate server ada: Hidden, Transforming, Channeling, Stunned, Held, Captured, Escaped, target Spectator, viewpoint QueueSpectator. Ambang portrait FOV 76 dan arti offset 0.35 dan negatif 0.55 masih TBD HIPOTESIS.

## 7. Kritik anti-slop (stage 4)

1. Panel tengah statis semua state (42x52 persen, QA-01). Slop: satu template formulir ditempel di atas dunia. POV Playing membaca paragraf dan kehilangan pintu dan suara langkah. Perbaikan: matrix-driven, dunia dulu, panel hanya menu dan lobby, Playing komponen tepi ramping ramping.
2. Tombol piksel tetap 280x54 dan 200x40 (QA-11). Slop: mockup desktop dipindah mentah. POV CTA terpotong atau tutup joystick di ponsel sempit. Perbaikan rencana: skala dari sisi viewport terkecil per L12, constraint min dan max, target sentuh minimal 44 px HIPOTESIS sesudah skala, screenshot per lebar target.
3. Tombol dibuat ulang dan dihancurkan tiap render. Slop teknis terasa murahan: fokus gamepad dan hover hilang tiap snapshot. Perbaikan: komponen dibuat sekali, update teks, warna, Visible saja. Countdown tick tulis body.Text tanpa render penuh sudah pola yang benar dari fix R5-03.
4. Objective permanen dinding teks. Slop: HUD menjelaskan game alih alih pemain membaca dunia. Perbaikan: capsule 4 detik HIPOTESIS lalu menyusut ikon plus satu baris 22 persen, maks 2 perubahan mengganggu per 10 detik per L8.
5. Empat saluran teks bersaing (body, notice, feed, notify). Slop: semua terasa penting sehingga tidak ada yang penting. Perbaikan: satu notify antre prioritas, satu feed maks 3 fade dedupe per L10, body paragraf hanya menu dan ended.
6. Nameplate dan roster bocor identitas. Slop berbahaya: label adalah saluran komunikasi. Perbaikan: nameplate V hanya Lobby dan Ended, H di semua Playing per L6. Server yang atur, Studio dua client buktikan.
7. Kamera spectator bebas free scout. Slop: kamera pengawas tanpa konsekuensi desain. POV penonton antre tembus dinding, temukan kunci, beri arahan di luar game. Perbaikan: QueueSpectator director atau viewpoint tetap per L11, Spectator murni director terclamp.
8. Beda kecil HUD Neighbor jadi oracle. Slop: zoom 16 lawan 17, animasi roleChip beda, vignette hanya Neighbor. Pemain jeli bandingkan jarak kamera dan timing lalu simpulkan role tanpa bukti gameplay. Perbaikan: samakan persis FOV, zoom, offset, durasi animasi, dan perilaku capsule Kid dan Neighbor menyamar per L17. Beda 1 zoom yang tertulis di PRD lama wajib dibatalkan, bukan dikunci.
9. LockDot warna saja. Slop: rapi di mockup, gagal untuk buta warna dan layar kecil. Perbaikan: diamond plus simbol kunci plus huruf per L14, warna hanya ring luar, minimum 12 px HIPOTESIS sesudah skala.

## 8. Migrasi dan urutan implementasi berikutnya

Migrasi RoundState.ClassSelect: hapus dari enum ronde kanonik `src/shared/StateNames.luau`, ganti PersonalView None dan ClassCard. HudMatrix baris ClassSelect sebagai baris ronde dihapus, jadi overlay di atas Lobby. Dokumen R2 dan R3 tulis ulang sebagai transisi PersonalView dalam Lobby. Test lama T-FLOW-002, T-FLOW-020, T-FLOW-021 direvisi ke seri baru, jangan shim legacy yang masih bisa set RoundState ClassSelect karena itu hidupkan lagi QA-06.

Urutan Builder putaran 7 hanya bila gate seksi 9 lulus:

1. Server deterministik bila Plan Lock teknisnya beres tanpa screenshot: validator payload allowlist QA-08, seed ronde `Random.new()` QA-09, samakan urutan broadcast dan private QA-05, teks error internal tidak mentah ke pemain. Ini boleh jalan tanpa screenshot.
2. ClassSelect per pemain server: field participant, intent SelectClass, OwnSelection privat, paksa tutup view saat ReadyGate, resolver preferensi hanya bila keputusan konflik Owner sudah masuk.
3. HUD Fase A client: baca HudMatrix, komponen persisten dibuat sekali, satu CTA per layar, Playing dasar tanpa elemen Fase B palsu. Angka ukuran final tetap HIPOTESIS sampai screenshot.
4. Kamera profil: buat `src/shared/CameraProfile.luau` baru berlabel HIPOTESIS, assert paritas Kid dan Neighbor. Terapkan hanya state yang datanya nyata: Lobby, Countdown, RoleReveal, Playing dasar.
5. Studio playtest Fase A: screenshot semua state, ponsel portrait dan landscape pendek, desktop. Baru kunci angka piksel dan kamera.
6. Fase B payload satu kelompok per putaran kecil: timer server, lockDot publik, inventory dan ability privat, stamina, feed dan notify terstruktur, substate dan spectator.

Tidak boleh disentuh dulu: polish map runtime dan basement dari koordinat, material dan lighting final, audio, minimap, shop, fitur inventory gameplay palsu. HUD Fase B tidak boleh ciptakan gameplay palsu hanya agar slot terlihat penuh.

## 9. Gate Builder dan keputusan Owner yang masih terbuka

Builder putaran 7 boleh hanya tiket yang lulus semua sinyal ini untuk tiketnya:

- Keputusan QA-06 tertulis dari Owner, dicatat di `loop/DECISIONS.md`, MAN_QUESTIONS ditandai untuk item itu.
- Screenshot MAN-R5-01 masuk dan terinventaris: spawn, teras, foyer, living, orbit lobby, MainMenu, Lobby, ClassSelect, ReadyGate, Countdown, RoleReveal, Playing, Ended, ponsel portrait, landscape pendek, desktop.
- Dokumen plan ini dan PRD per tiket, kritik anti-slop seksi 7, Plan Lock bersyarat ini disebut L mana diganti.
- STATUS_MATRIX stage dan status resmi saja.
- Test baru bernama jelas: T-FLOW-101 sampai 112 untuk ClassSelect, test HUD matrix Fase A, test paritas kamera.
- Perintah nyata tercatat outputnya: luau test, Rojo build ukuran byte, git status dan ringkas diff.
- Klaim absen wajib bukti cari isi: client require HudMatrix, CurrentCamera dipakai, guard chat dan ping ada, bila tiket itu diimplement.

Tanpa screenshot, putaran 7 maksimal implement server deterministik seksi 8 langkah 1. HUD penuh visual, polish map, angka kamera tetap ditahan.

Keputusan Owner wajib masuk sebelum Plan Lock penuh untuk ClassSelect:

1. Konflik preferensi kelas: boleh dua pemain kelas sama, atau unik first come menang, atau unik undian server.
2. Kelas samaran Neighbor: wajib dari kelas Kid yang hadir di ronde ini, atau boleh katalog penuh.
3. UX auto unready: SelectClass sesudah ready mencabut ready terlihat, atau larangan keras sampai Unready dulu. Usulan plan: auto unready atomik.
4. Persistensi pilihan: reset tiap EnterLobby dan rematch, atau tetap selama sesi. Usulan plan: reset EnterLobby baru, pertahankan saat Countdown batal.
5. Isi visual kartu final: tombol utama kartu Ready atau Tutup. Ranah UI dan selera Owner, bukan logic server.
6. Paritas kamera Kid dan Neighbor: plan usulkan samakan persis FOV, zoom, offset, transisi. Angka zoom 17 tertulis untuk Neighbor menyamar dibatalkan sebagai oracle.
7. Pause di MainMenu: tampil hanya bila overlay pause lokal benar berfungsi, atau sembunyikan sampai ada.
8. Spectator murni: director penuh saja, atau free terbatas terclamp untuk spectator murni. QueueSpectator tetap director per L11.
9. Metode jam server final untuk countdown dan timer ronde: tunggu bukti dua client, toleransi awal usulan kurang dari 1 detik HIPOTESIS.

## 10. Acceptance criteria

Bisa dites statis Luau CLI atau inspeksi kode:

- [ ] T-FLOW-101 isolasi view: A OpenClassCard, RoundState tetap Lobby, B viewing false, tidak ada payload publik berisi kelas A.
- [ ] T-FLOW-102 Ready non-viewer jalan: A viewing, B Ready penuhi gate, A terima viewing false alasan GateStarted, pilihan A tetap.
- [ ] T-FLOW-103 pilihan tersimpan privat: A SelectClass Detective, OwnSelection A berisi Detective, ready false tidak berubah.
- [ ] T-FLOW-104 tidak bocor: semua payload publik dan payload B C sesudah SelectClass A tidak berisi Detective sebagai pilihan A.
- [ ] T-FLOW-105 double tap aman: Open dua kali, Select Scout dua kali, Close dua kali, akhir viewing false pilihan Scout, ready tidak berubah.
- [ ] T-FLOW-106 bot tidak ubah kelas manusia: intent bot ditolak, pilihan manusia tetap Detective.
- [ ] T-FLOW-107 disconnect viewer tidak kunci lobby: A dicabut, RoundState tetap Lobby, B bisa ReadyGate.
- [ ] T-FLOW-108 pilihan berlaku di RolePayload tanpa konflik: Kid Detective dapat className Detective di payload sendiri.
- [ ] T-FLOW-109 viewer klik Ready: OwnSelection viewing false ready true, hitungan ready publik naik satu.
- [ ] T-FLOW-110 ganti kelas sesudah ready cabut ready: pilihan Brave, ready false, tidak ada kelas di payload publik.
- [ ] T-FLOW-111 join tidak ganggu viewer: pemain baru viewing false pilihan nil, viewer lama tidak berubah.
- [ ] T-FLOW-112 Select saat Countdown ditolak: pilihan tetap Scout.
- [ ] Client require HudMatrix, tidak duplikasi tabel visibilitas di render.
- [ ] CameraProfile assert Kid dan Neighbor menyamar sama persis FOV, zoom, offset, durasi transisi awal.
- [ ] Playing Fase A tidak buat timer, lockDot, inventory, ability, stamina, feed palsu dari data kosong.
- [ ] Tiap cabang render Fase A paling banyak satu CTA primer. RoleReveal dan Playing nol CTA panel.
- [ ] Tombol tidak dihancurkan dan dibuat ulang pada snapshot rutin.
- [ ] Fungsi warna timer: token bahaya hanya sisa kurang dari 60 detik, selalu ada angka plus ikon.

Wajib Studio screenshot dan dua client, test CLI tidak membuktikan ini:

- Screenshot state Fase A ponsel portrait, landscape pendek, desktop kecil, desktop. Tidak ada panel menutupi joystick, tombol lompat, prompt, atau karakter sendiri secara berbahaya.
- CTA utama bisa diketuk jempol dan difokuskan gamepad, fokus tetap setelah snapshot roster berubah.
- Dua client Countdown dan Playing: angka tampil sinkron dalam toleransi yang disepakati sesudah metode jam final.
- Layar Kid, Neighbor menyamar, Monster berdampingan: beda frame HUD Neighbor nol selain isi privat sendiri.
- Kamera Lobby, Countdown, RoleReveal, Playing tidak tembus kusen, dinding teras, tangga basement, atap pada rute uji.
- Spectator dan QueueSpectator dua client tidak bisa tembus dinding atau intip kunci lewat kamera bebas.
- Teks terpanjang ID dan EN tidak overflow di portrait sempit.

Status area tetap: Flow Sedang dimaksimalkan menuju Menunggu Studio playtest. UI desktop mobile gamepad tetap backlog stage 1 sampai HUD Fase A bukti Studio ada. Dokumen plan ini tugas administratif tertulis, bukan bukti fitur enak dimainkan atau layak publish.

# Flow State Machine - Scary Neighbor

Tanggal: 2026-12-13. Stage: PRD desain, belum implementasi.
Dokumen ini menetapkan state kanonik, transisi, HUD, kamera, payload, bot, dan anti-ghosting. Ini desain, bukan bukti implementasi. Semua angka yang belum ada di brief ditandai TBD dan menunggu Owner atau playtest.

Sumber: `private/HERMES_FULL_BRIEF.md` bagian 8, 10.1 sampai 10.5, 11.1 sampai 11.5; `docs/design/visual-prd.md`; `loop/LESSONS.md`.

Aturan dasar:

- Server adalah sumber kebenaran. Client hanya mengirim intent.
- Setiap transisi punya syarat masuk, syarat batal, payload, HUD, kamera, prompt, chat atau ping, bot decision, dan test.
- Tidak ada payload publik yang membawa role, PreferredClass peserta lain, posisi kunci exact, atau identitas Neighbor sebelum End.

## 1. Daftar state kanonik

### 1.1 State ronde (satu nilai aktif untuk seluruh server)

| State | Makna | Catatan |
| --- | --- | --- |
| MainMenu | Pemain di menu utama, belum masuk lobby | Tidak ada ronde |
| Lobby | Diorama teras, enam slot peserta, setting panel | Substate ClassSelect |
| ClassSelect | Kartu kelas dibuka dari Lobby | Substate visual, bukan ronde baru |
| ReadyGate | Gate evaluasi Ready di atas Lobby | Nilai state terpisah untuk test dan HUD, tampilan tetap Lobby |
| Countdown | Hitung mundur dengan snapshot roster | Gerak dibatasi, audio diredam |
| RoleReveal | Kartu role privat, objective singkat | Non-blocking, gerak lambat |
| Playing | Ronde berjalan | Banyak substate pemain |
| Ended | Hasil, Neighbor terungkap, statistik, rematch | Denom rematch hanya peserta end screen |

### 1.2 Substate pemain saat ronde berjalan

| Substate | Jenis | Arti |
| --- | --- | --- |
| Active | default | Kid normal, Neighbor menyamar, atau Monster |
| Hidden | sementara | Di dalam hide spot, occupancy milik server |
| Channeling | sementara | Sedang channel insert, rescue, disarm, ladder, transform, hide atau unhide |
| Transforming | sementara | Neighbor channel menjadi Monster |
| Stunned | sementara | Terkena stun, channel batal |
| Held | persisten sementara | Digenggam Neighbor atau Monster |
| Captured | persisten | Di kurungan, menunggu rescue lever |
| Escaped | terminal | Sudah escape, tidak bisa scout atau ghosting |
| Spectator | persisten sampai ronde selesai | Mati, disconnect, timeout AFK, atau keluar dari peran aktif |
| QueueSpectator | persisten sampai ronde selesai | Masuk tengah ronde atau countdown, menunggu ronde berikutnya |

### 1.3 Prioritas substate

Server menyimpan satu base state dan overlay sementara. Aturan resolusi:

1. Base state persisten: QueueSpectator, Spectator, Escaped, Captured, Held, Active. Prioritas terminal: Escaped dan Captured tidak bisa ditimpa Held.
2. Overlay sementara hanya diizinkan di atas Active atau Held sesuai aturan: Hidden dan Channeling hanya di atas Active; Transforming hanya di atas Active saat Neighbor; Stunned boleh menimpa Channeling dan Transforming (membatalkan channel), tidak menimpa Captured, Escaped, atau QueueSpectator.
3. Grab ke pemain Hidden ditolak server. Pemain harus keluar hide dulu.
4. Held yang diserahkan ke kurungan menjadi Captured. Held tidak bisa langsung menjadi Escaped.
5. Disconnect memindahkan pemain ke Spectator (Kid) kecuali aturan khusus yang masih TBD di bagian 9.

## 2. Diagram transisi

### 2.1 ASCII alur ronde

```text
MainMenu
   |
   | EnterLobby (intent)
   v
Lobby <-------------------+-------------------+
   |  ^                   |                   |
   |  | CloseClass       |                   |
   v  |                   |                   |
ClassSelect                |                   |
   |                       |                   |
   | ReadyGate masuk      | Gate batal        |
   v                       |                   |
ReadyGate -----------------+                   |
   |                                           |
   | semua manusia Ready, roster snapshot sah  |
   v                                           |
Countdown --(unready, menu, disconnect,---------+
   |          blocker berubah) cancel
   | countdown habis
   v
RoleReveal
   |
   | reveal selesai atau pemain bergerak
   v
Playing ---(win condition)---> Ended
   |                             |
   |                             +--> Lobby (Rematch)
   |                             +--> MainMenu (Menu atau leave)
   |
   +--> substate pemain: Held, Captured, Escaped, Hidden,
        Transforming, Channeling, Stunned, Spectator, QueueSpectator
```

### 2.2 Mermaid alur ronde

```mermaid
stateDiagram-v2
    [*] --> MainMenu
    MainMenu --> Lobby: EnterLobby
    Lobby --> ClassSelect: OpenClassCard
    ClassSelect --> Lobby: CloseOrConfirm
    Lobby --> ReadyGate: GateAktif
    ReadyGate --> Lobby: Unready atau BlockerBerubah
    ReadyGate --> Countdown: SemuaManusiaReady
    Countdown --> Lobby: Cancel
    Countdown --> RoleReveal: WaktuHabis
    RoleReveal --> Playing: RevealSelesai
    Playing --> Ended: WinCondition
    Ended --> Lobby: Rematch
    Ended --> MainMenu: Menu
    Lobby --> MainMenu: LeaveLobby
```

### 2.3 Mermaid substate pemain

```mermaid
stateDiagram-v2
    [*] --> Active
    Active --> Hidden: HideDiterima
    Hidden --> Active: Unhide atau DipaksaKeluar
    Active --> Channeling: StartChannel
    Channeling --> Active: Selesai atau Batal
    Channeling --> Stunned: TerkenaStun
    Active --> Stunned: StunValid
    Stunned --> Active: StunSelesai
    Active --> Held: GrabValid
    Held --> Active: WiggleAtauRescueStun
    Held --> Captured: DiserahkanKeKurungan
    Captured --> Active: RescueLever
    Active --> Escaped: EscapeValid
    Active --> Spectator: DisconnectAtauTimeout
    Spectator --> QueueSpectator: JoinRondeBaru
    QueueSpectator --> Active: RondeBerikutnya
```

Substate `Transforming` adalah overlay khusus Neighbor: `Active (menyamar) -> Transforming -> Active (Monster)`, dengan batal kembali ke menyamar.

## 3. Tabel transisi wajib

Kolom bot decision hanya menyebut keputusan yang boleh jalan di state itu. Detail aturan bot ada di bagian 6.

### 3.1 Transisi ronde

| ID | Dari | Ke | Syarat masuk | Syarat batal | Payload server ke client | HUD | Kamera | Prompt | Chat atau ping | Bot decision | Test |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R1 | MainMenu | Lobby | Player valid, tidak diblokir, intent `EnterLobby` | Player keluar server | `LobbyRoster` publik, `ClassCards`, `GateStatus` | Lobby | Orbit teras, FOV 66, max zoom 26 (hipotesis PRD) | EnterLobby, Settings, HowToPlay | Chat lobby penuh | Bot hanya spawn slot, diam | T-FLOW-001 |
| R2 | Lobby | ClassSelect | Intent `OpenClassCard` | Intent `CloseClass` atau pindah menu | `ClassDetail` untuk kelas publik yang tersedia, `OwnSelection` privat | Kartu kelas | Kamera UI fokus, dunia tetap terlihat | Pilih, Detail, Tutup | Chat lobby penuh | Bot boleh mengevaluasi kelas sendiri, tidak mengubah kelas manusia | T-FLOW-002 |
| R3 | ClassSelect | Lobby | Intent `CloseClass` atau `ConfirmClass` | Player keluar | `OwnSelection` privat, `LobbyRoster` update field kelas milik sendiri | Lobby | Orbit teras | EnterLobby, Ready | Chat lobby penuh | Bot menyimpan pilihan sendiri | T-FLOW-003 |
| R4 | Lobby | ReadyGate | Minimal satu manusia peserta dan roster lobby stabil | Semua peserta keluar | `GateStatus` (readyCount, humanCount, blockers), tanpa role | Lobby plus panel gate | Orbit teras | Ready, Unready, EnterLobby | Chat lobby | Bot ready bertahap, tidak menekan start | T-FLOW-004 |
| R5 | ReadyGate | Lobby | Manusia unready, pindah menu, disconnect, atau blocker berubah | Tidak ada | `GateStatus` baru, `Notify` satu baris | Lobby | Orbit teras | Ready, Unready | Chat lobby | Bot berhenti menambah ready bila gate batal, status ready bot tidak menahan ronde | T-FLOW-005 |
| R6 | ReadyGate | Countdown | Semua manusia peserta Ready, roster snapshot sah, tidak ada blocker | Salah satu manusia unready, kembali menu, disconnect, blocker berubah | `CountdownSnapshot`: endsAt, roster publik, mode, tips. Tanpa role | Countdown | FOV 68, max zoom 20, roster dan tips | Batal Siap | Chat dibatasi, tanpa ping posisi | Bot freeze, tidak memulai, tidak membatalkan | T-FLOW-006 |
| R7 | Countdown | Lobby | Unready, menu, disconnect, roster berubah, atau gate tidak lagi sah | Tidak ada | `CountdownCancelled` dengan alasan publik, `GateStatus` | Lobby | Orbit teras | Ready, Unready | Chat lobby | Bot kembali diam di slot | T-FLOW-007 |
| R8 | Countdown | RoleReveal | Timer habis dan snapshot masih sama | Tidak ada, snapshot sudah dibekukan | `RolePayload` privat per pemain (role, class, objective maksimal tiga baris), `RoundStartPublic` tanpa role | RoleReveal | FOV 68, max zoom 20, gerak lambat | Tidak ada aksi ronde selain gerak lambat | Chat dibatasi, ping nonaktif | Bot menerima payload yang sama secara adil, tanpa oracle | T-FLOW-008 |
| R9 | RoleReveal | Playing | Reveal selesai atau pemain sudah bergerak melewati batas lambat | Tidak ada | `HudConfig`, `RoundTimer`, `LockCount`, `PublicStatus` | Playing | Profil per role di tabel kamera | Sesuai konteks | Quick chat, ping sesuai aturan kelas | Bot mulai bertindak | T-FLOW-009 |
| R10 | Playing | Ended | Win condition mayoritas dievaluasi server | Tidak ada | `EndResult`: hasil, Neighbor terungkap, statistik singkat, MVP, reward bila ada | Ended | Kamera end overview | Rematch, Lobby, Menu | Chat end, ping nonaktif | Bot berhenti, tidak vote rematch | T-FLOW-010 |
| R11 | Ended | Lobby | Rematch lulus dari denominator end screen, atau tombol Lobby | Pemain keluar server | `RematchResult`, `LobbyRoster` baru, Ready direset | Lobby | Orbit teras | Ready, EnterLobby | Chat lobby | Bot kembali ke slot, ready bertahap | T-FLOW-011 |
| R12 | Ended | MainMenu | Tombol Menu atau leave | Tidak ada | `BackToMenu` | MainMenu | Kamera menu | Play, Settings | Chat nonaktif | Bot tidak menahan server | T-FLOW-012 |
| R13 | Lobby | MainMenu | Intent `LeaveLobby` | Tidak ada | `BackToMenu` | MainMenu | Kamera menu | Play | Chat nonaktif | Bot tidak terpengaruh | T-FLOW-013 |
| R14 | Playing | Ended | Tidak ada manusia aktif tersisa (semua disconnect atau spectator) | Tidak ada | `EndResult` dengan hasil dan alasan publik | Ended | Kamera end | Menu | Chat end | Bot tidak memulai rematch | T-FLOW-014 |
| R15 | Ended | Countdown | Hanya bila Owner memutuskan rematch langsung. Default sekarang: tidak dipakai | Vote batal | `CountdownSnapshot` | Countdown | FOV 68 | Batal Siap | Dibatasi | Bot freeze | T-FLOW-015 (skip default) |

### 3.2 Transisi pemain saat Playing

| ID | Dari | Ke | Syarat masuk | Syarat batal | Payload | HUD | Kamera | Prompt | Chat atau ping | Bot decision | Test |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | Active | Hidden | Hide spot kosong, jarak dan facing sah, bukan Monster | Spot diambil, player keluar, ronde selesai | `HiddenState` privat (spotId tidak disiarkan ke pemain lain), occupancy server | HUD menyusut | FOV khusus hide, max zoom 8, offset -0.55 (hipotesis PRD) | Keluar | Chat tetap boleh, ping posisi nonaktif | Bot Kid boleh hide bila terancam, bot Neighbor tidak mendapat identitas Hidden | T-PLAY-001 |
| P2 | Hidden | Active | Intent `Unhide`, atau dipaksa keluar oleh aturan spot | Ronde selesai | `HiddenState` clear, posisi keluar | HUD normal | Kembali ke kamera role | Sesuai konteks | Chat boleh, ping posisi boleh bila kelas mengizinkan | Bot keluar bila aman atau spot dikompromikan | T-PLAY-002 |
| P3 | Active | Channeling | Target sah, jarak PromptDistance, facing dot sah, state dan cooldown sah | Target hilang, gerak terlalu jauh, stun, state berubah, inventory berubah | `ChannelState` privat: jenis, progress, target publik bila target publik | HUD normal plus ring progres | Kamera role | Prompt konteks: Pasang kunci, Rescue, Disarm, Naik tangga, Transform | Chat boleh, ping nonaktif selama channel | Bot memakai jalur server sama | T-PLAY-003 |
| P4 | Channeling | Active | Progress penuh, cancel, stun, atau target tidak valid | Tidak ada | `ChannelState` selesai atau batal dengan alasan | HUD normal | Kamera role | Kembali konteks | Chat boleh | Bot mencatat hasil, tidak retry buta | T-PLAY-004 |
| P5 | Active (Neighbor) | Transforming | Cooldown transform siap, saksi dan jarak diperiksa sesuai aturan, state bukan Monster | Stun, cancel, ronde selesai | `TransformState` privat, `TransformCue` publik terbatas tanpa identitas Neighbor | HUD Monster muncul saat selesai | Kamera Monster saat selesai, offset +0.35 | Transform | Ping nonaktif | Bot Neighbor hanya transform dari persepsi atau memory | T-PLAY-005 |
| P6 | Transforming | Active (Monster) | Channel transform penuh | Tidak ada | `MonsterState` publik jarak terbatas, ability Monster | HUD Monster | FOV +4, max zoom 19 | Grab, Trap, Kembali menyamar | Ping nonaktif | Bot Monster chase dari persepsi | T-PLAY-006 |
| P7 | Transforming | Active (menyamar) | Cancel, stun, atau gagal | Tidak ada | `TransformState` clear, notify satu baris | HUD Kid paritas | Kamera menyamar | Konteks Kid | Ping sesuai kelas | Bot kembali bluff atau patroli | T-PLAY-007 |
| P8 | Active atau Channeling | Stunned | Sumber stun sah, jarak dan line of sight server | Tidak ada | `StunState` publik terbatas, tanpa penyebab rahasia | HUD normal plus efek tepi layar | Kamera role, efek dikurangi bila reduced effects | Tidak ada prompt selama stun | Chat boleh, ping nonaktif | Bot menunggu stun selesai, tanpa input palsu | T-PLAY-008 |
| P9 | Stunned | Active | Durasi stun habis | Disconnect memindahkan ke Spectator | `StunState` clear | HUD normal | Kamera role | Konteks | Chat boleh | Bot lanjut recovery | T-PLAY-009 |
| P10 | Active (Kid) | Held | Grab valid: jarak dekat, facing, line of sight server, target bukan Hidden, cooldown sah | Rescue stun, wiggle penuh, carrier disconnect, ronde selesai | `HeldState` publik (held bukan identitas Neighbor), carrier tidak disiarkan ke Kid lain | HUD Held, objective digenggam | Kamera mengikuti carrier, detail TBD | Wiggle bila aturan mengizinkan | Chat dibatasi, ping posisi nonaktif | Bot Kid rescue designated bila sah, bot Neighbor membawa ke kurungan | T-PLAY-010 |
| P11 | Held | Active | Wiggle penuh atau rescue stun dari Kid lain | Disconnect, ronde selesai | `HeldState` clear, posisi drop | HUD normal | Kamera role | Konteks | Chat boleh | Bot rescue berhenti setelah lepas | T-PLAY-011 |
| P12 | Held | Captured | Carrier menyerahkan ke titik kurungan, server validasi | Tidak ada | `CapturedState` publik, cageId publik, rescueAvailable | HUD Captured | Kamera kurungan tetap, FOV 62 | Tunggu rescue | Chat dibatasi, tanpa ping posisi aktif | Bot Neighbor kembali menyamar, bot Kid rescue mempertimbangkan | T-PLAY-012 |
| P13 | Captured | Active | Rescue lever channel penuh, kurungan tidak kosong | Disconnect, ronde selesai | `CapturedState` clear, `RescueCue` publik | HUD normal | Kamera role | Konteks | Chat boleh | Bot rescue designated berangkat | T-PLAY-013 |
| P14 | Active | Escaped | Zona escape sah, basement terbuka atau aturan final terpenuhi | Tidak ada | `EscapedState` publik nama dan status, tanpa posisi | HUD Escaped | Landmark atau director, bukan free scout | Tidak ada | Chat dibatasi, tanpa ping posisi aktif | Bot Kid escape bila rute sah | T-PLAY-014 |
| P15 | Active, Held, Captured | Spectator | Disconnect, timeout AFK, atau keluar peran. Kid tetap di denominator | Tidak ada | `SpectatorView`: roster publik dan status lock, tanpa posisi exact | HUD Spectator | Free camera terclamp hanya spectator murni, FOV 70 | Ganti target, kamera | Chat guard fail-closed | Bot tidak menerima info spectator | T-PLAY-015 |
| P16 | QueueSpectator | Spectator | Ronde mulai atau sedang berjalan | Ronde selesai | `SpectatorView` director | HUD Queue | Director camera | Ganti target | Chat guard fail-closed | Tidak ada | T-PLAY-016 |
| P17 | Spectator | QueueSpectator | Ronde selesai dan pemain memilih menunggu ronde berikutnya | Pemain keluar | `QueueState` | HUD Queue | Director | Ready untuk ronde berikutnya | Chat lobby berikutnya | Tidak ada | T-PLAY-017 |
| P18 | QueueSpectator | Lobby | Ronde selesai | Keluar server | `LobbyRoster` | Lobby | Orbit teras | Ready | Chat lobby | Bot menunggu gate | T-PLAY-018 |

Catatan: P15 memakai aturan denominator eksplisit. Disconnect Kid tetap dihitung. Escaped tidak terhapus oleh disconnect.

## 4. HUD visibility matrix

Nilai: `V` tampil, `H` sembunyi, `K` kontekstual (hanya bila relevan), `P` parsial atau disensor.

| State | Timer | Objective | Lock dot | Role chip | Inventory | Ability | Stamina | Feed | Notify | Pause | Nameplate | Highlight |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| MainMenu | H | H | H | H | H | H | H | H | K | V | H | H |
| Lobby | H | H | H | H | H | H | H | K | V | V | V | H |
| ClassSelect | H | H | H | H | H | H | H | H | K | K | V | H |
| ReadyGate | H | H | H | H | H | H | H | K | V | V | V | H |
| Countdown | H | H | H | H | H | H | H | K | V | K | V | H |
| RoleReveal | H | K | H | V | H | H | H | H | V | K | H | H |
| Playing (Kid) | V | V | V | V | V | V | K | V | V | V | H | K publik saja |
| Playing (Neighbor menyamar) | V | V | V | V | V | V | K | V | V | V | H | K publik saja |
| Playing (Monster) | V | V | V | V | H | V | K | V | V | V | H | K publik terbatas |
| Hidden | V | P | H | P | H | K | H | P | K | V | H | H |
| Transforming | V | P | H | P | H | H | K | P | V | V | H | K cue publik |
| Channeling | V | V | K | V | K | H | K | V | K | V | H | K publik saja |
| Stunned | V | P | H | P | H | H | H | P | K | V | H | H |
| Held | V | P | H | P | H | K wiggle | K | P | V | K | H | V held publik |
| Captured | V | P | H | P | H | H | H | P | V | V | H | V kurungan saja |
| Escaped | H | H | H | P | H | H | H | P | K | V | H | H |
| Spectator | V | H | P status lock | H | H | H | H | P | K | V | H roster saja | H posisi aktif |
| QueueSpectator | V | H | P status lock | H | H | H | H | P | K | V | H roster saja | H posisi aktif |
| Ended | H | H | H | V hasil | H | H | H | K | V | V | V roster end | H |

Larangan: minimap, objective permanen, feed ramai, panel tutorial permanen, tombol berserakan. Notifikasi harus dedupe dan antre prioritas.

## 5. Kamera per state

Angka FOV dan zoom adalah hipotesis dari visual PRD, menunggu screenshot dan playtest.

| State | FOV | Max zoom | Profil |
| --- | --- | --- | --- |
| MainMenu | TBD | TBD | Diorama halaman rumah malam |
| Lobby | 66 | 26 | Orbit diorama teras |
| ClassSelect | TBD | TBD | Fokus kartu kelas, dunia tetap terlihat |
| ReadyGate | 66 | 26 | Sama Lobby |
| Countdown | 68 | 20 | Roster dan tips |
| RoleReveal | 68 | 20 | Gerak lambat, kartu privat |
| Playing Kid | 70 | 16 | Portrait 76 |
| Playing Neighbor menyamar | sama Kid | 17 | Paritas HUD dan kamera |
| Playing Monster | +4 | 19 | Offset +0.35 |
| Hidden | TBD | 8 | Offset -0.55 |
| Transforming | Kamera menyamar lalu Monster | TBD | Cue publik terbatas |
| Channeling | Kamera role | sama role | Tanpa zoom tambahan |
| Stunned | Kamera role | sama role | Efek reduced effects dihormati |
| Held | Kamera mengikuti carrier | TBD | Detail TBD |
| Captured | 62 | tetap | Kamera kurungan |
| Escaped | TBD | terclamp | Landmark atau director, bukan free scout |
| Spectator | 70 | terclamp | Landmark, director, free terbatas hanya spectator murni |
| QueueSpectator | 70 | terclamp | Director, bukan free scout |
| Ended | TBD | TBD | Overview hasil |

## 6. Aturan bot

1. Bot tidak boleh memulai ronde. Hanya manusia yang memenuhi gate Ready.
2. Bot tidak memasang lock, tidak menekan start, dan tidak membatalkan countdown.
3. Bot ready bertahap, dengan jeda dan distribusi yang tidak terlihat seperti satu tombol. Bot ready tidak dihitung sebagai manusia untuk gate.
4. Bot adalah peserta denominator. Bot ikut dihitung dalam mayoritas, role assignment, lock count, dan scaling sesuai aturan final yang masih TBD.
5. Bot publik berlabel BOT. Bot tidak membuka host settings, dynamic difficulty publik, quest farming, atau dev command.
6. Bot hanya bertindak setelah Playing. Di Lobby, ReadyGate, Countdown, RoleReveal, dan Ended bot diam atau melakukan aksi kosmetik.
7. Bot adil: tidak menerima identitas Neighbor menyamar, posisi kunci exact tanpa line of sight, info spectator, atau memory dari state Captured, Escaped, Held.
8. Bot Kid hanya mengetahui kunci, item, hide spot bila terlihat, kecuali petunjuk last-key yang sah. Bot Detective hanya menerima hint terkuantisasi.
9. Bot Neighbor hanya menerima Kid yang terlihat atau terdengar. Bluff hanya bila ada Kid saksi terlihat dan menghadap bot. Fake action memakai jalur server yang sama dengan manusia.
10. Bot spectator tidak aktif. Bot tidak menerima payload spectator.
11. Speed bot maksimal faktor manusia 1.0. Reaction time Easy, Normal, Hard harus adil.
12. Pathfinding memakai blockedNodes dengan waktu, menghormati basement terkunci dan kurungan, dan mencatat bot_no_route tanpa menyimpan Destination palsu.

## 7. Edge case

| Kasus | Aturan desain | Status |
| --- | --- | --- |
| Disconnect di Lobby | Slot dikosongkan, roster update, host marker pindah bila perlu | Fondasi |
| Disconnect di Countdown | Countdown batal ke Lobby, ready dipertahankan atau direset TBD | Perlu keputusan |
| Disconnect Kid saat Playing | Masuk Spectator, tetap di denominator mayoritas eksplisit | Fondasi |
| Disconnect saat Held | Pemain keluar dari Held. Apakah dianggap Captured, dibebaskan, atau hilang dari map TBD. Tetap di denominator | TBD, butuh Owner |
| Disconnect saat Captured | Kurungan kosong, rescue lever tidak menggantung. Tetap di denominator | TBD |
| Disconnect Neighbor awal | Tidak memberi reward farming penuh. Ronde boleh diakhiri atau dilanjutkan TBD | Fondasi sebagian |
| Disconnect setelah Escaped | Escape tidak terhapus | Fondasi |
| AFK blocker di Lobby atau Countdown | Peringatan, lalu QueueSpectator ronde berikutnya. Solo tidak dihukum timeout | Fondasi |
| AFK saat Playing | TBD: tetap rentan di dunia atau timeout ke Spectator | TBD |
| Join tengah Countdown | QueueSpectator, tidak masuk snapshot | Fondasi |
| Join tengah Playing | QueueSpectator, director camera | Fondasi |
| Unready saat Countdown | Countdown batal, kembali Lobby | Fondasi |
| Host pindah | Private owner memegang host. Di public, penanda host hanya kosmetik roster. Aturan final TBD | TBD |
| Blocker berubah (peserta kurang) | Countdown batal, gate dievaluasi ulang | Fondasi |
| Rematch denominator | Hanya peserta end screen, dievaluasi ulang saat vote, BackToMenu, PlayerRemoving | Fondasi |
| Player returned | Rejoin dalam ronde yang sama dipetakan lewat UserId. Default aman: QueueSpectator. Pemulihan slot lama TBD | TBD |
| Player removed saat Ended | Dihapus dari denominator rematch | Fondasi |
| Semua manusia keluar saat Playing | Ronde diakhiri dengan alasan publik, bukan softlock | Usulan |
| Kurungan penuh | Rescue lever state jujur, prompt precondition jujur | TBD |
| Player stuck di hide spot | Server memaksa keluar bila spot tidak valid atau ronde selesai | Usulan |

## 8. Anti-ghosting per state

Prinsip: status nonaktif atau terbatas tidak boleh menerima informasi posisi, identitas, inventory, atau progres channel dari pemain aktif. Guard chat fail-closed untuk role tidak dikenal dan Held.

| Penerima | Info yang TIDAK boleh direplikasi | Yang boleh |
| --- | --- | --- |
| Spectator | Posisi exact pemain aktif, posisi kunci exact, identitas Neighbor menyamar, occupant hide spot, trap location, inventory dan stamina aktif, prompt aktif | Timer, status lock publik, roster publik, held dan captured publik, hasil akhir |
| QueueSpectator | Sama seperti Spectator, plus tidak boleh free camera scout | Director view, timer, status lock publik, roster publik |
| Captured | Posisi exact pemain aktif, ping posisi, kunci exact, identitas Neighbor, trap, inventory aktif | HUD kurungan, status rescue, timer, roster publik, status lock |
| Escaped | Posisi exact pemain aktif, ping posisi, identitas Neighbor sebelum End, channel progress | HUD escaped, timer, hasil saat Ended |
| Held | Chat aktif, ping posisi, prompt pemain aktif, info spectator, posisi kunci exact di luar line of sight carrier | HUD Held, wiggle, status rescue publik, cue publik |

Aturan tambahan:

- TextChatService ShouldDeliverCallback dipakai untuk guard chat bila tersedia. Guard menolak untuk Spectator, QueueSpectator, Captured, Escaped, Held, dan role tidak dikenal.
- Captured dan Escaped tidak menerima ping posisi pemain aktif.
- Quick chat anti-ghosting dan duplicate suppression.
- Mute lokal menyaring quick chat dan ping perangkat sendiri.
- Legacy chat, voice platform, dan chat eksternal tidak tercakup kode. Harus dinyatakan jujur dan diputuskan Owner sebelum publik.
- Atribut Hidden, Stunned, Spectator tidak direplikasi ke semua client tanpa kebutuhan.
- Seed ronde tidak dikirim ke client yang bisa memprediksi spawn.

## 9. Acceptance criteria

Format checklist, dapat dites.

- [ ] AC-01: Tidak ada ronde yang mulai tanpa Ready eksplisit dari semua manusia peserta.
- [ ] AC-02: Bot tidak pernah menjadi alasan tunggal gate Ready lulus.
- [ ] AC-03: Countdown batal bila manusia unready, kembali menu, disconnect, atau roster berubah.
- [ ] AC-04: Join tengah Countdown atau Playing menjadi QueueSpectator, bukan peserta ronde.
- [ ] AC-05: Setiap state punya minimal satu jalur masuk dan satu jalur keluar. Tidak ada softlock pada roster kosong, semua disconnect, atau semua spectator.
- [ ] AC-06: RolePayload hanya dikirim ke pemain sendiri. Tidak ada payload publik berisi role, PreferredClass peserta lain, posisi kunci exact, atau identitas Neighbor.
- [ ] AC-07: Nameplate mati selama Playing.
- [ ] AC-08: Highlight Playing hanya untuk status publik: Held, Captured, Monster jarak terbatas.
- [ ] AC-09: HUD mengikuti visibility matrix. Tidak ada elemen HUD yang menumpuk permanen di state yang seharusnya sembunyi.
- [ ] AC-10: Notify dan feed tidak menampilkan event yang sama dua kali.
- [ ] AC-11: Chat dan ping dari Spectator, QueueSpectator, Captured, Escaped, Held ditolak oleh guard fail-closed.
- [ ] AC-12: Captured, Escaped, dan QueueSpectator tidak mendapat kamera free scout.
- [ ] AC-13: Held, Captured, Escaped, dan disconnect eksplisit masuk denominator sesuai aturan, tanpa double count.
- [ ] AC-14: Rematch hanya dihitung dari peserta end screen, dan dievaluasi ulang saat PlayerRemoving.
- [ ] AC-15: Transform, grab, rescue, dan escape divalidasi server: jarak, facing, line of sight, state, cooldown, inventory, kepemilikan.
- [ ] AC-16: Client hanya intent. Manipulasi payload client tidak mengubah role, kunci, atau hasil ronde.
- [ ] AC-17: Bot tidak menerima info spectator, posisi kunci tanpa line of sight, atau identitas Neighbor.
- [ ] AC-18: Setiap transisi di tabel punya test bernama di `tests/luau`.
- [ ] AC-19: Reduced effects menghormati pengaturan pemain pada stun, transform, dan chase.
- [ ] AC-20: Tidak ada state yang menyilangkan role rahasia ke payload publik, kamera, chat, ping, roster, atau nameplate.

### 9.1 Test transisi yang nanti harus ditulis di `tests/luau`

Belum ada test di repo. Daftar ini rencana, bukan bukti lulus.

- `T-FLOW-001` sampai `T-FLOW-014`: jalur ronde utama, cancel, dan ended.
- `T-FLOW-006A`: bot tidak memulai ronde, manusia satu tidak ready tidak memicu start.
- `T-FLOW-007A`: unready saat countdown mengembalikan ke Lobby tanpa kehilangan roster.
- `T-FLOW-008A`: RolePayload privat, tidak ada role di payload publik.
- `T-FLOW-010A`: rematch denominator mengabaikan pemain yang tidak ada di end screen.
- `T-PLAY-001` sampai `T-PLAY-018`: substate pemain, termasuk hide, channel, transform, stun, held, captured, escaped, spectator, queue spectator.
- `T-PLAY-010A`: grab ke Hidden ditolak.
- `T-PLAY-012A`: Held ke Captured hanya lewat kurungan valid.
- `T-PLAY-015A`: disconnect Kid tetap di denominator dan tidak softlock.
- `T-GHOST-001`: Spectator chat ditolak.
- `T-GHOST-002`: Captured tidak menerima ping posisi.
- `T-GHOST-003`: Held chat fail-closed.
- `T-GHOST-004`: QueueSpectator tidak mendapat free camera.
- `T-HUD-001`: visibility matrix per state, termasuk Hidden menyusut dan Playing tanpa nameplate.
- `T-BOT-001`: bot tidak menerima identitas Neighbor atau posisi kunci tanpa line of sight.

## 10. Celah tersisa

Belum diputuskan dan butuh Owner atau playtest:

1. Durasi Countdown, RoleReveal, rematch vote, dan end screen selain 15 detik fondasi v0.8. Belum ada angka final.
2. Disconnect saat Held atau Captured: apakah pemain dianggap hilang, dibebaskan, atau tetap di kurungan, dan bagaimana pengaruhnya ke denominator dan rescue lever.
3. Rejoin dalam ronde yang sama: apakah selalu QueueSpectator atau boleh memulihkan slot lama lewat UserId. Roblox tidak menjamin Player instance yang sama.
4. Rematch: threshold mayoritas, apakah kembali ke Lobby dengan Ready reset atau langsung Countdown. Default dokumen ini Lobby.
5. Host pindah: di private server owner menang, tetapi aturan host di public server belum diputuskan.
6. AFK saat Playing: tetap rentan di dunia atau timeout ke Spectator.
7. Neighbor disconnect di tengah ronde: ronde diakhiri, dilanjutkan dengan bot, atau ditutup tanpa reward.
8. Ready dipertahankan atau direset setelah Countdown batal.
9. Denominator dan role assignment untuk solo atau dua manusia dengan bot, termasuk apakah bot dihitung penuh dalam mayoritas.
10. Kamera Held dan kamera MainMenu belum punya angka FOV atau zoom.
11. Voice chat dan chat eksternal di luar kendali kode. Butuh keputusan Owner sebelum publik.
12. Semua angka FOV, zoom, dan clearance di dokumen ini menunggu screenshot Studio dan playtest manusia.

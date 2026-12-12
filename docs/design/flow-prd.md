# Flow PRD - Scary Neighbor

Tanggal: 2026-12-13
Stage: 3 (PRD dan acceptance criteria), lanjut ke stage 4 (kritik anti-slop)
Pemilik dokumen: sn-design
Status: Menunggu audit ulang

Dokumen ini arah desain, bukan bukti implementasi. Semua angka px, FOV, durasi, dan ukuran di sini adalah hipotesis desain yang harus divalidasi di Roblox Studio lewat screenshot POV pemain dan playtest Owner. Tidak ada asset ID, screenshot, atau hasil Studio yang dikarang di dokumen ini.

Dokumen state machine ada di `docs/design/flow-state-machine.md` dan ditulis paralel oleh agent lain. Dokumen ini hanya memakai nama state yang sama, tidak mendefinisikan ulang transisi.

---

## 0. Cara baca dokumen

- Setiap layar punya tujuh bagian: tujuan dan emosi, hierarki, layout, copy, state interaksi, animasi, accessibility, lalu acceptance criteria.
- "POV pemain" berarti yang benar-benar dilihat dan dirasakan pemain di layar, bukan yang dirancang di kertas.
- "Satu CTA utama" berarti tepat satu tombol amber penuh per layar. Aksi lain memakai gaya sekunder atau tersier.
- Semua warna merujuk palet `docs/design/visual-prd.md`. Semua font merujuk Gotham Black, Gotham Bold, Gotham Medium.
- Angka px adalah unit desain di kanvas 1920x1080 skala 1.0, bukan janji render di semua perangkat.

---

## 1. Prinsip flow

1. Flow terasa sebagai rumah dan ritual, bukan deretan panel. Alasan: v0.7 ditolak karena game langsung Playing dan lobby tidak terasa.
2. Satu fokus per layar. Alasan: mata pemain baru harus menemukan tombol utama dalam 3 detik.
3. Informasi masuk ke dunia dulu, UI kedua. Alasan: horror bekerja dari ruang dan cahaya, bukan dari teks.
4. Warna selalu ditemani simbol, huruf, atau bentuk. Alasan: colorblind dan layar HP murah.
5. HUD dikendalikan visibility matrix per state. Alasan: v0.7 menumpuk panel permanen.
6. Notifikasi dedupe, antre, dan berprioritas. Alasan: v0.7 menampilkan event yang sama dua kali.
7. Bot tidak boleh terlihat seperti manusia. Alasan: kepercayaan pemain lebih penting daripada lobby terlihat ramai.
8. Tidak menampilkan fitur yang belum ada. Alasan: setting palsu lebih buruk daripada setting kosong.

---

## 2. Peta layar dan state

| Layar | State kanonik | State lain yang hidup di layar ini |
| --- | --- | --- |
| Main Menu | MainMenu | - |
| Lobby Teras | Lobby | ClassSelect sebagai substate |
| Class Select | ClassSelect | - |
| Ready Gate | ReadyGate | - |
| Countdown | Countdown | - |
| Role Reveal | RoleReveal | - |
| Playing | Playing | Held, Captured, Escaped, Hidden, Transforming, Channeling, Stunned, Spectator, QueueSpectator |
| Ended | Ended | Rematch vote |

Aturan tampilan: state yang tidak ada di baris layar itu tidak boleh memunculkan panelnya. Contoh: panel Captured tidak boleh muncul di Ended.

---

## 3. Token bersama

### 3.1 Spacing dan radius

| Token | Nilai | Pakai |
| --- | --- | --- |
| Gap kecil | 8 px | antar ikon dan label, antar chip |
| Margin HUD | 12 px | jarak panel ke safe inset |
| Padding panel | 16 px | dalam kartu dan panel |
| Radius panel | 18 px | panel dan kartu |
| Radius tombol | 16 px | semua tombol |
| Radius label | 12 px | label kecil dan chip |

Alasan: konsisten dengan `visual-prd.md` dan brief 15.3. POV pemain dilayani: panel terasa satu keluarga bentuk, bukan tempelan acak.

### 3.2 Tipografi

| Peran | Font | Ukuran efektif |
| --- | --- | --- |
| Judul layar | Gotham Black | 32 px desktop, 24 px mobile |
| Angka countdown | Gotham Black | 72 px desktop, 48 px mobile |
| Nama kelas atau role | Gotham Black | 24 px |
| Tombol | Gotham Bold | 16 px |
| Isi | Gotham Medium | 14 px |
| Caption dan label | Gotham Medium | 12 px minimum |

Aturan: tidak ada teks gameplay di bawah 12 px efektif. `UITextSizeConstraint` wajib untuk teks yang bisa turun karena UIScale.

### 3.3 Motion

| Token | Durasi | Easing | Pakai |
| --- | --- | --- | --- |
| Micro | 0.12 s | Quad Out | hover, press, check |
| Base | 0.20 s | Quad Out | chip masuk, notify |
| Panel | 0.25 s | Quad Out masuk, Quad In keluar | panel dan kartu |
| Emphasis | 0.35 s | Back Out hanya untuk stamp hasil | hasil akhir |
| Loop | 2.4 sampai 4 s | Sine InOut | denyut objective, lampu |

Aturan: animasi menjelaskan perubahan state. Tidak ada animasi dekoratif yang mengulang tanpa alasan.

### 3.4 State interaksi generik

| State | Visual | Perilaku |
| --- | --- | --- |
| Default | Permukaan Night raised, teks Paper, stroke Rain teal transparansi 0.45 | Diam |
| Hover | Naik 2 px, terang 8 persen | Hanya desktop dengan mouse |
| Focus | Ring Rain teal 2 px, gap 2 px, skala 1.02 | Gamepad dan keyboard, tidak pernah direset oleh paket State |
| Pressed | Skala 0.97 | 0.1 s lalu kembali |
| Disabled | Teks Muted blue grey, isi 40 persen | Alasan selalu terbaca, tidak pernah tombol mati tanpa penjelasan |
| Loading | Spinner kecil 16 px, label tetap | Tombol tidak hilang, hanya berubah isi |
| Error | Satu baris Paper di bawah kontrol, aksi ulang jelas | Tidak ada pesan teknis mentah ke pemain |

Alasan: pemain harus selalu tahu apakah tombol bisa ditekan dan kenapa tidak. POV yang dilayani: pemain mobile yang menekan tombol dengan jempol dan pemain gamepad yang butuh fokus jelas.

---

## 4. MainMenu: Main Menu

### 4.1 Tujuan dan emosi

Tujuan: menjual rumah, hujan, dan satu keputusan masuk dalam 3 detik. Emosi yang harus terasa: berdiri di halaman basah, lampu teras menyala, ada sesuatu yang menonton dari jendela. Bukan dashboard aplikasi.

POV pemain: pemain baru yang baru join dari Roblox, mungkin di HP, harus langsung paham ini game horror rumah dan tombol mana yang masuk.

### 4.2 Hierarki visual

- Utama: fasad rumah dan CTA amber "Masuk Lobby" (malam pertama: "Mulai Malam Pertama").
- Sekunder: "Cara Main", "Pengaturan".
- Tersier: "Kredit", pemilih bahasa, mute, nomor versi kecil.

Aturan onboarding: sampai tutorial malam pertama selesai, CTA utama adalah "Mulai Malam Pertama". Setelah selesai, CTA kembali "Masuk Lobby". Alasan: pemain baru butuh satu jalur, bukan dua tombol setara.

### 4.3 Layout dan komposisi

Desktop dan laptop:
- Kamera diorama teras, rumah dan karakter terlihat, bukan panel penuh.
- Judul "Scary Neighbor" kiri atas, 40 px dari safe inset.
- CTA kanan bawah, minimum 220 x 56 px, margin 24 px.
- Aksi sekunder kiri bawah sebagai tumpukan teks, bukan deretan tombol besar.
- Ikon pengaturan kanan atas 44 x 44 px.

Tablet:
- Sama, CTA 200 x 52 px, jarak antar elemen 12 px.

Mobile landscape:
- CTA kanan bawah 180 x 52 px.
- Sekunder menjadi satu baris teks di atas CTA, maksimal tiga item.
- Kredit dipindah ke panel pengaturan.

Mobile portrait:
- Diorama atas 58 persen tinggi.
- Blok copy bawah 42 persen.
- CTA selebar layar dikurangi 24 px margin, tinggi 52 px.
- Sekunder grid 2 kolom, tiap target minimal 44 px.

Landscape pendek (568 x 320 dan 800 x 360):
- Judul diperkecil sampai 22 px.
- Hanya CTA dan dua aksi sekunder yang tampil. Kredit, bahasa, dan versi masuk panel pengaturan.
- Tidak ada panel yang menutup fasad rumah lebih dari 30 persen lebar.

Gamepad:
- Fokus awal langsung ke CTA.
- D-pad atau stick kiri memindah fokus, A menekan, B tidak melakukan apa pun di root.
- Ring fokus terlihat sebelum pemain menyentuh kontrol.

UIScale: 1.0 dasar, clamp 0.85 sampai 1.15. Di bawah 360 px lebar, skala dikunci 0.85.

### 4.4 Konten dan copy

| Elemen | ID | EN | Batas |
| --- | --- | --- | --- |
| CTA | Masuk Lobby | Enter Lobby | 3 kata |
| CTA malam pertama | Mulai Malam Pertama | Start First Night | 3 kata |
| Subjudul | Jangan masuk sendirian. | Don't go in alone. | 1 baris, 32 karakter |
| Sekunder 1 | Cara Main | How to Play | 3 kata |
| Sekunder 2 | Pengaturan | Settings | 1 kata |
| Tersier | Kredit | Credits | 1 kata |

Nama game "Scary Neighbor" tidak dilokalkan. Teks terpanjang EN wajib diuji overflow.

### 4.5 State interaksi

- Default: CTA amber penuh, teks Night indigo.
- Hover: CTA terang 8 persen dan naik 2 px.
- Focus: ring Rain teal.
- Pressed: skala 0.97.
- Disabled: saat teleport sedang berjalan, CTA berubah "Menyambung" dengan spinner, aksi lain redup.
- Loading: label "Menyambung" tetap di tempat, tidak ada layar putih.
- Error: satu baris "Tidak bisa masuk. Coba lagi." di bawah CTA, CTA berubah "Coba Lagi".

Alasan: kegagalan koneksi sering terjadi di Roblox dan tidak boleh terasa seperti game rusak.

### 4.6 Animasi dan feedback

- Kamera drift sangat lambat, 12 s bolak balik, Sine InOut.
- Hujan dan lampu teras adalah milik dunia, bukan UI.
- Judul fade 0.4 s saat load.
- CTA hover 0.15 s, press 0.1 s.
- Lampu teras berkedip jarang, 6 sampai 9 s sekali, tanpa flash keras.

Reduced motion: drift berhenti, kedip lampu dimatikan, hanya fade 0.1 s.

### 4.7 Accessibility

- Kontras teks Paper di Night indigo dan teks Night indigo di Porch amber memenuhi target 4.5:1.
- Minimum 12 px efektif.
- CTA selalu punya label teks, tidak pernah ikon saja.
- Focus gamepad terlihat.
- Subtitle tidak diperlukan di menu, tetapi cue audio tombol opsional.
- Colorblind aman karena CTA dibedakan oleh posisi, label, dan bentuk, bukan warna saja.

### 4.8 Acceptance criteria

Lulus bila:
- Pemain baru bisa menjawab dalam 3 detik: ini game apa dan tombol masuk mana.
- Hanya satu tombol amber penuh.
- Tidak ada TopBar hitam raksasa, memakai safe inset.
- Di 320 x 568, 568 x 320, 800 x 360, dan 1920 x 1080 tidak ada teks terpotong.
- Gamepad fokus terlihat tanpa menyentuh mouse.
- State loading dan error jujur, tidak menampilkan layar kosong.
- Malam pertama memprioritaskan tutorial, bukan dua CTA bersaing.

---

## 5. Lobby: Lobby Teras

### 5.1 Tujuan dan emosi

Tujuan: ritual berkumpul sebelum masuk rumah. Emosi: hangat di teras, cemas sosial ringan, "siapa yang akan ikut". Lobby harus terasa tempat, bukan ruang tunggu.

POV pemain: pemain yang join ke server dengan 1 manusia dan 5 bot, atau 6 manusia. Mereka harus tahu siapa manusia, siapa BOT, siapa host, dan apakah mereka sudah siap.

### 5.2 Hierarki visual

- Utama: enam podium mengelilingi titik cahaya dan CTA "Siap".
- Sekunder: nama, tag HOST atau BOT, kelas, level, status siap per peserta.
- Tersier: ringkasan setting match, pengaturan, cara main.

Aturan satu panel: roster, kartu kelas, dan setting tidak boleh terbuka bersamaan. Hanya satu panel tambahan di atas dunia pada satu waktu.

### 5.3 Layout dan komposisi

Desktop:
- Kamera orbit diorama teras, FOV 66, max zoom 26.
- Bar bawah setinggi 72 px berisi: ringkasan match dan ikon gear di kiri, enam chip peserta di tengah, CTA "Siap" di kanan.
- Chip peserta minimal 44 px tinggi karena bisa diklik untuk membuka kelas sendiri.
- Podium di dunia tetap menampilkan siluet dan lampu, bukan panel.

Tablet:
- Bar bawah 64 px, chip bisa scroll horizontal.

Mobile landscape:
- Bar bawah 64 px, chip scroll horizontal, CTA 160 x 48 px.
- Gear kanan atas 44 px.

Mobile portrait:
- Bottom sheet 40 persen tinggi, kamera di atas.
- Chip peserta satu baris scroll, CTA selebar sheet.
- Ringkasan setting satu baris di atas chip.

Landscape pendek:
- Bar bawah 56 px.
- Hanya CTA, chip scroll, dan gear. Ringkasan setting masuk panel gear.

Gamepad:
- Fokus masuk ke chip "kamu", lalu CTA.
- X membuka Class Select, Y membuka pengaturan.
- Fokus tidak direset saat paket State masuk.

### 5.4 Konten dan copy

| Elemen | ID | EN | Batas |
| --- | --- | --- | --- |
| CTA | Siap | Ready | 1 kata |
| CTA aktif | Batal Siap | Unready | 2 kata |
| Status tunggu | Menunggu 2 siap | 2 more to ready | 1 baris |
| Tag host | HOST | HOST | 4 karakter |
| Tag bot | BOT | BOT | 3 karakter |
| Ringkasan | Classic, 6 pemain, 6 lock, 8 menit | Classic, 6 players, 6 locks, 8 min | 1 baris, 48 karakter |
| Slot kosong | tidak ada teks, siluet hantu | sama | - |

Aturan: BOT selalu berlabel BOT. Tidak ada nama bot yang menyamar sebagai pemain manusia.

### 5.5 State interaksi

- Slot kosong: siluet hantu redup, tidak bisa diklik.
- Slot terisi: nama, kelas, level, status siap.
- Slot kamu: underline Rain teal dan label "Kamu".
- Host: tag HOST amber, bukan mahkota besar.
- Bot: tag BOT Muted blue grey, status siap bertahap.
- Disconnect: nama dicoret, chip mengecil 0.2 s, status "keluar".
- CTA default: "Siap" amber.
- CTA setelah siap: "Batal Siap" gaya outline Paper, bukan amber, karena aksi ini membatalkan.
- CTA disabled: "Menunggu pemain" bila server sedang mengunci roster.
- Loading: skeleton chip saat roster pertama masuk.
- Error: "Gagal bergabung ke lobby. Coba lagi." satu baris.

Pengaturan:
- Host bisa mengubah nilai yang benar-benar ditegakkan server.
- Non-host melihat ringkasan read-only.
- Setting yang mekaniknya belum ada tidak ditampilkan sama sekali, walaupun brief lama pernah menyebutnya. Alasan: payload jujur lebih baik daripada panel penuh fitur palsu.

### 5.6 Animasi dan feedback

- Podium menyala 0.4 s saat peserta masuk.
- Check siap muncul dengan skala 0.8 ke 1, 0.25 s Back Out kecil.
- Bot siap bertahap 0.8 sampai 1.4 s, tanpa animasi "mengetik" palsu.
- Chip disconnect mengecil dan fade 0.2 s.
- CTA siap berdenyut satu kali 0.3 s, bukan loop.
- Kamera orbit sangat lambat, 20 s per putaran, berhenti saat panel terbuka.

Reduced motion: check muncul tanpa skala, orbit berhenti.

### 5.7 Accessibility

- Status siap memakai ikon centang dan teks, bukan hijau saja.
- HOST dan BOT adalah teks, bukan warna saja.
- Kontras nama peserta di Night raised minimal 4.5:1.
- Chip interaktif minimal 44 px.
- Teks roster bisa turun sampai 12 px, tidak lebih kecil.
- Fokus gamepad terlihat.

### 5.8 Acceptance criteria

Lulus bila:
- Ronde tidak pernah mulai sebelum semua manusia menekan Siap.
- Bot tidak pernah memulai ronde sendiri.
- Enam slot terbaca di 320 px lebar lewat scroll, tanpa mengecil di bawah 44 px.
- HOST dan BOT selalu terbedakan dari manusia.
- Hanya satu panel tambahan terbuka pada satu waktu.
- Tidak ada setting yang belum ditegakkan server.
- Disconnect dan join di tengah lobby tidak membuat chip hantu permanen.
- Fokus gamepad tidak direset oleh paket State.

---

## 6. ClassSelect: Class Select

### 6.1 Tujuan dan emosi

Tujuan: memilih identitas kecil sebelum masuk rumah, dengan skill dan cooldown terbaca sebelum match. Emosi: antisipasi, rasa memiliki, "aku bawa peran ini".

POV pemain: pemain yang ingin tahu bedanya lima kelas tanpa membaca dinding teks.

### 6.2 Hierarki visual

- Utama: lima kartu kelas dan kartu terpilih.
- Sekunder: tiga fakta detail, yaitu peran tim, skill, cooldown.
- Tersier: level dan XP, tombol kembali.

Aturan: level dan XP tidak ditampilkan di lobby publik bila bisa menjadi tekanan sosial atau bocoran. Usulan: sembunyikan di match lobby, tampilkan di menu profil.

### 6.3 Layout dan komposisi

Desktop:
- Lima kartu sejajar, tiap kartu 148 x 196 px.
- Panel detail di kanan 320 px.
- CTA "Pakai Kelas" kanan bawah 200 x 52 px.
- "Kembali" kiri atas sebagai teks.

Tablet:
- Grid 3 plus 2, detail di bawah.

Mobile landscape:
- Lima kartu kecil 96 x 128 px satu baris, detail kanan 40 persen.

Mobile portrait:
- Carousel snap, satu kartu 72 persen lebar dengan potongan kartu berikutnya.
- Detail di bawah, maksimal tiga baris.
- CTA fixed bawah.

Landscape pendek:
- Kartu 88 x 116 px, detail tiga baris, CTA 160 x 44 px.

Gamepad:
- LB dan RB pindah kartu, A memilih, B kembali, X membuka detail penuh.

### 6.4 Konten dan copy

Nama kanonik kelas tetap EN di kode dan roster: Scout, Detective, Bagger, Brave, Leader. Nama tampilan ID diusulkan: Pengintai, Detektif, Pembawa, Pemberani, Pemimpin. Ini usulan, menunggu keputusan Owner.

| Elemen | Contoh ID | Contoh EN | Batas |
| --- | --- | --- | --- |
| Judul | Pilih Kelas | Choose Class | 2 kata |
| Peran | Membuka rute | Opens routes | 3 kata |
| Skill | Sprint lebih cepat | Faster sprint | 3 kata |
| Cooldown | 18 detik | 18 seconds | 1 baris |
| Tim | Pengintai | Scout | 1 kata |
| CTA | Pakai Kelas | Use Class | 2 kata |
| Kartu terkunci | Sudah dipakai | Taken | 2 kata |

Aturan: deskripsi kartu maksimal 90 karakter. Detail penuh maksimal tiga fakta, bukan tabel statistik.

### 6.5 State interaksi

- Default: kartu Night raised, ikon Paper, nama kelas.
- Hover: kartu naik 4 px, detail crossfade.
- Focus: ring Rain teal, detail ikut berubah.
- Pressed: skala 0.98.
- Selected: ring amber 2 px, ikon centang, detail menetap.
- Disabled: kelas unik yang sudah diambil menampilkan siluet dan "Sudah dipakai", tanpa nama pemain.
- Loading: skeleton kartu dan detail.
- Error: "Data kelas gagal dimuat. Coba lagi." dengan CTA ulang.

### 6.6 Animasi dan feedback

- Hover kartu 0.15 s Quad Out.
- Detail crossfade 0.18 s.
- Ring terpilih tumbuh 0.25 s.
- Tidak ada carousel otomatis di mobile.

Reduced motion: tanpa lift, hanya crossfade.

### 6.7 Accessibility

- Setiap kelas dibedakan oleh ikon bentuk dan huruf, bukan warna. Alasan: palet tidak punya lima warna kelas yang aman.
- Kartu interaktif minimal 44 px.
- Teks minimum 12 px.
- Fokus gamepad terlihat.
- Teks EN terpanjang diuji di kartu 96 px.

### 6.8 Acceptance criteria

Lulus bila:
- Lima kelas terbaca tanpa scroll di desktop.
- Skill dan cooldown terbaca sebelum match.
- Kelas yang diambil pemain lain tidak membocorkan role atau identitas Neighbor.
- Tidak ada indikator "kelas kembar" yang bisa menjadi oracle.
- Nama pemain tidak muncul di kartu terkunci.
- Gamepad bisa memilih dan kembali tanpa mouse.
- Teks ID dan EN tidak overflow di kartu mobile.

---

## 7. ReadyGate dan Countdown: Ready dan Countdown

### 7.1 Tujuan dan emosi

Tujuan: komitmen kelompok dan napas terakhir sebelum pintu terbuka. Emosi: tegang, kompak, sedikit takut. Bukan layar menunggu pasif.

POV pemain: pemain yang sudah siap dan menunggu orang lain, atau pemain yang ingin membatalkan karena ada yang disconnect.

### 7.2 Hierarki visual

- Utama: angka countdown besar atau status "Menunggu pemain".
- Sekunder: roster snapshot, status siap.
- Tersier: tips mekanik dan tombol batal.

Aturan CTA: di countdown tidak ada CTA amber. Satu-satunya aksi adalah "Batal Siap", jadi tombol outline Paper. Amber hanya untuk aksi membangun, bukan membatalkan.

### 7.3 Layout dan komposisi

Desktop:
- Ring countdown 180 px di tengah.
- Angka 72 px.
- Roster kolom kiri 220 px.
- Tips bawah tengah, maksimal 46 karakter per baris, dua baris.
- "Batal Siap" kiri bawah.

Tablet:
- Ring 148 px, roster kanan.

Mobile landscape:
- Ring 112 px, roster kanan scroll, tips satu baris.

Mobile portrait:
- Angka atas 48 px, ring 128 px.
- Roster chip horizontal.
- Tips dua baris.
- Batal di bawah, 44 px.

Landscape pendek:
- Angka kiri 96 px, roster kanan, tips bawah satu baris.

Gamepad:
- Fokus hanya ke "Batal Siap". Tidak ada kontrol lain yang bisa mengubah countdown.

### 7.4 Konten dan copy

| Elemen | ID | EN | Batas |
| --- | --- | --- | --- |
| Menunggu | Menunggu pemain | Waiting for players | 1 baris |
| Semua siap | Semua siap | All ready | 1 baris |
| Hitungan | 3, 2, 1 | sama | 1 karakter |
| Batal | Batal Siap | Unready | 2 kata |
| Batal karena keluar | Pemain keluar, countdown dibatalkan | Player left, countdown canceled | 1 baris |
| Tips | Kunci merah cocok dengan lock merah. | Red keys match red locks. | 2 baris |

Tips dipilih kontekstual, satu tips per countdown. Tidak ada carousel. Alasan: carousel menambah gerak dan beban baca saat ketegangan naik.

### 7.5 State interaksi

- Waiting: angka kosong, ring 0 persen, teks "Menunggu pemain".
- Ready: ring mengisi, angka muncul.
- Cancel: ring mundur 0.2 s, kembali ke waiting, satu notify sebab.
- Disconnect: roster slot mengecil, countdown batal.
- Loading: roster skeleton, tombol batal disabled.
- Error: "Countdown gagal dimulai. Kembali ke lobby." satu baris.

### 7.6 Animasi dan feedback

- Ring mengisi linear per detik, 1 s per langkah.
- Angka muncul skala 1.15 ke 1, 0.25 s Quad Out.
- Roster slot keluar mengecil 0.2 s.
- Audio diredam 0.3 s saat countdown mulai.
- Tips statis, fade 0.2 s saat berganti countdown.

Reduced motion: tanpa skala angka, hanya opacity.

### 7.7 Accessibility

- Angka countdown besar dan kontras tinggi.
- Status siap memakai teks dan centang.
- Tidak ada flash cepat.
- Subtitle cue countdown opsional, tidak wajib.
- Teks tips minimal 12 px.
- Tombol batal 44 px.

### 7.8 Acceptance criteria

Lulus bila:
- Countdown batal saat peserta unready, kembali menu, atau disconnect.
- Pemain yang join di tengah countdown menjadi spectator atau QueueSpectator, bukan masuk roster.
- Roster memakai snapshot, bukan daftar yang berubah diam diam.
- Tips maksimal dua baris dan tidak bergerak sendiri.
- Tidak ada CTA amber di layar countdown.
- Angka countdown terbaca di 320 px lebar.

---

## 8. RoleReveal: Role Reveal

### 8.1 Tujuan dan emosi

Tujuan: memberi identitas privat dan tiga baris objective tanpa menghentikan permainan. Emosi: dingin di perut, "oh". Neighbor harus merasakan ketegangan yang sama, bukan kartu yang berbeda mencolok.

POV pemain: satu pemain melihat layarnya sendiri. Tidak ada pemain lain yang boleh melihat kartu ini.

### 8.2 Hierarki visual

- Utama: nama role besar.
- Sekunder: simbol role dan tiga baris objective.
- Tersier: petunjuk halus "Kamu bisa bergerak".

Tidak ada CTA. Ini layar transisi otomatis. Menambahkan tombol "Mengerti" akan memblokir pemain yang ingin langsung bergerak.

### 8.3 Layout dan komposisi

- Kartu di sepertiga atas layar, bukan tengah, agar sightline ke dunia tidak tertutup.
- Desktop: lebar 380 px, tinggi maksimal 200 px.
- Mobile: 88 persen lebar, tinggi maksimal 30 persen layar.
- Portrait: kartu 18 persen dari atas, tiga baris objective.
- Landscape pendek: kartu 60 persen lebar di kiri, dunia tetap terlihat di kanan.

Kartu Kid dan Neighbor memakai kerangka, ukuran, durasi, dan posisi yang identik. Hanya isi teks dan simbol yang berbeda.

### 8.4 Konten dan copy

| Role | Baris | ID | EN | Batas |
| --- | --- | --- | --- | --- |
| Kid | Judul | KID | KID | 3 karakter |
| Kid | Objective 1 | Cari kunci berwarna. | Find colored keys. | 38 karakter |
| Kid | Objective 2 | Buka pintu basement. | Open the basement. | 38 karakter |
| Kid | Objective 3 | Cari siapa yang menyamar. | Find who is faking. | 38 karakter |
| Neighbor | Judul | NEIGHBOR | NEIGHBOR | 8 karakter |
| Neighbor | Objective 1 | Menyamar sebagai Kid. | Blend in as a Kid. | 38 karakter |
| Neighbor | Objective 2 | Sabotase kunci pelan pelan. | Sabotage keys slowly. | 38 karakter |
| Neighbor | Objective 3 | Transform saat siap. | Transform when ready. | 38 karakter |

Maksimal tiga baris. Tidak ada paragraf.

### 8.5 State interaksi

Tidak interaktif. Tidak ada hover, focus, pressed, disabled, loading, atau error. Satu satunya variasi adalah role yang berbeda.

Alasan: menambah interaksi di layar 4.5 detik hanya menambah beban.

### 8.6 Animasi dan feedback

- Kartu masuk dari atas 0.3 s Quad Out.
- Tahan 2.4 s.
- Fade keluar 0.5 s Quad In.
- Total sama untuk Kid dan Neighbor, sekitar 4.5 s termasuk jeda.

Cue audio transform atau reveal harus sama panjang untuk kedua role agar durasi tidak menjadi tell.

Reduced motion: crossfade 0.15 s, total durasi tetap sama.

### 8.7 Accessibility

- Nama role adalah teks, bukan warna.
- Objective minimal 16 px di desktop, 14 px di mobile.
- Kontras Paper di Night indigo.
- Subtitle cue reveal tersedia.
- Tidak ada flash keras.

### 8.8 Acceptance criteria

Lulus bila:
- Hanya pemilik layar yang melihat role.
- Durasi dan ukuran kartu Kid dan Neighbor identik.
- Objective maksimal tiga baris.
- Pemain bisa bergerak lambat saat kartu tampil.
- Sprint dan jangkauan kunci dikunci sampai Playing.
- Kartu tidak menutup tengah layar.
- Teks EN terpanjang tidak overflow.

---

## 9. Playing: Playing HUD

### 9.1 Tujuan dan emosi

Tujuan: pemain membaca dunia dulu, HUD kedua. Emosi: waspada, sempit, "aku dengar sesuatu". HUD tidak boleh terasa dashboard.

POV pemain: Kid yang mencari kunci, Neighbor yang menyamar, Monster yang mengejar, Kid yang held, captured, hidden, atau spectator. Semua memakai aturan yang sama: hanya informasi yang sah untuk state itu.

### 9.2 Hierarki visual

| Prioritas | Elemen | Alasan |
| --- | --- | --- |
| P0 | Prompt kontekstual, feedback ability, danger feedback | Aksi dan bahaya butuh reaksi detik ini |
| P1 | Timer, lock dot, objective saat berubah | Tujuan ronde dan batas waktu |
| P2 | Inventory, stamina, cooldown | Sumber daya, bukan bacaan terus menerus |
| P3 | Role chip, feed, notify, pause | Konteks dan kontrol, bukan pusat pandang |

Aturan: objective capsule hanya penuh saat berubah, lalu mengecil menjadi satu baris. Tidak ada objective permanen.

### 9.3 Layout dan komposisi

Desktop:
- Timer atas tengah, 12 px dari safe inset atas, tinggi teks 28 sampai 36 px.
- Enam lock dot tepat di bawah timer, tinggi 14 px.
- Objective capsule di bawah lock dot, lebar 34 sampai 36 persen viewport, maksimal dua baris.
- Role chip kiri atas, 24 px tinggi.
- Pause kanan atas, 52 x 52 px.
- Inventory kiri bawah, empat slot total 232 px compact atau 264 px desktop.
- Ability kanan bawah, 64 x 64 px.
- Prompt tengah bawah, di atas inventory dan ability.
- Notify satu baris di atas prompt.
- Feed kanan tengah, maksimal tiga item.

Mobile landscape:
- Timer atas tengah 24 px.
- Lock dot 12 px.
- Objective satu baris, lebar 46 persen.
- Inventory di atas joystick kiri, dua kali dua slot bila sempit.
- Ability di atas jump kanan.
- Prompt di atas kontrol, tidak menutup joystick atau jump.

Mobile portrait:
- Timer atas tengah.
- Objective satu baris di bawah timer.
- Inventory dua kali dua di atas joystick.
- Ability bulat di kanan bawah.
- Feed disembunyikan, notify tetap satu baris.

Landscape pendek:
- Timer 20 px.
- Lock dot 10 px.
- Feed maksimal satu item.
- Objective hanya muncul saat berubah, lalu hilang.

Gamepad:
- Prompt menampilkan tombol Y, X, atau hold sesuai aksi.
- Fokus pause terlihat.
- Tidak ada crosshair besar, hanya titik halus bila perlu.

### 9.4 Konten dan copy

| Konteks | ID | EN | Batas |
| --- | --- | --- | --- |
| Objective awal Kid | Cari kunci | Find keys | 2 kata |
| Objective bawa kunci | Bawa ke basement | Bring to basement | 3 kata |
| Objective lock | Pasang kunci | Insert key | 2 kata |
| Objective rescue | Tunggu rescue | Wait for rescue | 3 kata |
| Prompt kunci | Pasang [E] | Insert [E] | 2 kata |
| Prompt rescue | Rescue [E] | Rescue [E] | 2 kata |
| Prompt hide | Sembunyi [E] | Hide [E] | 2 kata |
| Prompt keluar | Keluar [E] | Leave [E] | 2 kata |
| Prompt penuh | Tangan penuh | Hands full | 2 kata |
| Prompt butuh kunci | Butuh kunci | Need a key | 3 kata |
| Notify | Kunci merah dipasang | Red key inserted | 60 karakter |
| Feed | Lock merah terbuka | Red lock opened | 40 karakter |

Aturan: prompt menyebut aksi, bukan konsep. "Pasang", bukan "Konfirmasi interaksi kunci".

### 9.5 State interaksi

- Ability default: ikon penuh, label tombol.
- Cooldown: radial gelap, angka detik, label tetap.
- Disabled: ikon redup dan alasan singkat di bawah, misalnya "Butuh kunci".
- Pressed: skala 0.95 dan flash satu frame.
- Loading: tidak berlaku untuk ability. Jangan menampilkan spinner di HUD gameplay.
- Error: hanya notify satu baris, bukan panel.

Prompt:
- Muncul hanya saat valid, line of sight, dan state mengizinkan.
- Precondition gagal tetap memberi alasan jujur, bukan tombol yang diam.

### 9.6 Animasi dan feedback

- Notify masuk 0.18 s Quad Out, tahan 2.5 s, keluar 0.2 s.
- Feed item fade 0.2 s, maksimal tiga.
- Objective berubah dengan pulse 0.2 s, bukan bounce.
- Lock dot terisi dengan skala 0.7 ke 1, 0.25 s.
- Timer berubah Danger red di bawah 60 detik, dengan satu pulse 1.04, bukan kedip terus.
- Stamina bar hanya muncul saat sprint atau tidak penuh, fade 0.2 s.
- Prompt muncul 0.12 s, tidak berkedip.
- Ring channel mengisi linear, teks "Jangan lepas" bila aturan memaksa diam.

Reduced motion: tanpa pulse skala, hanya perubahan warna dan opacity. Reduced flash: transform dan petir dibatasi.

### 9.7 Accessibility

- Kontras teks HUD minimal 4.5:1, kontrol 3:1.
- High contrast: pelat Night indigo 0.85 alpha dan stroke Paper untuk world UI dan HUD.
- Colorblind: kunci memakai simbol dan huruf yang sama di dunia dan HUD. Satu tabel token dipakai bersama, bukan remap terpisah.
- Subtitle cue penting, maksimal dua baris, di atas prompt.
- HUD scale 85, 100, 115 persen, tapi 115 dikunci di viewport sempit bila menutup joystick.
- Touch target 44 px setelah UIScale.
- Reduced motion, reduced flash, shake 0.

### 9.8 Acceptance criteria

Lulus bila:
- Tidak ada minimap, objective permanen, feed ramai, panel tutorial permanen, atau tombol berserakan.
- HUD tidak menutup joystick, jump, ability, inventory di 320 x 568 dan 568 x 320.
- Nameplate mati selama Playing.
- Rekan normal dan Neighbor menyamar tidak punya highlight atau outline.
- Kunci dan lock memakai warna plus simbol yang konsisten.
- Notify tidak pernah tampil dua kali untuk event yang sama.
- Feed maksimal tiga di desktop, satu di landscape pendek, nol di portrait.
- Timer terbaca dan berubah merah di bawah 60 detik.
- Prompt menyebut alasan saat precondition gagal.
- HUD scale 115 tidak menutup kontrol.

### 9.9 Matriks HUD Playing

Legenda: T tampil, K konteks saja, R redup, S sembunyi.

| State | Timer | Lock | Objective | Inventory | Ability | Prompt | Feed | Notify | Pause | Roster |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Playing | T | T | K | T | T | K | T | T | T | S |
| Channeling | T | T | K | S | S | K | S | T | T | S |
| Hidden | T | S | K | S | S | K | S | T | T | S |
| Held | T | S | K | S | S | S | S | T | T | S |
| Captured | T | T | K | S | S | S | S | T | T | S |
| Escaped | S | S | K | S | S | S | S | T | S | S |
| Transforming | T | S | K | S | S | S | S | T | T | S |
| Stunned | T | T | K | S | S | S | S | T | T | S |
| Spectator | S | S | K | S | S | S | S | S | T | T |
| QueueSpectator | S | S | S | S | S | S | S | S | S | S |
| Ended | S | S | S | S | S | S | S | S | S | S |

Catatan per state:
- Channeling: hanya ring progres dan prompt channel yang tersisa. Prompt lain disembunyikan.
- Hidden: layar menggelap, HUD menyusut, hanya prompt keluar dan timer.
- Held: hanya wiggle bila aturan mengizinkan. Tidak ada inventory atau ability.
- Captured: kamera kurungan tetap, objective "Tunggu rescue", tidak ada posisi pemain aktif.
- Escaped: landmark atau director terbatas, bukan free scout. Chat dan ping ke pemain aktif dimatikan.
- Transforming: HUD redup 40 persen, ring transform terlihat, prompt lain disembunyikan.
- Stunned: HUD redup, tanpa input prompt, durasi singkat.
- Spectator: roster dan kontrol kamera, grayscale lokal, tanpa HUD pemain.
- QueueSpectator: satu kartu "Ronde sedang berjalan", tanpa kamera scout.

Dilarang di Playing:
- Minimap.
- Objective permanen.
- Feed ramai atau feed yang mengulang notify.
- Panel tutorial permanen.
- Tombol permanen berserakan.
- Health bar.
- Nameplate.
- Daftar pemain lengkap.
- Ping spam.
- Quest tracker.
- Indikator kelas kembar atau role Neighbor.
- Highlight rekan normal.

---

## 10. Ended: Ended dan Rematch

### 10.1 Tujuan dan emosi

Tujuan: menutup ronde dengan jelas, mengungkap Neighbor, dan memberi keputusan berikutnya. Emosi: napas keluar, "oh", lega atau kesal, lalu "lagi".

POV pemain: Kid yang escape, Kid yang tertangkap, Neighbor yang menang atau kalah, dan spectator yang menonton.

### 10.2 Hierarki visual

- Utama: hasil besar "KID MENANG" atau "NEIGHBOR MENANG".
- Sekunder: pengungkapan Neighbor dan tiga statistik singkat.
- Tersier: Rematch, Lobby, Menu.

Aturan: hanya Rematch yang amber. Lobby dan Menu adalah teks. Alasan: tiga tombol besar bersaing membuat pemain tidak tahu harus menekan apa.

### 10.3 Layout dan komposisi

Desktop:
- Tableau dunia di belakang, sedikit blur dan gelap.
- Hasil di tengah atas, 40 px.
- Panel bawah tengah lebar 720 px.
- Neighbor reveal dan statistik di panel.
- Rematch kanan bawah panel, Lobby dan Menu teks di kiri.

Mobile portrait:
- Hasil atas 28 px.
- Sheet bawah 55 persen, statistik dua baris, Rematch lebar penuh, Lobby dan Menu satu baris di bawah.

Landscape pendek:
- Dua kolom: hasil dan reveal kiri, statistik dan tombol kanan.

Gamepad:
- Fokus awal ke Rematch.
- B memilih Lobby hanya setelah konfirmasi dua langkah? Tidak, B tidak melakukan apa pun. Menu butuh konfirmasi.

### 10.4 Konten dan copy

| Elemen | ID | EN | Batas |
| --- | --- | --- | --- |
| Hasil Kid | KID MENANG | KIDS WIN | 2 kata |
| Hasil Neighbor | NEIGHBOR MENANG | NEIGHBOR WINS | 2 kata |
| Personal escape | Kamu escape | You escaped | 2 kata |
| Personal captured | Kamu tertangkap | You were caught | 2 kata |
| Reveal | Neighbor: nama | Neighbor: name | 1 baris, 32 karakter |
| Statistik | 3 escape, 2 tertangkap, 1 rescue | 3 escaped, 2 caught, 1 rescue | 1 baris |
| CTA | Rematch | Rematch | 1 kata |
| Sekunder | Lobby | Lobby | 1 kata |
| Sekunder | Menu | Menu | 1 kata |
| Vote | 3/5 siap | 3/5 ready | 7 karakter |

### 10.5 State interaksi

- Rematch default: amber.
- Rematch pressed: skala 0.97.
- Rematch setelah vote: disabled "Menunggu 2", bukan tombol hilang.
- Lobby dan Menu: teks Paper, hover underline.
- Loading: vote mengirim, spinner kecil di CTA.
- Error: "Rematch gagal. Kembali ke lobby?" dengan aksi jelas.

### 10.6 Animasi dan feedback

- Hasil muncul skala 1.3 ke 1, 0.35 s Back Out.
- Neighbor reveal stagger 0.15 s per baris.
- Statistik count up 0.4 s.
- Panel masuk 0.25 s Quad Out.
- Tidak ada auto close paksa sebelum 8 s.

Reduced motion: tanpa skala dan count up, hanya fade.

### 10.7 Accessibility

- Hasil dibedakan oleh teks, bukan warna.
- Neighbor reveal terbaca, bukan hanya ikon.
- Waktu baca cukup, tombol tidak bergerak saat ditekan.
- Fokus gamepad terlihat.
- Kontras Paper di panel indigo.

### 10.8 Acceptance criteria

Lulus bila:
- Neighbor selalu terungkap di Ended.
- Hasil menang dan kalah terbaca dalam 1 detik.
- Hanya satu CTA amber.
- Rematch memakai denominator peserta end screen.
- Pemain tidak dipaksa keluar sebelum membaca hasil.
- Vote rematch menampilkan status jelas.
- Teks ID dan EN tidak overflow di panel 320 px.

---

## 11. Accessibility lintas layar

- Kontras teks 4.5:1, kontrol 3:1.
- Minimum teks efektif 12 px, dengan `UITextSizeConstraint`.
- Semua warna penting ditemani simbol, huruf, atau bentuk.
- Colorblind adalah remap palet nyata, bukan simulasi. Satu tabel token dipakai dunia dan HUD.
- High contrast menambah pelat dan stroke, bukan mengganti makna warna.
- Reduced motion mematikan drift kamera, pulse skala, dan count up. Fade pendek tetap.
- Reduced flash membatasi petir, transform, stun, dan kedip lampu.
- Shake 0 mematikan dorongan kamera.
- Subtitle cue prioritas, maksimal dua baris, ditempatkan di atas prompt.
- HUD scale 85, 100, 115, dengan clamp viewport.
- Fokus gamepad selalu terlihat dan tidak direset paket State.
- Mobile memakai safe inset, joystick area tidak pernah tertutup.
- Teks ID dan EN terpanjang diuji di setiap layar.

---

## 12. Batas jujur dokumen

- Semua layout, ukuran, dan durasi adalah arah desain, bukan hasil render.
- FOV dan zoom kamera berasal dari `visual-prd.md` dan brief, masih hipotesis.
- Belum ada screenshot Studio untuk flow ini.
- Nama tampilan kelas ID masih usulan.
- Jumlah tips, statistik, dan setting yang ditampilkan menunggu mekanik final.
- Status dokumen: Menunggu audit ulang dan menunggu Studio playtest.

---

## 13. Kritik anti-slop

Kritik ini menilai rancangan sendiri di dokumen ini dan PRD visual yang sudah ada. Tiap temuan punya masalah, bukti atau alasan, dan perbaikan.

### K1. Objective capsule 34 sampai 36 persen viewport masih banner permanen

- Masalah: angka lebar besar terlihat seperti objective permanen yang dilarang, hanya namanya diganti capsule.
- Bukti atau alasan: `visual-prd.md` bagian 5 menetapkan objective capsule 34 sampai 36 persen, sementara brief 8.6 melarang objective permanen. Dua aturan ini bertabrakan di POV pemain.
- Perbaikan: capsule penuh hanya 4 s setelah berubah, lalu mengecil menjadi ikon plus satu baris 22 persen. Maksimal dua perubahan per 10 s.

### K2. Lobby menumpuk roster, kartu kelas, dan setting dalam satu layar

- Masalah: tiga sistem informasi bersaing di layar yang seharusnya terasa teras rumah.
- Bukti atau alasan: brief 8.2 meminta slot peserta, kartu kelas, dan panel setting. `visual-prd.md` bagian 5 mengulang daftar itu. v0.7 ditolak karena panel bertumpuk.
- Perbaikan: roster jadi chip di bar bawah, kelas dibuka dari chip sendiri, setting hanya satu panel. Hanya satu panel tambahan terbuka pada satu waktu.

### K3. Rentang timer 104 sampai 190 px adalah presisi palsu

- Masalah: rentang terlalu lebar dan bisa memakan sepertiga tinggi di 800 x 360.
- Bukti atau alasan: brief 15.3 memberi angka itu tanpa kondisi viewport. Di landscape pendek, 190 px terlalu besar.
- Perbaikan: timer dihitung dari `min(viewportWidth, viewportHeight)`, misalnya 3 sampai 5 persen, dengan tiga breakpoint teruji. Angka final menunggu Studio.

### K4. Portrait hanya diberi FOV, tidak diberi layout

- Masalah: kamera portrait sudah diatur, tetapi HUD, inventory, prompt, dan joystick belum punya aturan portrait.
- Bukti atau alasan: `visual-prd.md` bagian 4 menyebut portrait 76 untuk Kid, lalu berhenti. Brief 17.5 meminta HP portrait diuji.
- Perbaikan: layout portrait khusus di dokumen ini, inventory dua kali dua, feed nol, prompt di atas kontrol, bottom sheet untuk panel. Wajib geometry audit.

### K5. Enam lock dot berwarna lebih dulu melanggar aturan warna plus simbol

- Masalah: dot kecil berwarna mudah dibaca sebagai warna saja, terutama di layar HP.
- Bukti atau alasan: aturan palet sendiri menyatakan warna selalu ditemani simbol. Dot 10 px sulit memuat simbol.
- Perbaikan: bentuk diamond untuk status, simbol kunci di dalam dot, warna hanya ring luar. Ukuran minimum 12 px.

### K6. Feed dan notify masih bisa menampilkan event yang sama

- Masalah: dua permukaan untuk satu event adalah bug v0.7 yang bisa kembali lewat desain.
- Bukti atau alasan: `loop/LESSONS.md` mencatat banner dan feed yang sama adalah bug.
- Perbaikan: satu event bus, satu kunci dedupe. Feed hanya event dunia, notify hanya event personal. Event yang sama tidak boleh masuk keduanya.

### K7. Kartu kelas berubah menjadi menu RPG di dalam lobby

- Masalah: level, XP, talent, skill, cooldown di kartu membuat pemain berhenti bermain untuk membaca.
- Bukti atau alasan: brief 6.4 menyebut detail kelas berisi level, XP, talents, skills, cooldown. Match lobby bukan tempat progresi.
- Perbaikan: kartu hanya tiga fakta, yaitu peran, skill, cooldown. Level dan XP pindah ke profil di menu. Detail penuh opsional lewat X.

### K8. Tips carousel saat countdown menambah gerak dan beban baca

- Masalah: pemain harus membaca sambil angka berjalan dan audio diredam.
- Bukti atau alasan: brief 6.4 menyebut tips carousel di loading. Countdown hanya 3 detik.
- Perbaikan: satu tips kontekstual, statis, maksimal dua baris. Carousel hanya di layar loading yang tidak menghalangi aksi.

### K9. Tiga CTA di Ended bersaing

- Masalah: Rematch, Lobby, dan Menu bisa terlihat sama besar di POV pemain.
- Bukti atau alasan: brief 8.7 meminta ketiganya, aturan satu CTA tetap berlaku.
- Perbaikan: hanya Rematch amber. Lobby dan Menu teks. Urutan fokus gamepad jelas.

### K10. Bot ready bertahap bisa terasa seperti manusia palsu

- Masalah: animasi siap bertahap meniru perilaku manusia dan menipu pemain.
- Bukti atau alasan: brief 8.2 meminta bot ready bertahap, tetapi 11.1 mewajibkan bot publik berlabel BOT.
- Perbaikan: label BOT selalu tampil, tidak ada animasi mengetik, tidak ada nama manusia. Stagger hanya untuk keterbacaan, bukan drama.

### K11. QueueSpectator belum punya UI

- Masalah: pemain yang tidak bisa masuk ronde bisa berakhir di layar kosong.
- Bukti atau alasan: brief 27.1 menyebut gate "Queue spectator tidak membeku tanpa UI".
- Perbaikan: kartu minimal "Ronde sedang berjalan", "Kamu masuk ronde berikutnya", tombol keluar, tanpa kamera scout. Wajib masuk acceptance criteria.

### K12. Klaim paritas HUD Neighbor belum dijaga oleh detail

- Masalah: HUD yang katanya identik bisa berbeda lewat teks objective, warna, atau timing notify.
- Bukti atau alasan: brief 9.7 meminta HUD paritas, tetapi objective Kid dan Neighbor memang berbeda isi.
- Perbaikan: kerangka, ukuran, warna, dan timing sama. Hanya teks privat yang berbeda. Durasi RoleReveal juga sama. Diuji dengan membandingkan dua rekaman layar.

### K13. HUD scale 115 persen bisa melanggar touch target dan menutup kontrol

- Masalah: skala besar di 320 px membuat inventory 264 px dan tombol 44 px bertabrakan.
- Bukti atau alasan: brief 15.3 memberi skala sampai 115 dan touch target 44 px. Dua batasan ini bisa konflik.
- Perbaikan: clamp skala berdasarkan viewport. 115 hanya aktif di lebar 768 px ke atas. Di bawah itu, 100 atau 85.

### K14. Remap colorblind bisa memutus kecocokan kunci dunia dan HUD

- Masalah: jika HUD dan dunia memakai remap berbeda, pemain colorblind melihat kunci yang tidak cocok dengan lock.
- Bukti atau alasan: brief 20.1 meminta remap palet nyata, sementara kunci ada di dua tempat.
- Perbaikan: satu modul token kunci dipakai dunia, HUD, dan label. Simbol dan huruf menjadi identitas utama, warna hanya pendukung.

### K15. Setting lobby berisiko menampilkan fitur yang belum ada

- Masalah: panel setting yang penuh toggle terlihat meyakinkan walaupun server belum menegakkan semuanya.
- Bukti atau alasan: brief 8.2 sendiri memperingatkan jangan menampilkan barricade bila mekaniknya belum ada.
- Perbaikan: hanya setting yang ditegakkan server yang tampil. Yang belum ada disembunyikan, bukan diberi label "segera".

### K16. RoleReveal di tengah layar bertabrakan dengan klaim non-blocking

- Masalah: kartu besar di tengah menutup sightline pertama rumah, padahal pemain sudah bisa bergerak.
- Bukti atau alasan: brief 8.5 meminta non-blocking, `visual-prd.md` tidak menentukan posisi.
- Perbaikan: kartu di sepertiga atas, tinggi maksimal 30 persen, durasi 4.5 s, tanpa tombol. Sudah diterapkan di dokumen ini.

---

Jumlah temuan: 16. Prioritas perbaikan sebelum implementasi: K1, K2, K6, K11, K13.

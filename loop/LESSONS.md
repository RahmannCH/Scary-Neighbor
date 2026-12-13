# Lessons

Pelajaran yang bisa dipakai ulang. Dedupe tiap putaran. Buang yang basi.

- Test lokal hijau bukan bukti enak dimainkan. v0.7 diserahkan dengan banyak test hijau tetapi ditolak saat playtest Studio.
- Bot tidak boleh mencuri keputusan manusia untuk memulai ronde. Gate Ready manusia wajib.
- Notifikasi harus dedupe, antre, dan berprioritas. Banner dan feed yang menampilkan event sama adalah bug.
- HUD harus dikendalikan visibility matrix per state, bukan ditumpuk permanen.
- Watchdog yang terlalu agresif memindahkan objek berulang dan memicu broadcast palsu. Beri cooldown.
- Kamera dan siluet bisa membocorkan informasi sebanyak payload. Audit POV setara audit remote.
- Player spectator dan captured bisa ghosting lewat chat atau ping. Guard fail-closed.
- Warna kunci tidak boleh berkorelasi dengan lantai atau ruangan. Itu oracle tersembunyi.
- Decor LOD yang salah bisa menjadi rintangan tak terlihat atau menyembunyikan part collide.
- Skill terinstall, PRD panjang, dan ZIP jadi bukan bukti kemajuan fitur.
- Satu brief per delegasi, self-contained, satu owner per file, integrasi serial.
- Kritik anti-slop sebelum Plan Lock menemukan tabrakan aturan yang tidak terlihat saat outline (capsule vs larangan objective permanen, feed vs notify).
- Nama state harus satu kanonik untuk server, client, HUD, dan test. Alias nama cepat berubah jadi dua sumber kebenaran.
- Angka UI dalam px tanpa kondisi viewport adalah presisi palsu. Hitung dari min(viewportWidth, viewportHeight) lalu clamp.
- Timer client dari snapshot `endsAt` membeku bila client hanya render saat remote datang. Client perlu tick lokal khusus state bertimer (Countdown), bukan berharap broadcast baru.
- Fallback teks role seperti "Kid" saat payload privat belum tiba mengklaim role palsu. Tampilkan "menunggu" agar tidak menyesatkan POV.
- Intent global (tutup kartu kelas, dst) harus dibatasi pemilik aksi, bukan pemain mana pun. Tanpa batas pemilik, satu pemain bisa griefing layar semua orang.
- `luau-analyze` CLI tidak mengenal tipe Roblox (Vector3, Color3). Tambah ke `.luaurc` globals mengurangi noise, tapi "unknown type" tersisa adalah batas tool, bukan bukti kode salah. Verifikasi tipe tetap dari Rojo build plus playtest.
- State machine murni tanpa driver server adalah ronde yang tidak pernah jalan. Setiap transisi berbasis waktu wajib punya pemanggil nyata di server dan test.
- Softlock sembunyi di state pengecualian: Ended saat end screen kosong, ReadyGate dan ClassSelect saat manusia terakhir keluar sementara bot tetap ada, RoleReveal saat semua manusia keluar. Uji kasus roster kosong secara eksplisit.
- Urutan join tidak boleh menentukan role. Neighbor acak dengan seed server yang tidak pernah dikirim, dan manusia selalu didahulukan dibanding bot.
- EventBus dedupe harus membebaskan key setelah drain, dan unsubscribe harus mencari berdasarkan referensi, bukan index. Index bergeser diam-diam saat subscriber sebelumnya dilepas.
- Guard payload berbasis nama field saja tidak cukup. Nilai role bisa lolos lewat field netral. Validasi bentuk dan nilai tetap agenda audit berikutnya.
- Server restart di tengah sesi bisa memotong delegasi subagent. Verifikasi hasil dari git log dan file, bukan dari ingatan sesi.
- Tick label tanpa rebuild tombol: countdown dan timer sejenis cukup tulis `body.Text` dari snapshot, jangan panggil render penuh yang Destroy tombol tiap detik. Tap hilang tepat saat tombol mati adalah bug nyata.
- Matikan instance tombol klik (`Active = false`) sebelum fire intent. Render berikutnya bangun instance baru yang aktif, jadi kunci lepas otomatis tanpa timer dan tanpa status macet lintas render.
- Audit statis wajib label dugaan dan pisah patch disk belum commit dari kerja round. Angka koordinat dan hitungan UDim bukan bukti render. Patch sesi sebelum yang belum commit jangan diklaim sebagai hasil round berjalan.
- State global yang dibuka satu pemain tidak boleh kunci gate orang lain. ClassSelect harus tampilan per pemain di atas Lobby, pilihan kelas hanya OwnSelection privat dan tidak pernah masuk payload publik. Lapisan view per pemain pisah dari RoundState publik.
- Beda kecil kamera Kid lawan Neighbor menyamar adalah oracle. Zoom 16 lawan 17, FOV beda, animasi beda, semua harus sama persis. Paritas HUD dan kamera wajib assert di test, bukan niat.
- HUD matrix V tidak berarti boleh dibangun sekarang. Pisah Fase A data nyata lawan Fase B butuh payload server dulu, per kelompok satu putaran kecil dengan bukti Studio terpisah. Slot HUD palsu dari data kosong adalah gameplay palsu.
- Baseline test dan build round harus direproduksi mandiri orchestrator dengan perintah nyata, bukan percaya klaim dokumen round sebelum. Putaran 6: luau di path aftman luau-full, bukan PATH, 39 passed dan Rojo 49844 byte terverifikasi ulang.
- Fallback random yang dibuat ulang tiap ronde selalu deterministik pick pertama. Bila fallback ada, counter dan generator wajib persisten per mesin di `new()`, bukan dibuat ulang per ronde.
- Broadcast reject tanpa retry flag membuat desync permanen, bukan sampai tick berikut. Flag dirty plus retry tiap tick sampai sukses, hormati return di semua jalur.
- Commit sesi lain di tengah putaran bisa masuk diam-diam. Verifikasi HEAD plus diff sebelum klaim diff putaran. Probe QA jangan sampai commit.
- Allowlist bentuk kunci belum menutup domain nilai. Cek range, enum, dan tipe nilai juga, bukan hanya nama field.

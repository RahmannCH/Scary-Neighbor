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

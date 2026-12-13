# Pertanyaan untuk Owner

Format tiap item: konteks, bukti, opsi A/B/C dengan dampak, rekomendasi, apa yang terjadi bila dibiarkan.

Belum ada pertanyaan blocker. Orchestrator melanjutkan area yang tidak terblokir.

## Antrean (bukan blocker, perlu keputusan sebelum publish)

1. DataStore diaktifkan penuh, tetap mati, atau rollout bertahap?
2. Audio diupload dan dimoderasi, atau ronde senyap tanpa janji?
3. Report internal: dimatikan, dibangun inbox operasional, atau diterima sebagai catatan server dengan disclosure?
4. Icon dan thumbnail: placeholder diterima atau screenshot gameplay asli?
5. Nama "Scary Neighbor" dan kemiripan visual: verifikasi Creator Dashboard dan risiko merek sebelum publik.
6. Diputuskan tercatat tapi belum final (dari Plan Lock flow): durasi Countdown/RoleReveal/rematch/end screen, disconnect saat Held atau Captured, rejoin ronde yang sama, threshold rematch dan ready reset, host di public server, AFK saat Playing, Neighbor disconnect di tengah ronde, ready dipertahankan atau direset setelah countdown batal, denominator solo atau dua manusia dengan bot, FOV kamera Held dan MainMenu, voice chat dan chat eksternal.
   Rekomendasi: default aman sudah tertulis di `docs/design/flow-state-machine.md` bagian 7 dan 10. Bila Owner tidak memutuskan sebelum publish, pakai default itu dan nyatakan di disclosure.
   Bila dibiarkan: implementasi memakai default, bukan keputusan Owner.

## Round 5, antrean Owner bukan blocker loop

7. MAN-R5-01 Screenshot Studio Owner per state plus POV ponsel dan desktop.
   Konteks: audit POV round 5 selesai statis dari kode di `docs/design/audit-client-pov-round5.md` dan `docs/design/audit-map-pov-round5.md`. HUD panel tengah semua state (QA-01), kamera per state absen (QA-02), mobile tombol piksel tetap dugaan terpotong (QA-11), map basement tertutup tanpa tangga, roof slab rata, interior gelap 2 PointLight, semua Part SmoothPlastic. Semua label dugaan sampai pandang nyata ada.
   Opsi A: Owner buka `ScaryNeighbor.rbxlx` 49844 byte di Studio, Play, kirim screenshot spawn, teras, dalam foyer dan living, orbit lobby, tiap state (MainMenu, Lobby, ClassSelect, ReadyGate, Countdown, RoleReveal, Playing, Ended), dan POV ponsel portrait, landscape pendek, desktop. Dampak: separuh temuan dugaan naik jadi bukti atau gugur, polish map dan HUD bisa presisi.
   Opsi B: lewati screenshot sekarang, audit tetap dugaan, loop lanjut PLAN tanpa bukti pandang. Dampak: risiko poles buta dan ulang salah v0.7, angka kamera dan layout tetap hipotesis.
   Rekomendasi: opsi A.
   Bila dibiarkan: tidak ada blocker loop teks dan kode, tetapi jangan klaim visual bagus atau HUD final. Putaran berikut tetap PLAN, bukan polish map buta.

8. ClassSelect per pemain vs global (QA-06), keputusan Owner sebelum HUD penuh.
   Konteks: state ClassSelect global satu server. Patch disk sesi sebelum batasi tutup kartu hanya opener. Non-opener ikut lihat layar kartu, tombol tutup ditolak server, tidak ada tombol Ready atau keluar yang sah dari layar itu. Pilih kelas juga masih mati, kartu teks statis tanpa intent pilih.
   Opsi A: ClassSelect jadi tampilan per pemain (bukan state ronde global). Pemain lain tetap Lobby, bisa Ready. Butuh perubahan server, payload, dan client. Dampak: jebakan hilang, alur mirip PRD R2 dan R3 dengan pilihan privat.
   Opsi B: pertahankan global sadar risiko. Semua pemain lihat kartu yang sama, hanya opener tutup. Dampak: murah sekarang, griefing tertukar jebakan non-opener, jangan klaim nyaman.
   Opsi C: izinkan siapa pun tutup kartu. Dampak: griefing layar semua orang kembali, tidak direkomendasikan.
   Rekomendasi: opsi A, putuskan di PLAN round 6 sebelum HUD penuh dikerjakan.
   Bila dibiarkan: keadaan sekarang diakui sebagai cacat sadar. Jangan naikkan status UI atau flow sebagai final.

## Blocker sementara

- Image generation gagal: cx/gpt-image 403 Forbidden, gemini image 429 Too Many Requests. Concept image C1-C4 tertunda sampai akun provider 9Router tersedia lagi. Loop tetap jalan untuk PRD, spec, dan kode.

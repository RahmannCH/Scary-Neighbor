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

## Blocker sementara

- Image generation gagal: cx/gpt-image 403 Forbidden, gemini image 429 Too Many Requests. Concept image C1-C4 tertunda sampai akun provider 9Router tersedia lagi. Loop tetap jalan untuk PRD, spec, dan kode.

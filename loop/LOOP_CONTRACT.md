# Loop Contract

Kontrak satu putaran. Dipakai orchestrator, driver, dan subagent.

## Invokasi

- Interaktif: `/loop [instruksi]`.
- Driver: `scripts/run-loop.ps1`. Tiap putaran = proses `opencode run --agent sn-orchestrator` baru yang membaca state files sebagai memory. Konteks tidak menumpuk antar putaran.

## Dua gerakan

```
A. PLANNER                         B. BUILDER
baca state                          (hanya setelah Plan Lock)
pilih target area                   implement
delegasi riset/desain/gameplay      test lokal
outline, diagram, PRD, kritik       audit POV + security (sn-qa)
gate: Plan Lock                    perbaiki celah aman
                                    catat blocker ke MAN_QUESTIONS
TUTUP: matrix, state, decisions, lessons, round log
```

Bila Plan Lock belum tercapai: tutup sebagai PLAN round, jangan tulis kode.

## Tangga kematangan per area

1 Outline, 2 Diagram, 3 PRD dan acceptance criteria, 4 Kritik anti-slop, 5 Plan Lock, 6 Implement, 7 Test, 8 Audit POV, 9 Polish.

## Status resmi

Fondasi masuk, Sedang dimaksimalkan, Menunggu audit ulang, Menunggu Studio playtest, Blocker upload/moderasi. Kata "selesai" hanya untuk tugas administratif terbukti.

## Konflik referensi

1. Keputusan Owner terbaru menang.
2. Untuk desain game: brief Hermes menang.
3. Untuk proses dan pipeline: BRIEF lokal menang.
4. Konflik yang tidak bisa diputuskan otomatis: catat di `MAN_QUESTIONS.md`, lanjut area lain yang tidak terblokir.

## Berhenti

Driver berhenti bila salah satu:
- jumlah putaran tercapai,
- jam berhenti tercapai,
- file `loop/STOP` ada,
- `STATE.md` berisi baris `BLOCKER: MAN` di awal.

Buat `loop/STOP` untuk berhenti setelah putaran aktif selesai.

## Git

- Driver commit tiap putaran: `loop: round NNN - <ringkas>`.
- Push bila `-Push` aktif (default) ke `origin main`.
- Jangan commit `private/`, rahasia, API key, atau data pribadi. Repo publik.

## Larangan

- Menyatakan fitur game selesai.
- Klaim tanpa file, perintah, atau output nyata.
- Asset ID karangan.
- Menyalin aset, teks, musik, model, atau kode game referensi.
- Menjalankan installer, hook, daemon, proxy, atau binary pihak ketiga tanpa persetujuan.

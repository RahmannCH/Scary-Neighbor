# Decisions

Format: tanggal, konteks, opsi, pilihan, alasan, dampak, pemutus.

## 2026-12-13 - Acuan desain

Konteks: BRIEF.md lokal (mulai dari nol) konflik dengan brief Hermes (desain lengkap).
Pilihan: brief Hermes jadi acuan desain, pipeline fase lokal jadi proses.
Alasan: brief Hermes paling lengkap dan sudah memuat keputusan Owner sebelumnya.
Dampak: `private/HERMES_FULL_BRIEF.md` dibaca loop. Pipeline lokal dipakai untuk urutan fase.
Pemutus: Owner (via percakapan) lalu orchestrator menetapkan detail.

## 2026-12-13 - Repo publik dan sanitasi

Konteks: `RahmannCH/Scary-Neighbor` PUBLIC dan kosong.
Pilihan: sanitasi. Brief asli dan konteks pribadi masuk `private/` yang gitignored.
Alasan: melindungi privasi Owner.
Dampak: dokumen publik memakai sapaan netral "Owner".
Pemutus: Owner.

## 2026-12-13 - Loop berhenti

Pilihan: berhenti saat jumlah putaran ATAU jam ATAU sentinel `loop/STOP` ATAU `BLOCKER: MAN`.
Pemutus: Owner.

## 2026-12-13 - Otonomi driver

Pilihan: `--auto` dibatasi project dir, commit dan push tiap putaran.
Pemutus: Owner.

## 2026-12-13 - Dua gerakan per putaran

Pilihan: tiap putaran Planner lalu Builder dengan gate Plan Lock. Tangga kematangan stage 1 sampai 9.
Alasan: Owner ingin logic bertahap matang dulu sebelum eksekusi kode.
Pemutus: Owner.

## 2026-12-13 - Model agent

Pilihan: semua agent ikut model default session (`9router/Bansos`) sampai Owner mengganti per agent di `opencode.json`.
Alasan: konfigurasi minimal dulu, mudah diubah nanti.
Pemutus: orchestrator (asumsi).

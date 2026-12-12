---
name: sn-loop-protocol
description: Protokol loop dua gerakan Scary Neighbor (planner lalu builder, tangga kematangan stage 1 sampai 9, status resmi, format round log). Gunakan saat menjalankan atau merancang satu putaran loop.
---

# Loop Protocol

Satu putaran = Planner lalu Builder dengan gate Plan Lock.

## Tangga kematangan per area

1 Outline: tujuan, batas, risiko.
2 Diagram: state machine, flow, HUD visibility, bot decision, payload.
3 PRD dan acceptance criteria: spesifikasi yang bisa dites.
4 Kritik anti-slop: apakah template, statis, bertumpuk, tidak terbaca dari POV.
5 Plan Lock: plan dianggap matang, kode boleh ditulis.
6 Implement: minimal tetapi cukup.
7 Test: lokal, static, simulation, fuzz, property, geometry, mock, compile, build.
8 Audit POV: tiap role, device, ruangan, state.
9 Polish: detail, sizing, spacing, styling, affordance.

Tidak boleh melompati stage. Satu putaran menaikkan satu area satu atau lebih stage, atau memperbaiki celah yang ditemukan audit.

## Status resmi (hanya ini)

Fondasi masuk, Sedang dimaksimalkan, Menunggu audit ulang, Menunggu Studio playtest, Blocker upload/moderasi.

Kata "selesai" hanya untuk tugas administratif yang terbukti.

## Bukti yang tidak cukup

Static test hijau, simulation, fuzz, mock UI tanpa overlap, concept art, PRD panjang, skill terinstall, video referensi dibedah, ZIP dibuat, Rojo build lulus, Luau compile lulus.

## Format round log

Lihat `loop/ROUND_TEMPLATE.md`. Wajib menyebut: status, bukti, celah tersisa, audit berikutnya, blocker.

## Aturan laporan

Tanpa em dash. Sapaan sesuai konteks (Owner untuk dokumen publik, Man untuk laporan pribadi bila diminta). Pisahkan fakta, inferensi, belum terbukti.

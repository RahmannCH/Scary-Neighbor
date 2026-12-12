---
description: Jalankan satu putaran loop penuh (planner lalu builder) untuk Scary Neighbor.
agent: sn-orchestrator
---

Jalankan satu putaran loop penuh sesuai `loop/LOOP_CONTRACT.md`.

$ARGUMENTS

Langkah:

1. Baca state dan dokumen loop.
2. Tentukan target putaran ini: area dengan celah terbesar, atau instruksi di atas bila ada.
3. Gerakan Planner sampai Plan Lock.
4. Bila plan belum matang, tutup sebagai PLAN round tanpa menulis kode.
5. Bila Plan Lock tercapai, lanjut Builder, test, dan audit POV.
6. Tutup putaran: update status matrix, state, keputusan, lessons, dan tulis round log.

Jangan pernah menyatakan fitur game "selesai". Sebut status resmi dan celah tersisa.

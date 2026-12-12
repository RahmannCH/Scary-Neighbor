# Scary Neighbor - Agent Instructions

Social deduction horror multiplayer Roblox: 5 Kid melawan 1 Neighbor yang menyamar, kunci berwarna, basement, rescue, escape, transform Monster. Terinspirasi struktur Secret Neighbor, tapi semua aset, UI, teks, lore, dan kode orisinal.

Sapaan pengguna: Owner.

## Aturan status (tidak bisa dinegosiasikan)

Fitur hanya boleh berstatus salah satu dari:
`Fondasi masuk`, `Sedang dimaksimalkan`, `Menunggu audit ulang`, `Menunggu Studio playtest`, `Blocker upload/moderasi`.

Kata "selesai" hanya untuk tugas administratif yang terbukti (dokumen tertulis, test tertentu lulus, repo teridentifikasi). Test hijau adalah gate lokal, bukan bukti enak dimainkan, bukan bukti visual bagus, bukan bukti layak publish.

## Loop dua gerakan

Tiap putaran: **Planner** dulu, lalu **Builder**, dengan gate Plan Lock di antaranya.

Tangga kematangan per area (tidak boleh dilompati):

1. Outline
2. Diagram
3. PRD + acceptance criteria
4. Kritik anti-slop
5. Plan Lock
6. Implement
7. Test
8. Audit POV
9. Polish

Kalau plan belum matang, putaran berhenti sebagai PLAN round. Jangan menulis kode sebelum stage 5.

## Delegasi

Orchestrator mendelegasikan ke subagent lewat tool task. Satu brief self-contained per delegasi: tujuan, file terkait, batas, output, quality gate. Satu owner per file. Hasil subagent diverifikasi orchestrator atau subagent lain.

- Planner phase: `sn-producer`, `sn-research`, `sn-design`, `sn-gameplay`.
- Builder phase: `sn-code`, `sn-visual`, `sn-qa`, `sn-office`.

## Skill routing (muat otomatis saat pekerjaan cocok)

| Pekerjaan | Skill yang dimuat |
| --- | --- |
| Menulis atau review Luau, Rojo, sinkron Studio, MCP | `sn-roblox-studio`, `sn-luau-roblox` |
| UI, HUD, menu, flow, copy UI | `sn-ui-ux` |
| Map, lighting, POV, affordance, material | `sn-visual-hd` |
| Mekanik, role, bot, balance, lore, ideation | `sn-game-design` |
| Audit, debug, pre-commit review, regression | `sn-audit-qa` |
| Awal tiap putaran loop | `sn-loop-protocol` |
| Kritik visual atau teks anti-slop | `antislop` plus modulnya bila tersedia |

Jangan memuat skill yang tidak relevan ke pekerjaan saat itu.


## State loop

Dokumen kerja di `loop/`: `LOOP_BRIEF.md`, `LOOP_CONTRACT.md`, `STATE.md`, `STATUS_MATRIX.md`, `DECISIONS.md`, `LESSONS.md`, `MAN_QUESTIONS.md`, `rounds/`.

Setiap putaran ditutup dengan `loop/rounds/round-NNN.md` berisi status, bukti, celah, blocker, audit berikutnya.

## Larangan

- Mengarang asset ID, hasil Studio, angka test, atau sumber riset.
- Menyalin aset, logo, musik, model, teks panjang, atau kode game referensi.
- Mengekspos role rahasia, preferred class, atau posisi kunci lewat payload, nameplate, roster, chat, ping, kamera.
- Menjalankan installer, hook, daemon, proxy, atau binary pihak ketiga tanpa persetujuan.
- Commit rahasia, API key, atau data pribadi. Repo ini publik.

## Struktur kode

- Rojo: `default.project.json`, `src/server`, `src/shared`, `src/client`, `tests/luau`, `tools`, `docs`.
- Server adalah sumber kebenaran. Client hanya mengirim intent.
- Kode minimal tetapi cukup. Reuse dulu sebelum menambah abstraksi.

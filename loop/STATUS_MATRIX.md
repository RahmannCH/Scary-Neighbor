# Status Matrix

Legenda Stage (tangga kematangan): 1 Outline, 2 Diagram, 3 PRD dan acceptance criteria, 4 Kritik anti-slop, 5 Plan Lock, 6 Implement, 7 Test, 8 Audit POV, 9 Polish.

Legenda Status: hanya lima status resmi (Fondasi masuk, Sedang dimaksimalkan, Menunggu audit ulang, Menunggu Studio playtest, Blocker upload/moderasi). Penanda `belum dimulai` bukan status fitur, hanya penanda backlog yang belum dikerjakan.

Bukti lokal wajib merujuk file, perintah, atau output nyata. Test hijau bukan bukti selesai.

| Fitur | Stage | Status | Bukti lokal | Celah tersisa | Audit berikutnya | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| Flow menu, lobby, class select, ready, countdown, role reveal, playing, ended, rematch | 5 | Sedang dimaksimalkan | `docs/design/flow-state-machine.md` (361 baris), `docs/design/flow-prd.md` (998 baris, K1-K16), `docs/design/flow-plan-lock.md` (L1-L20) | belum ada kode, 11 keputusan ditunda, angka FOV dan HUD masih hipotesis | stage 6 implement lalu audit POV flow dan payload | - |
| Social deduction dan informasi asimetris | 1 | belum dimulai | - | - | - | - |
| Kelas Scout, Detective, Bagger, Brave, Leader | 1 | belum dimulai | - | - | - | - |
| Neighbor menyamar dan Monster | 1 | belum dimulai | - | - | - | - |
| Bot Kid dan Bot Neighbor | 1 | belum dimulai | - | - | - | - |
| Physics, collision, navigation, waypoint | 1 | belum dimulai | - | - | - | - |
| Interaksi kunci, lock, item, trap, hide, rescue, transform, grab, escape | 1 | belum dimulai | - | - | - | - |
| Storyline dan lore | 1 | belum dimulai | - | - | - | - |
| UI desktop, mobile, gamepad | 1 | belum dimulai | - | - | - | - |
| POV tiap role | 1 | belum dimulai | - | - | - | - |
| Visual HD prosedural | 1 | belum dimulai | - | - | - | - |
| MeshPart, PBR, SurfaceAppearance, MaterialVariant, decal | 1 | belum dimulai | - | - | - | Blocker upload/moderasi (butuh akun Owner) |
| Lighting, fog, weather, post-processing | 1 | belum dimulai | - | - | - | - |
| Audio dan effect | 1 | belum dimulai | - | - | - | Blocker upload/moderasi (butuh akun Owner) |
| Environment dan map | 1 | belum dimulai | - | - | - | - |
| Performa, LOD, streaming | 1 | belum dimulai | - | - | - | - |
| Anti-exploit dan server authority | 1 | belum dimulai | - | - | - | - |
| DataStore dan progression | 1 | belum dimulai | - | - | - | keputusan Owner (rollout) |
| Safety, report, chat, mute, block, host kick | 1 | belum dimulai | - | - | - | - |
| Localization ID dan EN | 1 | belum dimulai | - | - | - | - |
| Accessibility | 1 | belum dimulai | - | - | - | - |
| Publish metadata, icon, thumbnail, maturity, genre | 1 | belum dimulai | - | - | - | keputusan Owner + Creator Dashboard |
| ZIP, snapshot rbxlx, GitHub | 1 | belum dimulai | repo GitHub aktif | snapshot dan ZIP belum ada | - | - |
| Loop engine (agent, skill, command, driver) | 6 | Fondasi masuk | `.opencode/`, `loop/`, `scripts/run-loop.ps1` | smoke test driver | uji dry-run | - |
| Kurasi skills Hermes ke opencode | 6 | Fondasi masuk | `docs/design/skills-audit.md`, skill `sn-*` (7 folder), routing di `AGENTS.md` | eksekusi nyata per skill saat dibutuhkan belum terbukti | pakai skill di putaran 1 | - |
| Paket playtest Studio (client UI, map runtime, .rbxlx) | 7 | Menunggu Studio playtest | `ScaryNeighbor.rbxlx` 48964 byte, 30 test lulus, Rojo build OK | visual, collision, spawn, kamera belum terbukti di Studio | Owner playtest lalu kirim screenshot | Butuh Studio Owner |

# Status Matrix

Legenda Stage (tangga kematangan): 1 Outline, 2 Diagram, 3 PRD dan acceptance criteria, 4 Kritik anti-slop, 5 Plan Lock, 6 Implement, 7 Test, 8 Audit POV, 9 Polish.

Legenda Status: hanya lima status resmi (Fondasi masuk, Sedang dimaksimalkan, Menunggu audit ulang, Menunggu Studio playtest, Blocker upload/moderasi). Penanda `belum dimulai` bukan status fitur, hanya penanda backlog yang belum dikerjakan.

Bukti lokal wajib merujuk file, perintah, atau output nyata. Test hijau bukan bukti selesai.

| Fitur | Stage | Status | Bukti lokal | Celah tersisa | Audit berikutnya | Blocker |
| --- | --- | --- | --- | --- | --- | --- |
| Flow menu, lobby, class select, ready, countdown, role reveal, playing, ended, rematch | 5 | Sedang dimaksimalkan | `docs/design/flow-plan-lock.md` (L1-L20), `docs/design/classselect-hud-camera-plan-round6.md` (Plan Lock bersyarat ClassSelect per pemain, HUD Fase A dan B, kamera hipotesis, kritik anti-slop 9 temuan), `src/server/RoundStateMachine.luau`, `src/server/Main.server.luau` (driver tick), `src/shared/StateNames.luau`, `src/shared/Payloads.luau`, `src/shared/EventBus.luau`, `src/shared/HudMatrix.luau`, `docs/design/audit-pov-prd-round5.md`, `docs/design/audit-client-pov-round5.md`, `docs/design/audit-map-pov-round5.md`, test 39 passed 0 failed terverifikasi round 6 (event_bus 7, flow 27, hud_matrix 5), Rojo build OK 49844 byte | HUD penuh per matrix belum ada, kamera per state absen, ClassSelect global jebakan non-opener (Plan Lock bersyarat round 6, konflik resolver dan kelas samaran Neighbor tunggu Owner), belum ada substate pemain dan denominator Spectator, guard payload masih nama field, EndResult belum lengkap, client belum terbukti di Studio | Owner jawab konflik kelas dan samaran Neighbor di MAN-R6, Owner screenshot Studio per state, lalu Builder server deterministik dan HUD Fase A | - |
| Social deduction dan informasi asimetris | 1 | belum dimulai | - | - | - | - |
| Kelas Scout, Detective, Bagger, Brave, Leader | 1 | belum dimulai | - | - | - | - |
| Neighbor menyamar dan Monster | 1 | belum dimulai | - | - | - | - |
| Bot Kid dan Bot Neighbor | 1 | belum dimulai | - | - | - | - |
| Physics, collision, navigation, waypoint | 1 | belum dimulai | - | - | - | - |
| Interaksi kunci, lock, item, trap, hide, rescue, transform, grab, escape | 1 | belum dimulai | - | - | - | - |
| Storyline dan lore | 1 | belum dimulai | - | - | - | - |
| UI desktop, mobile, gamepad | 5 | Sedang dimaksimalkan | `src/client/Main.client.luau` client playtest panel per state (bukan HUD penuh), audit `docs/design/audit-client-pov-round5.md` QA-01 dan QA-11, `docs/design/classselect-hud-camera-plan-round6.md` seksi 5 sampai 7 (HUD Fase A dan B, kamera hipotesis, kritik anti-slop) | HUD penuh per matrix absen, mobile tombol piksel tetap dugaan terpotong, gamepad belum disentuh, screenshot ponsel dan desktop belum ada. Plan Lock bersyarat, angka ukuran HIPOTESIS | Owner screenshot ponsel portrait, landscape pendek, desktop per state, lalu Builder HUD Fase A | - |
| POV tiap role | 8 | Menunggu Studio playtest | `docs/design/audit-client-pov-round5.md`, `docs/design/audit-map-pov-round5.md` (audit statis R5-01 dan R5-02) | kamera per state absen, HUD panel tengah semua state, anti-ghosting belum ada bukan aman (QA-01, QA-02, QA-10) | Owner screenshot POV tiap role di Studio | Butuh Studio Owner |
| Visual HD prosedural | 1 | belum dimulai | `docs/design/audit-map-pov-round5.md` (roof slab rata, basement tertutup, interior gelap 2 PointLight, semua Part default SmoothPlastic) | layered geometry, Material bawaan, atap miring, cahaya per ruangan semua belum ada | Owner screenshot spawn, teras, foyer, living, orbit | Butuh Studio Owner |
| MeshPart, PBR, SurfaceAppearance, MaterialVariant, decal | 1 | belum dimulai | - | - | - | Blocker upload/moderasi (butuh akun Owner) |
| Lighting, fog, weather, post-processing | 1 | belum dimulai | - | - | - | - |
| Audio dan effect | 1 | belum dimulai | - | - | - | Blocker upload/moderasi (butuh akun Owner) |
| Environment dan map | 8 | Menunggu Studio playtest | `docs/design/audit-map-pov-round5.md` (audit koordinat R5-02), map runtime di `src/server/Main.server.luau` | basement tertutup fondasi tanpa tangga, roof slab rata, interior gelap 2 PointLight, semua Part SmoothPlastic, bibir lantai 1.1, 1.05, 0.5 stud belum terbukti jalan kaki | Owner screenshot spawn, teras, dalam rumah, orbit lobby | Butuh Studio Owner |
| Performa, LOD, streaming | 1 | belum dimulai | - | - | - | - |
| Anti-exploit dan server authority | 1 | belum dimulai | - | - | - | - |
| DataStore dan progression | 1 | belum dimulai | - | - | - | keputusan Owner (rollout) |
| Safety, report, chat, mute, block, host kick | 1 | belum dimulai | - | - | - | - |
| Localization ID dan EN | 1 | belum dimulai | - | - | - | - |
| Accessibility | 1 | belum dimulai | - | - | - | - |
| Publish metadata, icon, thumbnail, maturity, genre | 1 | belum dimulai | - | - | - | keputusan Owner + Creator Dashboard |
| ZIP, snapshot rbxlx, GitHub | 1 | belum dimulai | repo GitHub aktif, `ScaryNeighbor.rbxlx` 49844 byte dari Rojo 7.7.1 build round 5 | ZIP belum ada, rbxlx belum commit bukti playtest Studio | Owner playtest Studio dari rbxlx ini | - |
| Loop engine (agent, skill, command, driver) | 6 | Fondasi masuk | `.opencode/`, `loop/`, `scripts/run-loop.ps1` | smoke test driver | uji dry-run | - |
| Kurasi skills Hermes ke opencode | 6 | Fondasi masuk | `docs/design/skills-audit.md`, skill `sn-*` (7 folder), routing di `AGENTS.md` | eksekusi nyata per skill saat dibutuhkan belum terbukti | pakai skill di putaran 1 | - |
| Paket playtest Studio (client UI, map runtime, .rbxlx) | 7 | Menunggu Studio playtest | `ScaryNeighbor.rbxlx` 49844 byte, 39 test lulus 0 failed, Rojo 7.7.1 build OK, `docs/design/audit-client-pov-round5.md`, `docs/design/audit-map-pov-round5.md` | visual, collision, spawn, kamera belum terbukti di Studio; fix client R5-03 statis, belum terbukti runtime; HUD penuh dan ClassSelect per pemain belum ada | Owner playtest lalu kirim screenshot per state | Butuh Studio Owner |

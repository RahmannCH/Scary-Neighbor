# Round 8 (visual overhaul V1-V3)

Tanggal: 2026-12-13
Target area: lighting, eksterior berlapis, interior per ruangan, basement focal
Jenis: BUILD round (visual)

## Yang dikerjakan

- V1 Atmosphere: SNAtmosphere, SNColor, SNBloom di Lighting. Lampu praktis per ruangan: teras amber, foyer hangat, ruang tamu hangat, dapur hijau pucat, kamar biru hangat, basement hijau pucat, loteng, kamar mandi dingin, moon disc, street lamp.
- V2 Eksterior: atap gable dua Wedge, ridge, fascia, gutter, downspout, cerobong, dormer menyala, teras beratap dengan beam dan plafon, jalan batu, genangan kaca, pagar pos, skirting dan crown berhenti di bukaan, kusen pintu berlapis, daun pintu miring terbuka, jendela dengan kusen, muntin, kaca menyala, ambang.
- V3 Interior: foyer dengan tangga 10 anak, stringer, railing cylinder, baluster, jam dinding, cermin retak frame, runner carpet, chandelier, coat stand. Ruang tamu dengan sofa berlapis, coffee table, karpet, perapian dengan opening dan mantel, rak buku 3 tingkat, floor lamp, lukisan. Dapur dengan counter marmer, kulkas berhandle, meja makan dan 4 kursi, piring dan botol. Kamar biru dengan tempat tidur berlapis, bantal, nightstand dan lampu, lemari hide dengan celah teal Neon sebagai affordance tier 2, dresser berlaci. Kamar mandi dengan bak berisi air, wastafel. Loteng dengan peti dan beam.
- Basement focal: floor, dinding, pintu metal dengan frame baja berkarat, enam lock housing cylinder warna berbeda dengan slot, kurungan jeruji dan pintu, rescue lever amber dengan knob hijau Neon dan ring lantai, generator dengan pipa, dua lampu hijau, zona escape hijau transparan.

File: `src/server/VisualMap.server.luau`, `src/server/VisualLighting.server.luau`. Map lama di Main.server.luau diganti rujukan ke dua file ini (ponytail: satu pemilik map, tidak duplikasi).

## Bukti

- Test: 55 passed, 0 failed.
- Build: Rojo sukses, `ScaryNeighbor.rbxlx` 81234 byte.

## Celah tersisa

- Belum playtest Studio. Semua prop belum dinilai dari POV, collision chase belum diuji dengan avatar R15.
- Baru rumah lantai utama. Lantai dua, tangga ke loteng yang bisa dinaiki, dan pintu basement yang benar-benar terbuka belum ada.
- Hujan particle, petir, kabut basement lokal, dan HUD ramping final belum masuk (V5-V7).
- Material masih bawaan Roblox. MeshPart hero dan PBR tetap butuh upload dan moderasi (blocker terpisah).

## Blocker

- Screenshot Studio per state dan POV menunggu Owner.

## Audit berikutnya

- Owner buka .rbxlx terbaru, screenshot eksterior, foyer, ruang tamu, dapur, kamar biru, basement.
- Lalu loop V4-V6 sesuai urutan visual PRD.

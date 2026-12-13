# Audit POV Client dan Map Runtime - Round 5 PRD

Tanggal: 2026-12-13. Jenis: PLAN + audit statis, bukan bukti Studio.

## 1. Outline

Target: naikkan area flow dari stage 5 Plan Lock ke stage 8 Audit POV statis, tanpa klaim visual Studio.
Batas: audit kode client, map runtime, dan payload. Perbaikan hanya deterministik dari kode client.
Tidak disentuh: gameplay kunci, lock, basement, rescue, grab, transform, HUD penuh, FOV per state, material HD, Part di project file, geometri map runtime.

Risiko utama: client playtest masih panel tengah untuk semua state, fallback role Kid saat payload kosong, countdown tidak refresh, tombol bisa double-fire. Map runtime masih slab datar tanpa interior terbuka dan tanpa tangga basement. Semua risiko visual wajib dibaca sebagai dugaan sampai Owner screenshot.

## 2. Diagram alur audit

```mermaid
flowchart TD
  A[Baca flow-state-machine + visual-prd] --> B[sn-qa audit client POV]
  A --> C[sn-visual audit map POV]
  B --> D[Temuan deterministik client]
  C --> G[Daftar celah map menunggu screenshot]
  D --> E{Deterministik dan aman?}
  E -->|Ya| F[sn-code fix client satu file]
  E -->|Tidak| H[Catat MAN pertanyaan]
  F --> I[Test luau + rojo build]
  I --> J[sn-qa regression]
  G --> J
  H --> J
```

Alur state yang diaudit:

```text
MainMenu -> Lobby <-> ClassSelect -> ReadyGate -> Countdown -> RoleReveal -> Playing -> Ended
Lobby/ReadyGate/ClassSelect boleh LeaveLobby -> MainMenu
Playing -> Ended saat server endRound, rematch dari Ended -> Lobby
```

## 3. PRD dan acceptance criteria

### R5-01 Audit client

File acuan: `src/client/Main.client.luau`, `src/shared/HudMatrix.luau`, `docs/design/flow-state-machine.md` seksi 4 dan 5, `docs/design/visual-prd.md` seksi 4 dan 5.

Acceptance:
- Panel tengah per state dicatat: state mana tampil, CTA apa, apakah HUD matrix dilanggar.
- FOV, zoom, kamera per state dicatat absen atau ada, dengan baris kode bukti.
- Countdown wajib dicek: angka hanya hitung ulang saat render, tidak ada loop refresh mandiri.
- Payload privat wajib dicek: fallback `Kid` saat `privatePayload.role` kosong di RoleReveal dan Playing.
- Urutan broadcast wajib dicek dari server: public snapshot vs private role.
- Tombol wajib dicek: dibuat ulang tiap render, Activated Connect per tombol, risiko double intent.
- Nameplate dan highlight wajib dicatat: tidak disentuh client, tidak ada kontrol server.

### R5-02 Audit map

File acuan: `src/server/Main.server.luau` baris map, spawn, Lighting, PointLight.

Acceptance:
- Jalur spawn masuk akal secara koordinat: spawn, porch, fondasi, celah pintu depan.
- Roof, dinding, basement pit dicatat hubungan geometrinya.
- Cahaya dicatat: hanya PointLight teras dan basement glow, interior belum ada sumber cahaya praktis.
- Material dicatat: Part prosedural tanpa properti Material eksplisit.
- Semua kesimpulan visual diberi label belum terbukti tanpa screenshot Studio.

### R5-03 Fix client deterministik

Hanya bila R5-01 membuktikan dari kode:
- Hapus fallback role `Kid`, ganti teks memuat peran saat payload privat kosong.
- Countdown refresh teks berkala tanpa rebuild tombol tiap frame.
- Kunci klik tombol sampai render berikutnya agar satu tap tidak jadi dua intent.

Tidak boleh: ubah kamera, FOV, HUD penuh, payload server, nameplate, highlight, map runtime.

### R5-04 Regression

- Jalankan test Luau yang ada, catat angka nyata.
- Bila client berubah, jalankan Rojo build, catat ukuran rbxlx nyata.
- Diff dibatasi file audit, client bila diubah, rbxlx hasil build, artefak loop.

## 4. Kritik anti-slop

- Panel tengah 42x52 persen untuk semua state adalah placeholder playtest, bukan HUD final. Jangan poles jadi HUD penuh sebelum screenshot.
- Fallback Kid adalah oracle palsu: pemain bisa kira dirinya Kid padahal payload belum datang. Fail-closed wajib teks memuat.
- Countdown beku adalah cacat fungsi, bukan cacat visual. Perbaiki dengan refresh teks murah, bukan render ulang panel.
- Tombol rebuild tiap render plus Activated adalah risiko nyata. Kunci klik lebih murah daripada rombak arsitektur UI.
- Map slab tanpa interior terbuka jangan dipercantik buta. Tunggu screenshot POV dulu.
- Jangan sentuh `src/server/Main.server.luau` di round ini. File itu campur logic dan map, risiko tabrakan owner.

## 5. Plan Lock

Kunci round 5:
- Creator audit client dan map paralel, output file beda.
- Builder fix client hanya untuk tiga temuan deterministik di R5-03.
- QA regression serial setelah fix.
- Office tutup dengan round log, STATE disinkron round 5, STATUS_MATRIX flow, UI, POV, map diselaraskan ke bukti kode yang ada.
- Round log 002 dan 003 tidak ditemukan di disk. Catat hilang, jangan karang isi.

Gate: stage 5 Plan Lock tercapai untuk scope audit statis ini. Round boleh lanjut Builder. Kesimpulan visual tetap Menunggu Studio playtest.

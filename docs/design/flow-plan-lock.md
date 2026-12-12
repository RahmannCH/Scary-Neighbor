# Flow Plan Lock - Scary Neighbor

Tanggal: 2026-12-13. Stage: 5 Plan Lock untuk area flow menu, lobby, class select, ready, countdown, role reveal, playing HUD, ended, rematch.

Dasar: `docs/design/flow-state-machine.md` (361 baris), `docs/design/flow-prd.md` (998 baris, 16 temuan anti-slop), `docs/design/visual-prd.md`, `private/HERMES_FULL_BRIEF.md` bagian 8, 10, 15 sampai 17.

Ini keputusan plan, bukan bukti implementasi. Belum ada kode dan belum ada test di repo.

## 1. Yang dikunci

Keputusan di bawah berlaku untuk implementasi berikutnya. Bila Owner memutuskan lain, catat di `loop/DECISIONS.md` lalu ubah di sini.

| ID | Keputusan | Alasan | Sumber |
| --- | --- | --- | --- |
| L1 | State kanonik ronde: MainMenu, Lobby, ClassSelect, ReadyGate, Countdown, RoleReveal, Playing, Ended. Substate pemain: Active, Hidden, Channeling, Transforming, Stunned, Held, Captured, Escaped, Spectator, QueueSpectator. | Satu nama untuk server, client, HUD, dan test. | flow-state-machine bagian 1 |
| L2 | Server adalah sumber kebenaran. Client hanya mengirim intent. | Brief 10.2. | flow-state-machine bagian 3 |
| L3 | Bot tidak pernah memulai ronde dan tidak dihitung sebagai manusia di gate Ready. Bot tetap peserta denominator. | Brief 8.2 dan 11.1, pelajaran v0.7. | flow-state-machine bagian 6 |
| L4 | Countdown memakai snapshot roster. Batal bila unready, kembali menu, disconnect, atau roster berubah. Join tengah countdown menjadi QueueSpectator. | Brief 8.4. | flow-state-machine R6, R7 |
| L5 | RolePayload hanya privat per pemain. Tidak ada role, PreferredClass peserta lain, posisi kunci exact, atau identitas Neighbor di payload publik. | Brief 10.3. | flow-state-machine AC-06, AC-20 |
| L6 | Nameplate mati selama Playing. Highlight hanya status publik: Held, Captured, Monster jarak terbatas. | Brief 8.6. | flow-state-machine AC-07, AC-08 |
| L7 | HUD dikendalikan visibility matrix per state, bukan ditumpuk permanen. | Pelajaran v0.7. | flow-state-machine bagian 4 |
| L8 | Objective capsule penuh 4 detik setelah berubah, lalu mengecil ke ikon plus satu baris 22 persen. Maksimal dua perubahan per 10 detik. | Menghapus tabrakan larangan objective permanen. | flow-prd K1 |
| L9 | Lobby memakai chip roster di bar bawah, satu panel tambahan terbuka pada satu waktu, setting hanya yang ditegakkan server. | Panel bertumpuk adalah akar penolakan v0.7. | flow-prd K2, K15 |
| L10 | Satu event bus untuk feed dan notify dengan kunci dedupe. Feed hanya event dunia, notify hanya event personal. | Bug notifikasi ganda v0.7 tidak boleh kembali. | flow-prd K6 |
| L11 | QueueSpectator mendapat kartu minimal: ronde berjalan, masuk ronde berikutnya, tombol keluar. Director camera, bukan free scout. | Gate 27.1 melarang queue spectator membeku tanpa UI. | flow-prd K11 |
| L12 | Timer dan HUD scale dihitung dari `min(viewportWidth, viewportHeight)` lalu di-clamp. Skala 115 persen hanya di lebar 768 px ke atas. | Angka px tetap tanpa kondisi viewport adalah presisi palsu. | flow-prd K3, K13 |
| L13 | Portrait punya layout sendiri: inventory dua kali dua, feed nol, prompt di atas kontrol, panel sebagai bottom sheet. | FOV portrait saja tidak cukup. | flow-prd K4 |
| L14 | Lock dot berbentuk diamond dengan simbol kunci, warna hanya ring luar, minimum 12 px. | Palet sendiri mewajibkan warna ditemani simbol. | flow-prd K5 |
| L15 | Kartu kelas di lobby hanya tiga fakta: peran, skill, cooldown. Level dan XP pindah ke profil di menu. | Lobby bukan tempat progresi. | flow-prd K7 |
| L16 | Ended hanya punya satu CTA amber, yaitu Rematch. Lobby dan Menu berupa teks. | Aturan satu CTA per layar. | flow-prd K9 |
| L17 | HUD Neighbor menyamar identik dengan Kid pada kerangka, ukuran, warna, dan timing. Hanya teks privat objective yang berbeda. | Brief 9.7, diuji dengan membandingkan rekaman layar. | flow-prd K12 |
| L18 | Satu modul token kunci dipakai dunia, HUD, dan label, termasuk remap colorblind. Simbol dan huruf menjadi identitas utama. | Mencegah mismatch kunci dan lock saat colorblind. | flow-prd K14 |
| L19 | RoleReveal di sepertiga atas, tinggi maksimal 30 persen, durasi 4.5 detik, tanpa tombol. | Non-blocking tanpa menutup sightline pertama. | flow-prd K16 |
| L20 | Chat dan ping dari Spectator, QueueSpectator, Captured, Escaped, Held ditolak guard fail-closed. | Brief 10.4. | flow-state-machine bagian 8 |

## 2. Ditunda, butuh Owner atau playtest

Semua ini dicatat di `loop/MAN_QUESTIONS.md` dan `docs/design/flow-state-machine.md` bagian 10. Implementasi memakai default aman yang tertulis di sana sampai Owner memutuskan.

1. Durasi Countdown, RoleReveal, rematch vote, dan end screen.
2. Disconnect saat Held atau Captured.
3. Rejoin dalam ronde yang sama.
4. Threshold rematch dan apakah Ready direset.
5. Aturan host di public server.
6. Timeout AFK saat Playing.
7. Neighbor disconnect di tengah ronde.
8. Ready dipertahankan atau direset setelah countdown batal.
9. Denominator solo atau dua manusia dengan bot.
10. FOV kamera Held dan MainMenu.
11. Voice chat dan chat eksternal.

## 3. Urutan implementasi (mulai putaran berikut)

1. Scaffold Rojo: `default.project.json`, `src/shared`, `src/server`, `src/client`, `tests/luau`.
2. Shared contract: enum state, tipe payload publik dan privat, event bus dengan dedupe key.
3. Server round state machine: transisi R1 sampai R14 dengan guard, cancel, dan denominator eksplisit.
4. Client HUD visibility matrix sebagai satu modul data, bukan if berserakan.
5. Test `T-FLOW-001` sampai `T-FLOW-010A` lebih dulu, karena gate flow adalah yang paling sering gagal.

## 4. Gate sebelum menutup putaran berikut

- `rojo build` lulus.
- Test Luau flow lulus, atau kegagalan dicatat jujur.
- Tidak ada payload publik berisi role.
- HUD matrix punya test, bukan hanya dokumen.
- Round log menyebut status resmi, bukan kata selesai.

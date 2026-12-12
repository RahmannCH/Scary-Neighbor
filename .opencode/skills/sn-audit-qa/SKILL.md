---
name: sn-audit-qa
description: Audit adversarial Scary Neighbor (kebocoran role, ghosting, softlock, exploit, bot oracle, HUD overlap, kamera, regression, bukti jujur). Gunakan saat memverifikasi putaran, menilai keamanan, atau mencari cara merusak flow.
---

# Audit QA Adversarial

Sikap: cari cara merusak, bukan membela. Test hijau bukan bukti enak dimainkan.

## Checklist flow

- Join tidak langsung Playing.
- Bot tidak memulai ronde sebelum manusia Ready.
- Countdown batal saat unready, disconnect, kembali menu.
- Role reveal privat dan non-blocking.
- Queue spectator tidak beku tanpa UI.
- Ended jelas dan rematch bekerja.

## Checklist kebocoran informasi

Ke client Kid tidak boleh: role Neighbor sebelum end, preferred class, posisi kunci exact sebelum petunjuk sah, identitas Neighbor lewat nameplate, highlight, prompt, roster, attribute, payload, chat, ping, kamera, seed ronde, attribute Hidden atau Stunned yang direplikasi tanpa kebutuhan.

## Checklist anti-ghosting

Spectator, captured, escaped, queue spectator, held tidak boleh memberi info posisi. Chat guard fail-closed. Ping disaring mute lokal. Captured dan escaped tidak menerima ping posisi aktif.

## Checklist logic dan softlock

Insert, rescue, disarm, ladder, transform channel adil dan tidak bisa kite sprint penuh. Grab, held, captured, rescue, escape denominator benar. Disconnect dan AFK tidak softlock. Kunci jatuh di area terjangkau. Watchdog tidak spam respawn.

## Checklist bot

Tidak oracle, tidak stuck permanen, tidak spam. Tidak menerima info spectator. Memory dibersihkan saat captured atau escaped. nearestNode menghormati blockedNodes. Path kosong dicatat, bukan destination palsu.

## Checklist keamanan

Client tidak menentukan role, kunci, item, speed, stamina, channel, grab, rescue, escape, win. Prompt rate limit. Pickup dan channel line of sight, jarak, facing. Anti-speed, anti-teleport, reset bukan teleport gratis. Held Kid server-owned. Trap raycast. Dev command hanya Studio, private, dev.

## Checklist visual dan POV

Nameplate Playing mati. Highlight rekan normal tidak tampil. Siding dan trim tidak melintasi bukaan. Kamera tidak keluar dinding. HUD tidak menutup joystick, jump, ability, inventory. Decor LOD tidak jadi rintangan tak terlihat. Siluet kelas dan monster terbaca.

## Checklist UI dan responsif

Mock UI multi-resolusi tanpa overlap. Geometry audit semua viewport. Touch target 44 px. Gamepad focus terlihat. Teks ID dan EN terpanjang tidak overflow. Feed dan notify tidak spam.

## Regression

Setiap perbaikan putaran sebelumnya diuji ulang. Tambahkan kasus yang dulu gagal ke daftar cek permanen.

## Format temuan

`file:baris | severity | reproduksi | dampak | saran`. Jangan melebihkan bukti. Mock bukan perangkat nyata.

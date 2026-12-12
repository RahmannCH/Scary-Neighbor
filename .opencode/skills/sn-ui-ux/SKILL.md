---
name: sn-ui-ux
description: Bahasa UI/UX Scary Neighbor (HUD ramping, satu CTA per layar, responsif mobile dan gamepad, accessibility, localization, animasi TweenService, anti AI slop). Gunakan saat merancang atau menilai menu, lobby, HUD, pause, spectator, end screen, atau komponen UI.
---

# UI/UX

## Bahasa UI

UI seperti kartu, label kunci, catatan kertas rumah. Panel indigo, aksen amber dan teal, teks paper. Satu CTA utama per layar. Font display terbaca, tidak gibberish.

## Palet

| Peran | Warna | Pakai |
| --- | --- | --- |
| Night indigo | 18,22,42 | langit, panel utama, bayangan |
| Night raised | 34,40,66 | kartu, panel sekunder |
| Porch amber | 255,205,112 | CTA, lampu teras, lock selesai |
| Rain teal | 112,225,205 | objective, fokus, petunjuk aman |
| Paper | 244,238,222 | teks utama, catatan |
| Muted blue grey | 190,196,214 | teks sekunder |
| Danger red | 255,112,105 | timer kritis, grabbed, monster |
| Ready green | 105,225,145 | ready, escape, stamina sehat |

Maksimal satu CTA amber penuh per layar. Merah bukan dekorasi. Warna kunci dan kelas selalu dengan simbol atau huruf.

## HUD Playing

Timer kecil atas tengah (merah di bawah 60 detik), objective capsule ringkas, enam lock dot berwarna dan bersimbol, role chip kecil, stamina tipis kontekstual, inventory slot ikon dan keybind, ability cooldown radial atau bar, crosshair halus bila perlu, feed maksimal tiga fade dedupe, notify satu baris antre prioritas, pause kecil.

Tidak ada minimap, objective permanen, feed ramai, panel tutorial permanen, atau tombol permanen berserakan.

## Sizing dan spacing

- CoreUISafeInsets.
- Gap kecil 8 px, margin HUD 12 px, padding panel 16 px.
- Radius panel 18 px, tombol 16 px, label backing 12 px.
- HUD scale 85, 100, 115 persen.
- Touch target utama minimal 44 px fisik setelah UIScale.
- Inventory empat slot total 232 px compact atau 264 px desktop.
- Objective capsule 34 sampai 36 persen viewport.
- Geometry audit viewport: 320x568, 360, 390, 430, 568x320, 768, 800x360, 1024x600, 1366x768, 1920x1080.

## Responsivitas

Desktop, laptop, tablet, HP landscape, HP portrait. Layout tidak menutupi joystick dan jump. Panel scroll bila sempit. Fokus gamepad terlihat dan tidak direset tiap paket state. Teks terpanjang ID dan EN tidak overflow.

## Accessibility

Touch target 44 px. Kontras teks 4.5:1, kontrol 3:1. Warna dengan simbol. Colorblind remap palet. High contrast. Reduced motion, reduced flash, shake setting. Subtitle cue. MinTextSize dan UITextSizeConstraint. Mobile safe inset.

## Animasi

TweenService untuk panel, button, countdown, role reveal, objective, lock, notify, end. Hover dan press desktop, tap mobile, fokus gamepad. Reduced effects menghormati motion, flash, shake.

## Anti AI slop

Kritik tiap layar: apakah template dashboard generik? apakah kartu dalam kartu dalam kartu? apakah hierarki jelas? apakah satu CTA? apakah terasa dari dunia game ini?

## Copy dan teks UI (diadopsi dari humanizer)

- Tulis kalimat pendek, konkret, dengan suara manusia. Hilangkan pola AI: "delve", "seamless", "elevate", "unleash", em dash berlebihan, tiga poin trikolon di mana-mana, pembuka "In today's...", penutup "In conclusion".
- Jangan mengulang ide yang sama dengan kata berbeda.
- Hindari hedge kosong: "very", "really", "quite", "basically".
- Label UI singkat dan jujur. Tombol menyebut aksi, bukan konsep: "Siap", bukan "Konfirmasi kesiapan partisipasi".
- Teks lokal ID dan EN diuji dengan string terpanjang.


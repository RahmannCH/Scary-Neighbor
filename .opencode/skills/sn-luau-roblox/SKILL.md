---
name: sn-luau-roblox
description: Konvensi Luau dan Roblox untuk Scary Neighbor (server authority, struktur Rojo, remote validation, test, anti-exploit, DataStore, TextChatService). Gunakan saat menulis, mereview, atau men-debug kode Luau, atau menyiapkan build Rojo.
---

# Luau dan Roblox

## Struktur

```text
default.project.json
src/server/     ServerScriptService
src/shared/     ReplicatedStorage
src/client/     StarterPlayerScripts
tests/luau/
tools/
```

## Server authority

Server sumber kebenaran untuk role, ready gate, kunci, item, transform, grab, held, captured, rescue, escape, trap, hide occupancy, stamina mirror, speed, flashlight, channel progress, win condition, report, DataStore.

Client hanya intent. Server memvalidasi jarak, facing, line of sight, state, cooldown, inventory, kepemilikan.

## Remote

- Satu sumber jarak: PromptDistance, ServerDistance = PromptDistance + margin, FacingDot.
- Rate limit tiap remote. Tolak argumen salah bentuk. Jangan percaya tipe dari client.
- State delta per pemain hanya role sendiri. Jangan membocorkan payload pemain lain.
- Prompt rate limit, pickup dan channel line of sight.

## Kode

- Minimal tetapi cukup. Reuse dulu. Bukan overengineering.
- Tanpa komentar sampah. Komentar hanya bila menjelaskan alasan non-obvious.
- Fungsi non-trivial punya satu assert self-check atau test kecil.
- Pcall di batas: bot loop, round loop, DataStore, remote handler.
- Hindari mendekati batas register Luau di satu modul besar. Pecah modul.

## Test

- Unit Luau di `tests/luau`.
- Static, simulation, fuzz, property, geometry, mock UI bila ada.
- Rojo build wajib lulus sebelum klaim build.
- Test hijau = gate lokal, bukan bukti selesai.

## Anti-exploit

- Client tidak menentukan role, kunci, item, speed, stamina, channel, grab, rescue, escape, win.
- Anti-speed dan anti-teleport server, slack tidak menghukum lag wajar.
- Held Kid server-owned. Network ownership dikendalikan.
- Seed ronde tidak dikirim client.
- Attribute role tidak mereplikasi ke client.
- Dev command hanya Studio, private, dev. Build publik DevAccessMode never.

## DataStore

Schema berversi, migrasi, retry terbatas, merge monoton, BindToClose. Load gagal mengunci save. Jangan aktifkan publik tanpa rollout plan. Jangan simpan data sensitif.

## TextChatService

ShouldDeliverCallback untuk guard chat. Fail-closed untuk role tidak dikenal dan held. Dengarkan TextChannels yang muncul belakangan. Legacy chat dan voice dinyatakan tidak tercakup kode.

## Performa

- Budget lampu, prompt, particle, bot decision.
- LOD client Low, Medium, High. LOD tidak menyembunyikan part collide.
- State delta heartbeat satu detik.
- Target 60 FPS desktop menengah, 30 FPS stabil HP menengah, wajib dibuktikan perangkat nyata.

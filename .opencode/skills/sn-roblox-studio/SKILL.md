---
name: sn-roblox-studio
description: Roblox Studio workflow untuk Scary Neighbor (Rojo serve dan plugin, Studio MCP native atau npm, contract rules server-owned state, horror audit procedure, IP policy, pitfall Windows). Gunakan saat menyiapkan proyek Rojo, menyinkronkan ke Studio, mengaudit map atau gameplay horror, atau mengatur toolchain Studio.
---

# Roblox Studio Workflow

Diadaptasi dari skill hermes `roblox-studio-dev` (MIT, Hermes Agent). Ditulis ulang untuk proyek ini.

## Toolchain

- Roblox Studio terpasang, Node.js 18+ bila memakai MCP npm.
- Aftman di `~/.aftman/bin/`.
- Rojo via Aftman. Proyek ini memakai Rojo 7.7.1.
- Studio MCP native: `%LOCALAPPDATA%\Roblox\mcp.bat` (`StudioMCP.exe`), JSON-RPC stdio langsung ke sesi Studio aktif.
- Opsional komunitas: npm `robloxstudio-mcp` + plugin `MCPPlugin.rbxmx`.

## Setup Rojo

```powershell
aftman add rojo-rbx/rojo@7.7.1
aftman install
rojo plugin install
```

Update global juga bila `rojo` dipakai di luar proyek: `cd ~; aftman add rojo-rbx/rojo@7.7.1`.

`rojo plugin install` tidak mencetak output. Verifikasi dari timestamp `%LOCALAPPDATA%\Roblox\Plugins\RojoManagedPlugin.rbxm`. Studio harus restart setelah plugin berubah.

## Alur harian

1. Kerja dari root proyek. `rojo build default.project.json -o ScaryNeighbor.rbxlx`. Probe dulu bahwa direktori writable.
2. Inspeksi sebelum edit: daftar script, baca file lengkap, lihat tree Studio, ambil Output.
3. Audit dependency dan ownership event sebelum menambah sistem. Satu state machine server memegang progres.
4. `rojo serve` dari root, lalu Plugins > Rojo > Connect di Studio. Atau Studio MCP `execute_luau` bila injeksi langsung memang disengaja.
5. Riset Creator Hub terbaru sebelum perubahan arsitektur: client-server security, ProximityPrompt, RemoteEvent scope, Pathfinding, StreamingEnabled, performance, SoundGroups, accessibility. Catat URL sumber.
6. Implementasi dalam irisan vertikal: satu kontrak progres, satu objective, satu fase AI, satu state UI, satu cue audio, satu rute map. Verifikasi tiap irisan di Studio.
7. Playtest traversal penuh: spawn, masuk, semua item, objective, chase, exit. Baca Output tiap run. Uji respawn, trigger berulang, keyboard, gamepad, mobile.
8. Verifikasi artefak: `rojo build -o TestBuild.rbxlx` lalu hapus build sementara. Build sukses hanya bukti sintaks dan packaging, bukan bukti runtime.

## Studio MCP native

- `list_roblox_studios` mengembalikan `{"studios": [{"id": "<studio_id>", "mode": "Edit"}]}`. Field-nya `id`, bukan `studio_id`.
- `execute_luau` butuh `studio_id`, `datamodel_type: 'Edit'`, dan `code`.
- `screen_capture` butuh `studio_id`, `capture_id`, opsional `camera_position` dan `look_at_position`.
- Tool lain: `search_game_tree`, `script_search`, `get_console_output`, `save_place`, `start_stop_play`.
- Saat menulis script multiline ke `Script.Source`, serialisasi JSON ganda lalu decode di Luau dengan `HttpService:JSONDecode` agar quote dan newline tidak pecah.

## Contract rules

- Progres server-owned dan monoton. Transisi stage idempoten, menolak request stage basi, mengirim satu snapshot kanonik. Kunci transisi atomik sebelum yield, validasi ulang stage setelah pekerjaan tertunda.
- BindableEvents hanya di dalam server. RemoteEvents hanya untuk kontrak client/server eksplisit. Satu composition root untuk remotes dan bindables.
- `Touched` dan `ProximityPrompt` adalah request, bukan bukti. Validasi ulang player, ancestry, stage, jarak, cooldown, kepemilikan objective di server. Resolve karakter dengan `FindFirstAncestorOfClass("Model")`, bukan `hit.Parent`.
- Bersihkan occupancy dan state per karakter pada `PlayerRemoving`, `CharacterRemoving`, `Humanoid.Died`.
- Pilih satu model ownership sebelum implementasi objective multiplayer. Jangan campur registry global dengan attribute per pemain atau Backpack.
- HUD client harus bisa direkonstruksi dari snapshot server setelah spawn, stream-in, respawn, reconnect.
- Pisahkan transisi fase AI dari eksekusi gerak. Recompute path saat blocked, target berubah, fase berubah, dan interval terbatas. Jangan path request tak terbatas per pemain per frame.
- Model kritis kecil dan sengaja di bawah StreamingEnabled. Tag stabil dan `WaitForChild` dengan timeout.
- SoundGroups untuk mix, sound spatial untuk sumber dunia, efek kamera dan UI client-local.
- Pisahkan aset authored dari geometry hasil generate. Generator deterministik atau seedable, tidak menduplikasi struktur tiap server start, menyediakan anchor bernama.

## Prosedur audit horror skala besar

1. Code audit: trace stage, ownership item, handler prompt, remotes, loop AI, respawn, init ganda. Tandai P0 security/runtime, P1 progres, P2 polish.
2. Map audit: rute pemain, sightline, loop, choke point, ruang aman dan recovery, visibility objective, rute escape chase, node patroli, batas streaming, landmark. Uji rute di Studio, jangan percaya koordinat.
3. Experience audit: tiap stage ke intention, action, feedback, risk, recovery, fail state, transition. Sisipkan jeda sunyi dan recovery setelah intensitas tinggi. Hindari scare instant-kill berulang.
4. Asset audit: klasifikasi gameplay-critical, navigational, storytelling, atmosphere, garnish. Set collision, pivot, streaming, LOD, tag, attribute, ownership dengan sengaja. Decor modular dan reusable.
5. Audio/UI audit: SoundGroup mix tree, emitter spatial, zona reverb, prioritas ducking, feedback objective, antrean notifikasi, subtitle, layout safe-area, prompt per input device.
6. Threat model: setiap argumen client, aktivasi ProximityPrompt, event Touched, referensi instance, laporan gerak adalah input hostile. Validasi tipe, identitas, stage, cooldown, jarak, line of sight, state server-owned.
7. Performance gate: frekuensi remote, recompute path, jumlah humanoid, churn instance, particle, sound, streaming. Prefer perubahan state server dan rendering client.
8. Regression gate: rute yang sama berulang, prompt ganda, dua pemain dekat satu item, mati saat ritual, reconnect/reset, race transisi stage. Perbaiki akar sebelum polish kosmetik.

## IP policy

Saat diminta menyalin game komersial persis, tolak ekspresi yang dilindungi: map, karakter, UI, audio, story beat, aset, kode, nama, logo, trade dress. Tawarkan alternatif legal: remake berlisensi tertulis, sumber public domain, atau spiritual successor original yang mengambil pelajaran abstrak (bentuk loop, pacing, kurva ketegangan) dengan dunia, art, UI, audio, dan narasi baru. Catat pernyataan jarak originalitas per referensi.

## Pitfall Windows

- `npx` sebagai command MCP bisa hang di Windows. Pakai `node` dengan path absolut `dist/index.js`.
- MCP server background mati saat stdin EOF. Tahan stdin tetap terbuka dengan runner Python `Popen(..., stdin=PIPE)`.
- Port 58741 diblokir proses lama. Matikan dengan `MSYS_NO_PATHCONV=1 taskkill /F /PID <pid>` di Git Bash.
- HTTP 403 dari plugin MCP biasanya `Allow HTTP Requests` mati. Bila Game Settings terkunci, `game:GetService("HttpService").HttpEnabled = true` di Command Bar.
- Monster dorman tetap `Anchored = true` saat diparkir di bawah map, kalau tidak jatuh lewat FallenPartsDestroyHeight.
- D: root bisa tidak writable. Probe dengan membuat file uji. Perbaiki dengan `icacls "D:\Programming" /grant "${env:USERNAME}:(OI)(CI)F"` di PowerShell elevated. Kurung kurawal wajib karena PowerShell mem-parse titik dua setelah `$env:USERNAME` sebagai bagian nama variabel.
- Studio restart wajib setelah plugin diubah. Plugin hanya dimuat saat startup.

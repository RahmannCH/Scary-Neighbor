# Scary Neighbor

Social deduction horror multiplayer untuk Roblox. Lima Kid melawan satu Neighbor yang menyamar di antara mereka, mencari kunci berwarna, membuka basement, menyelamatkan rekan, lalu escape.

Proyek ini dikembangkan dengan loop orchestrator di opencode: tiap putaran merencanakan dulu sampai matang, baru menulis kode, lalu diaudit dari POV pemain.

## Struktur

```text
AGENTS.md               aturan agent
opencode.json           agent, subagent, command
.opencode/agent/        sn-orchestrator + 8 subagent peran
.opencode/skills/       metode kerja sn-*
.opencode/command/      /loop
loop/                   kontrak loop, state, matrix status, keputusan, log putaran
scripts/run-loop.ps1    driver loop semalaman
```

## Menjalankan loop

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run-loop.ps1 -Rounds 10
powershell -ExecutionPolicy Bypass -File scripts/run-loop.ps1 -Rounds 100 -UntilHour 07:00
```

Buat file `loop/STOP` untuk berhenti setelah putaran aktif selesai.

## Status

Fase fondasi. Status per fitur ada di `loop/STATUS_MATRIX.md`.

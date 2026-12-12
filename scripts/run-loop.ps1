param(
  [int]$Rounds = 100,
  [string]$UntilHour = "07:00",
  [bool]$Push = $true,
  [int]$MaxMinutesPerRound = 90,
  [string]$Model = "",
  [string]$Agent = "sn-orchestrator",
  [string]$Prompt = "Jalankan satu putaran loop penuh sesuai loop/LOOP_CONTRACT.md."
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

function Get-OpencodeCli {
  $desktop = Join-Path $env:LOCALAPPDATA "Programs\@opencodedesktop\resources\opencode-cli.exe"
  if (Test-Path $desktop) { return $desktop }
  throw "opencode CLI tidak ditemukan. Install opencode atau arahkan path secara manual."
}

function Get-StopAt {
  $parts = $UntilHour.Split(":")
  $hm = New-TimeSpan -Hours ([int]$parts[0]) -Minutes ([int]$parts[1])
  $stopAt = (Get-Date).Date + $hm
  if ((Get-Date) -ge $stopAt) { $stopAt = $stopAt.AddDays(1) }
  return $stopAt
}

if (-not (git rev-parse --is-inside-work-tree 2>$null)) {
  throw "Bukan git repo. Jalankan dari dalam repo Scary Neighbor."
}

$cli = Get-OpencodeCli
$logDir = Join-Path $ProjectRoot "loop\logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$stopAt = Get-StopAt

Write-Host "Loop start. Rounds=$Rounds Until=$($stopAt.ToString('yyyy-MM-dd HH:mm')) Agent=$Agent"
Write-Host "CLI: $cli"

$completed = 0
for ($i = 1; $i -le $Rounds; $i++) {
  if (Test-Path (Join-Path $ProjectRoot "loop\STOP")) {
    Write-Host "loop/STOP ditemukan. Berhenti."
    break
  }
  if ((Get-Date) -ge $stopAt) {
    Write-Host "Jam berhenti tercapai. Berhenti."
    break
  }
  $statePath = Join-Path $ProjectRoot "loop\STATE.md"
  if ((Test-Path $statePath) -and (Select-String -Path $statePath -Pattern "^BLOCKER: MAN" -Quiet)) {
    Write-Host "STATE.md berisi BLOCKER: MAN. Berhenti."
    break
  }

  $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
  $outLog = Join-Path $logDir "round-$stamp.out.log"
  $errLog = Join-Path $logDir "round-$stamp.err.log"

  $cliArgs = @("run", "--auto", "--agent", $Agent, "--title", "SN loop $stamp")
  if ($Model) { $cliArgs += @("--model", $Model) }
  $cliArgs += $Prompt

  Write-Host "[$(Get-Date -Format 'HH:mm')] Round driver $i/$Rounds mulai."
  $proc = Start-Process -FilePath $cli -ArgumentList $cliArgs -WorkingDirectory $ProjectRoot `
    -RedirectStandardOutput $outLog -RedirectStandardError $errLog -PassThru -NoNewWindow

  $timeoutMs = $MaxMinutesPerRound * 60 * 1000
  if (-not $proc.WaitForExit($timeoutMs)) {
    Write-Host "Timeout $MaxMinutesPerRound menit. Hentikan proses."
    Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
    Add-Content -Path $statePath -Value "- Timeout pada round driver $i ($stamp). Periksa $outLog."
  }
  $completed++

  $ErrorActionPreference = "Continue"
  git add -A 2>&1 | Out-Null
  $dirty = git status --porcelain
  if ($dirty) {
    $lastRound = Get-ChildItem (Join-Path $ProjectRoot "loop\rounds") -Filter "round-*.md" -ErrorAction SilentlyContinue |
      Sort-Object Name | Select-Object -Last 1
    $label = if ($lastRound) { $lastRound.BaseName } else { "driver-$stamp" }
    git commit -m "loop: $label" 2>&1 | Out-Null
    if ($Push) {
      git push origin main 2>&1 | ForEach-Object { Write-Host $_ }
      if ($LASTEXITCODE -ne 0) { Write-Host "Peringatan: push gagal. Commit tetap lokal." }
    }
  } else {
    Write-Host "Tidak ada perubahan untuk di-commit."
  }
  $ErrorActionPreference = "Stop"

  Write-Host "[$(Get-Date -Format 'HH:mm')] Round driver $i selesai. Log: $outLog"
}

Write-Host "Loop selesai. $completed putaran dijalankan."

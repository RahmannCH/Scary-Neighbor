param(
  [int]$Rounds = 100,
  [string]$UntilHour = "",
  [bool]$Push = $true,
  [int]$MaxMinutesPerRound = 90,
  [string]$Model = "",
  [string]$Agent = "sn-orchestrator",
  [string]$Prompt = "Jalankan satu putaran loop penuh sesuai loop/LOOP_CONTRACT.md."
)

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot
$ErrorActionPreference = "Continue"

function Get-OpencodeCli {
  $desktop = Join-Path $env:LOCALAPPDATA "Programs\@opencodedesktop\resources\opencode-cli.exe"
  if (Test-Path $desktop) { return $desktop }
  throw "opencode CLI tidak ditemukan. Install opencode atau arahkan path secara manual."
}

if (-not (git rev-parse --is-inside-work-tree 2>$null)) {
  throw "Bukan git repo. Jalankan dari dalam repo Scary Neighbor."
}

$lockPath = Join-Path $ProjectRoot "loop\driver.lock"
$heartbeatPath = Join-Path $ProjectRoot "loop\heartbeat.json"

if (Test-Path $lockPath) {
  $lockPid = (Get-Content $lockPath -ErrorAction SilentlyContinue | Select-Object -First 1)
  $holder = if ($lockPid) { Get-Process -Id ([int]$lockPid) -ErrorAction SilentlyContinue } else { $null }
  if ($holder) {
    throw "Driver lain masih jalan (PID $lockPid). Hentikan dulu atau hapus loop/driver.lock bila proses mati."
  }
  Write-Host "Lockfile basi dari PID $lockPid, pemilik sudah mati. Lanjut."
}

$stopAt = $null
if ($UntilHour) {
  $parts = $UntilHour.Split(":")
  $hm = New-TimeSpan -Hours ([int]$parts[0]) -Minutes ([int]$parts[1])
  $stopAt = (Get-Date).Date + $hm
  if ((Get-Date) -ge $stopAt) { $stopAt = $stopAt.AddDays(1) }
}

$myPid = $PID
Set-Content -Path $lockPath -Value $myPid
$cli = Get-OpencodeCli
$logDir = Join-Path $ProjectRoot "loop\logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

function Write-Heartbeat([string]$status, [int]$round, [string]$detail) {
  $beat = [ordered]@{
    pid = $myPid
    round = $round
    status = $status
    detail = $detail
    updatedAt = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
  } | ConvertTo-Json -Compress
  Set-Content -Path $heartbeatPath -Value $beat
}

Write-Heartbeat "starting" 0 "driver launched"
Write-Host "Loop start. PID=$myPid Rounds=$Rounds Until=$(if ($stopAt) { $stopAt.ToString('yyyy-MM-dd HH:mm') } else { 'tanpa batas jam' }) Agent=$Agent"
Write-Host "CLI: $cli"

$completed = 0
try {
  for ($i = 1; $i -le $Rounds; $i++) {
    if (Test-Path (Join-Path $ProjectRoot "loop\STOP")) {
      Write-Heartbeat "stopped" $i "loop/STOP sentinel"
      Write-Host "loop/STOP ditemukan. Berhenti."
      break
    }
    if ($stopAt -and (Get-Date) -ge $stopAt) {
      Write-Heartbeat "stopped" $i "until hour reached"
      Write-Host "Jam berhenti tercapai. Berhenti."
      break
    }
    $statePath = Join-Path $ProjectRoot "loop\STATE.md"
    if ((Test-Path $statePath) -and (Select-String -Path $statePath -Pattern "^BLOCKER: MAN" -Quiet)) {
      Write-Heartbeat "stopped" $i "BLOCKER MAN in STATE.md"
      Write-Host "STATE.md berisi BLOCKER: MAN. Berhenti."
      break
    }

    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $outLog = Join-Path $logDir "round-$stamp.out.log"
    $errLog = Join-Path $logDir "round-$stamp.err.log"

    $cliArgs = @("run", "--auto", "--agent", $Agent, "--title", "SN loop $stamp")
    if ($Model) { $cliArgs += @("--model", $Model) }
    $cliArgs += $Prompt

    Write-Heartbeat "running" $i "round $stamp"
    Write-Host "[$(Get-Date -Format 'HH:mm')] Round driver $i/$Rounds mulai."
    $proc = Start-Process -FilePath $cli -ArgumentList $cliArgs -WorkingDirectory $ProjectRoot `
      -RedirectStandardOutput $outLog -RedirectStandardError $errLog -PassThru -NoNewWindow

    # Watchdog: poll instead of waiting on a single WaitForExit call.
    # A hung opencode-cli process can otherwise sit idle far past the timeout.
    # Heartbeat refreshes every 30s so a frozen file is provably a frozen round.
    $startedAt = Get-Date
    $deadline = $startedAt.AddMinutes($MaxMinutesPerRound)
    $lastBeat = $startedAt
    $hung = $false
    while (-not $proc.HasExited) {
      if ((Get-Date) -ge $deadline) {
        $hung = $true
        break
      }
      if (((Get-Date) - $lastBeat).TotalSeconds -ge 30) {
        $elapsed = [int]((Get-Date) - $startedAt).TotalMinutes
        $cpu = 0
        try { $cpu = [math]::Round((Get-Process -Id $proc.Id -ErrorAction Stop).CPU, 1) } catch { $cpu = -1 }
        Write-Heartbeat "running" $i "round $stamp elapsed ${elapsed}m cpu ${cpu}s"
        $lastBeat = Get-Date
      }
      Start-Sleep -Seconds 5
    }

    if ($hung) {
      Write-Host "Timeout $MaxMinutesPerRound menit. Hentikan process tree."
      & taskkill /PID $proc.Id /T /F 2>&1 | Out-Null
      $proc.WaitForExit(10000) | Out-Null
      Add-Content -Path $statePath -Value "- Timeout pada round driver $i ($stamp). Periksa $outLog."
    } elseif ($proc.ExitCode -ne 0) {
      Write-Host "Peringatan: round driver $i exit code $($proc.ExitCode)."
    }
    $completed++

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

    Write-Heartbeat "running" $i "round $stamp done"
    Write-Host "[$(Get-Date -Format 'HH:mm')] Round driver $i selesai. Log: $outLog"
  }
} finally {
  Remove-Item $lockPath -Force -ErrorAction SilentlyContinue
  Write-Heartbeat "exited" $completed "driver finished"
  Write-Host "Loop selesai. $completed putaran dijalankan."
}

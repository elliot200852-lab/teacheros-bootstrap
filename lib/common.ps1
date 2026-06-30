# lib/common.ps1 — 共用工具函式（log / 詢問 / 冪等安裝）
# 由 run.ps1 與 layers/*.ps1 以 dot-source 載入。

$ErrorActionPreference = "Stop"

function Write-Info  ($m) { Write-Host "  $m" -ForegroundColor Cyan }
function Write-OK    ($m) { Write-Host "[OK] $m" -ForegroundColor Green }
function Write-Warn2 ($m) { Write-Host "[!!] $m" -ForegroundColor Yellow }
function Write-Err2  ($m) { Write-Host "[XX] $m" -ForegroundColor Red }
function Write-Step  ($m) { Write-Host "`n-- $m ------------------------------" -ForegroundColor Cyan }

function Is-DryRun { return ($env:TOS_DRYRUN -eq "1") }
function Test-NonInteractive { return (($env:TOS_NONINTERACTIVE -eq "1") -or (Is-DryRun)) }

function Ask-Value($prompt, $default = "") {
  if (Test-NonInteractive) { return $default }
  if ($default) { $r = Read-Host "$prompt [$default]"; if ([string]::IsNullOrWhiteSpace($r)) { return $default }; return $r }
  return (Read-Host $prompt)
}

function Confirm-Yes($prompt) {
  if (Test-NonInteractive) { return $true }
  $r = Read-Host "$prompt [Y/n]"
  if ([string]::IsNullOrWhiteSpace($r)) { return $true }
  return ($r -notmatch '^[Nn]')
}

function Have($cmd) { return [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

# 跑指令並回報；失敗不中斷整體（優雅降級）。dry-run 時只印不跑。
# 注意：不回傳布林值，避免在呼叫端被當成輸出印出多餘的 True/False。
function Run-Soft($cmd) {
  if (Is-DryRun) { Write-Host "  [dry-run] $cmd" -ForegroundColor DarkGray; return }
  Write-Info "→ $cmd"
  try { Invoke-Expression $cmd }
  catch { Write-Warn2 "指令失敗（略過）：$cmd" }
}

# winget 安裝（自動 fallback 到 scoop）
function Install-Win($wingetId, $scoopName = $null) {
  if (Have winget) {
    Run-Soft "winget install --id $wingetId -e --accept-source-agreements --accept-package-agreements"
  } elseif ($scoopName -and (Have scoop)) {
    Run-Soft "scoop install $scoopName"
  } else {
    Write-Warn2 "找不到 winget 或 scoop，無法自動安裝 $wingetId"
    return $false
  }
}

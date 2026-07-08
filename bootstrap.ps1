# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# TeacherOS Bootstrap — Windows 一行入口（irm | iex 安全）
#
#   irm https://raw.githubusercontent.com/elliot200852-lab/teacheros-bootstrap/main/bootstrap.ps1 | iex
#
# 自給自足：用 irm|iex 執行時本機沒有檔案，所以只做最小事：
# 確保 git → clone 本 repo → 交棒給 run.ps1（在同一個 PowerShell session 內）。
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
$ErrorActionPreference = "Stop"
# 讓本 session（含之後呼叫磁碟上的 run.ps1）不被 PS 5.1 預設 Restricted 擋死
try { Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force } catch {}

$RepoUrl = "https://github.com/elliot200852-lab/teacheros-bootstrap.git"
$Dest = if ($env:TOS_BOOTSTRAP_DIR) { $env:TOS_BOOTSTRAP_DIR } else { Join-Path $HOME ".teacheros-bootstrap" }

Write-Host ""
Write-Host "  ============================================"
Write-Host "    TeacherOS Bootstrap"
Write-Host "  ============================================"
Write-Host ""

# ── 確保 git（clone 本 repo 的前提）──────────────────────────
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Write-Host "  未偵測到 git，正在安裝…"
  if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements
    $env:Path += ";$env:ProgramFiles\Git\cmd"
  } else {
    Write-Host "  找不到 winget。請先安裝 Git for Windows：https://git-scm.com/download/win"
    return
  }
}

# ── clone 或更新本 bootstrap repo ────────────────────────────
if (Test-Path (Join-Path $Dest ".git")) {
  Write-Host "  更新既有 bootstrap：$Dest"
  git -C $Dest pull --ff-only origin main
} else {
  Write-Host "  下載 bootstrap → $Dest"
  git clone --depth 1 $RepoUrl $Dest
}

Write-Host ""
# 在同一個 session 內執行 run.ps1（沿用目前 PowerShell，5.1 / 7 皆可）
& (Join-Path $Dest "run.ps1") @args

# lib/detect-os.ps1 — 偵測 OS / 套件管理器（Windows 主路徑）
# 設定全域：$TOS_OS、$TOS_PKG、$TOS_ARCH

function Detect-OS {
  if ($env:TOS_FORCE_OS) { $global:TOS_OS = $env:TOS_FORCE_OS; $global:TOS_ARCH = $env:PROCESSOR_ARCHITECTURE; return }
  if ($IsWindows -or $env:OS -eq "Windows_NT") { $global:TOS_OS = "windows" }
  elseif ($IsMacOS) { $global:TOS_OS = "macos" }
  elseif ($IsLinux) { $global:TOS_OS = "linux" }
  else { $global:TOS_OS = "unknown" }
  $global:TOS_ARCH = $env:PROCESSOR_ARCHITECTURE
}

function Ensure-PkgManager {
  if ($global:TOS_OS -ne "windows") {
    Write-Warn2 "run.ps1 僅供 Windows；其他系統請改用 run.sh"
    return
  }
  if (Is-DryRun -and -not (Have winget)) {
    $global:TOS_PKG = "winget"
    Write-Host "  [dry-run] 預設套件管理器：winget（實機若缺則自動退回 scoop）" -ForegroundColor DarkGray
    return
  }
  if (Have winget) {
    $global:TOS_PKG = "winget"
    Write-OK "套件管理器：winget"
  } elseif (Have scoop) {
    $global:TOS_PKG = "scoop"
    Write-OK "套件管理器：scoop"
  } else {
    Write-Warn2 "未偵測到 winget。Windows 10 1709+/11 應內建；嘗試安裝 scoop 作為後備…"
    try {
      Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
      Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
      $global:TOS_PKG = "scoop"
    } catch {
      Write-Err2 "winget 與 scoop 都無法使用，請先更新「應用程式安裝程式」(App Installer) 後重試。"
      $global:TOS_PKG = "none"
    }
  }
}

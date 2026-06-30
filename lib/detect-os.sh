#!/usr/bin/env bash
# lib/detect-os.sh — 偵測 OS / arch / WSL，並引導套件管理器
# 匯出：TOS_OS (macos|linux|windows)、TOS_ARCH、TOS_IS_WSL、TOS_PKG (brew|apt|winget|scoop)

detect_os() {
  # 測試／dry-run 可用 TOS_FORCE_OS=windows|macos|linux 強制
  if [ -n "${TOS_FORCE_OS:-}" ]; then
    TOS_OS="$TOS_FORCE_OS"; TOS_ARCH="$(uname -m 2>/dev/null || echo unknown)"; TOS_IS_WSL=0
    export TOS_OS TOS_ARCH TOS_IS_WSL; return
  fi
  local sys; sys="$(uname -s 2>/dev/null || echo unknown)"
  TOS_IS_WSL=0
  case "$sys" in
    Darwin) TOS_OS="macos" ;;
    Linux)
      TOS_OS="linux"
      if grep -qi microsoft /proc/version 2>/dev/null; then TOS_IS_WSL=1; fi
      ;;
    MINGW*|MSYS*|CYGWIN*) TOS_OS="windows" ;;
    *) TOS_OS="unknown" ;;
  esac
  TOS_ARCH="$(uname -m 2>/dev/null || echo unknown)"
  export TOS_OS TOS_ARCH TOS_IS_WSL
}

# 確保有可用的套件管理器；macOS 無 brew 時自動安裝 Homebrew
ensure_pkg_manager() {
  case "$TOS_OS" in
    macos)
      if ! have brew; then
        if is_dryrun; then
          run_soft '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
        else
          info "未偵測到 Homebrew，正在安裝（macOS 套件管理器）…"
          /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/null
          # 將 brew 加入當前 shell PATH（Apple Silicon / Intel 路徑不同）
          if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"; fi
          if [ -x /usr/local/bin/brew ]; then eval "$(/usr/local/bin/brew shellenv)"; fi
        fi
      fi
      TOS_PKG="brew"
      ;;
    linux)
      if have apt-get; then TOS_PKG="apt"; else TOS_PKG="unknown"; fi
      ;;
    windows)
      # 在 git-bash 內，winget/scoop 多半是 Windows 端的 PATH
      if have winget; then TOS_PKG="winget"
      elif have scoop; then TOS_PKG="scoop"
      else TOS_PKG="winget"; fi   # 預設 winget；run.ps1 才是 Windows 主路徑
      ;;
    *) TOS_PKG="unknown" ;;
  esac
  export TOS_PKG
}

#!/usr/bin/env bash
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# TeacherOS Bootstrap — macOS / Linux 一行入口（curl | bash 安全）
#
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/elliot200852-lab/teacheros-bootstrap/main/bootstrap.sh)"
#
# 這支腳本「自給自足」：用 curl 直接執行時本機沒有任何檔案，
# 所以它只做最小事：確保 git → clone 本 repo → 交棒給 run.sh。
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
set -euo pipefail

REPO_URL="https://github.com/elliot200852-lab/teacheros-bootstrap.git"
DEST="${TOS_BOOTSTRAP_DIR:-$HOME/.teacheros-bootstrap}"

echo ""
echo "  ════════════════════════════════════════════"
echo "    TeacherOS Bootstrap"
echo "  ════════════════════════════════════════════"
echo ""

sys="$(uname -s 2>/dev/null || echo unknown)"

# ── 確保 git 存在（clone 本 repo 的前提）──────────────────────
if ! command -v git >/dev/null 2>&1; then
  echo "  未偵測到 git，正在安裝…"
  if [ "$sys" = "Darwin" ]; then
    if ! command -v brew >/dev/null 2>&1; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/null
      [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
      [ -x /usr/local/bin/brew ]   && eval "$(/usr/local/bin/brew shellenv)"
    fi
    brew install git
  elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y git
  else
    echo "  請先安裝 git 後重試：https://git-scm.com/downloads"
    exit 1
  fi
elif ! git --version >/dev/null 2>&1; then
  # git 指令存在但無法執行 → macOS Xcode 命令列工具尚未真正安裝（stub）
  echo "  注意：偵測到 git 但無法執行，macOS 可能尚未安裝「命令列開發者工具」。"
  echo "  螢幕會跳出「安裝命令列開發者工具」視窗，請按「安裝」並等它完成後，重新執行本指令。"
fi

# ── clone 或更新本 bootstrap repo ────────────────────────────
if [ -d "$DEST/.git" ]; then
  echo "  更新既有 bootstrap：$DEST"
  git -C "$DEST" pull --ff-only origin main || true
else
  echo "  下載 bootstrap → $DEST"
  git clone --depth 1 "$REPO_URL" "$DEST"
fi

echo ""
exec bash "$DEST/run.sh" "$@"

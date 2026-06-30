#!/usr/bin/env bash
# lib/common.sh — 共用工具函式（log / 詢問 / 冪等安裝）
# 由 run.sh 與 layers/*.sh 以 `source` 載入。

set -uo pipefail

# ── 顏色與 log ───────────────────────────────────────────────
if [ -t 1 ]; then
  C_OK=$'\033[0;32m'; C_WARN=$'\033[0;33m'; C_ERR=$'\033[0;31m'
  C_INFO=$'\033[0;36m'; C_DIM=$'\033[0;90m'; C_RST=$'\033[0m'
else
  C_OK=""; C_WARN=""; C_ERR=""; C_INFO=""; C_DIM=""; C_RST=""
fi

log()   { printf "%s\n" "$*"; }
info()  { printf "%s  %s%s\n" "$C_INFO" "$*" "$C_RST"; }
ok()    { printf "%s[OK]%s %s\n" "$C_OK" "$C_RST" "$*"; }
warn()  { printf "%s[!!]%s %s\n" "$C_WARN" "$C_RST" "$*"; }
err()   { printf "%s[XX]%s %s\n" "$C_ERR" "$C_RST" "$*" >&2; }
step()  { printf "\n%s── %s ──────────────────────────────%s\n" "$C_INFO" "$*" "$C_RST"; }

# ── 非互動模式（AI / CI 可設 TOS_NONINTERACTIVE=1；dry-run 一律非互動）──
is_noninteractive() { [ "${TOS_NONINTERACTIVE:-0}" = "1" ] || [ "${TOS_DRYRUN:-0}" = "1" ]; }

# ask "問題" "預設值" → echo 回答（非互動時回預設）
ask() {
  local prompt="$1" default="${2:-}" reply
  if is_noninteractive; then printf "%s" "$default"; return; fi
  if [ -n "$default" ]; then
    read -r -p "$prompt [$default] " reply || true
    printf "%s" "${reply:-$default}"
  else
    read -r -p "$prompt " reply || true
    printf "%s" "$reply"
  fi
}

# confirm "問題" → 0=yes 1=no（非互動時預設 yes）
confirm() {
  local prompt="$1" reply
  if is_noninteractive; then return 0; fi
  read -r -p "$prompt [Y/n] " reply || true
  case "${reply:-Y}" in [Nn]*) return 1;; *) return 0;; esac
}

have() { command -v "$1" >/dev/null 2>&1; }

is_dryrun() { [ "${TOS_DRYRUN:-0}" = "1" ]; }

# 跑指令並回報；失敗不中斷整體（優雅降級）。dry-run 時只印不跑。
run_soft() {
  if is_dryrun; then printf "  %s[dry-run]%s %s\n" "$C_DIM" "$C_RST" "$*"; return 0; fi
  info "→ $*"
  if eval "$*"; then return 0; else warn "指令失敗（略過）：$*"; return 1; fi
}

#!/usr/bin/env bash
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# TeacherOS Bootstrap — 主流程（macOS / Linux）
# 由 bootstrap.sh clone 後呼叫；也可在 clone 後直接： bash run.sh [--dry-run]
#
#   --dry-run         只印出每一步會做什麼，不實際安裝/clone/登入
#   --no-interactive  全程用預設值，不發問（AI / CI 用）
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
set -uo pipefail

TOS_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export TOS_HOME
TOS_CLONE_FAILED=0      # layer 30 clone 失敗會設 1；結尾據此分支

for arg in "$@"; do
  case "$arg" in
    --dry-run)        export TOS_DRYRUN=1 ;;
    --no-interactive) export TOS_NONINTERACTIVE=1 ;;
    --help|-h)
      echo "用法：bash run.sh [--dry-run] [--no-interactive]"; exit 0 ;;
  esac
done

source "$TOS_HOME/lib/common.sh"
source "$TOS_HOME/lib/detect-os.sh"

detect_os
is_dryrun && warn "DRY-RUN 模式：以下只是「會執行的指令」，不會真的動到系統。"
step "TeacherOS Bootstrap — 偵測到 ${TOS_OS}（${TOS_ARCH}）$([ "$TOS_IS_WSL" = 1 ] && echo ' · WSL')"
ensure_pkg_manager
ok "套件管理器：$TOS_PKG"

# 依序載入各層（每層是一個函式，共用 common.sh 環境）
source "$TOS_HOME/layers/10-base-tools.sh"
source "$TOS_HOME/layers/20-github-access.sh"
source "$TOS_HOME/layers/25-choose-ai.sh"
source "$TOS_HOME/layers/30-clone-teacheros.sh"
source "$TOS_HOME/layers/40-enter-workspace.sh"
source "$TOS_HOME/layers/90-gws-optional.sh"

install_base_tools          # Layer 10：基礎工具（最新版）
setup_github_access         # Layer 20：git 身份 + gh 登入（HTTPS）
choose_ai_and_install       # Layer 25：選 AI 並安裝（Claude/Codex/Antigravity/手動）
clone_teacheros             # Layer 30：clone 私有 THOS 到指定位置
enter_workspace             # Layer 40：切到個人分支 + 跑 THOS 內建 setup
gws_optional                # Layer 90：（最後才問）選用的 gws

# ── 結尾：dry-run 一律成功；否則依 clone 結果分支 ──────────────
if is_dryrun; then
  step "完成（DRY-RUN）"
  ok "以上為 dry-run，未實際變更系統。"
  echo ""
  exit 0
fi

if [ "${TOS_CLONE_FAILED:-0}" = "1" ]; then
  step "尚未完成"
  err "TeacherOS 尚未成功下載，安裝未完成。"
  echo ""
  echo "  最可能原因：還沒接受 GitHub 協作者邀請。"
  echo "    1. 登入 GitHub（用管理員登記給你的帳號）"
  echo "    2. 打開 https://github.com/elliot200852-lab/waldorf-teacher-os/invitations 按 Accept"
  echo "    3. 重新執行本安裝指令"
  echo ""
  exit 1
fi

step "完成"
ok "TeacherOS 已就緒。"
echo ""
echo "  下一步："
echo "    1. cd \"${THOS_DIR:-\$HOME/TeacherOS/waldorf-teacher-os}\""
echo "    2. 開啟你的 AI 工具（${AI_CHOICE:-你選的 AI}），對它說「開工」"
echo "    3. 系統會自動載入你的 workspace，你就能開始工作了。"
echo ""
exit 0

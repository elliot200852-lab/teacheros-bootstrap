#!/usr/bin/env bash
# Layer 25 — 選擇 AI 工具並安裝（Claude Code / Codex / Antigravity / 手動）
# THOS repo 內已有 CLAUDE.md / AGENTS.md / GEMINI.md，clone 後各 AI 自動讀得懂。

choose_ai_and_install() {
  step "Layer 25 — 選擇你的 AI 工具"
  echo "    1) Claude Code   （給 Claude 使用者）"
  echo "    2) Codex         （給 ChatGPT 使用者）"
  echo "    3) Antigravity   （給 Gemini 使用者）"
  echo "    4) 不指定 / 純手動（只裝環境，AI 日後自己選）"
  echo ""
  local c; c="$(ask '請輸入 1-4：' '1')"
  case "$c" in
    2) AI_CHOICE="codex" ;;
    3) AI_CHOICE="antigravity" ;;
    4) AI_CHOICE="manual" ;;
    *) AI_CHOICE="claude-code" ;;
  esac
  export AI_CHOICE
  ok "已選擇：$AI_CHOICE"

  if [ "$AI_CHOICE" = "manual" ]; then
    info "略過 AI 工具安裝。日後重跑 bootstrap 即可選裝。"
    return
  fi

  local installer="$TOS_HOME/ai-agents/$AI_CHOICE/install.sh"
  if [ -f "$installer" ]; then
    # shellcheck disable=SC1090
    source "$installer"
    install_agent
  else
    warn "找不到 $AI_CHOICE 的安裝腳本：$installer"
  fi
}

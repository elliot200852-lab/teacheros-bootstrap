#!/usr/bin/env bash
# Claude Code 安裝器（給 Claude 使用者）。由 layers/25 以 source 載入後呼叫 install_agent。
install_agent() {
  step "安裝 Claude Code（Anthropic · 給 Claude 使用者）"
  if have claude && ! is_dryrun; then
    ok "Claude Code 已安裝：$(claude --version 2>/dev/null | head -1)"
  else
    info "安裝 Claude Code（官方安裝器，最新版）…"
    run_soft "curl -fsSL https://claude.ai/install.sh | bash"
    info "（若官方安裝器失敗，可改用： npm install -g @anthropic-ai/claude-code）"
  fi
  info "首次啟動會用瀏覽器登入： claude"

  if confirm "要幫 Claude Code 加上 GitHub MCP 嗎？（選用；gh CLI 已能滿足大多數 GitHub 操作）"; then
    run_soft "claude mcp add github -- npx -y @modelcontextprotocol/server-github"
    info "GitHub MCP 需要一組 token；首次使用依提示設定 GITHUB_PERSONAL_ACCESS_TOKEN（可用 gh auth token 取得）。"
  fi
  ok "Claude Code 完成。clone THOS 後，repo 內的 CLAUDE.md / AI_HANDOFF.md 會自動生效。"
}

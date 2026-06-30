#!/usr/bin/env bash
# OpenAI Codex CLI 安裝器（給 ChatGPT 使用者）。由 layers/25 source 後呼叫 install_agent。
install_agent() {
  step "安裝 OpenAI Codex CLI（給 ChatGPT 使用者）"
  if have codex && ! is_dryrun; then
    ok "Codex 已安裝：$(codex --version 2>/dev/null | head -1)"
  else
    info "安裝 Codex CLI（npm，最新版）…"
    run_soft "npm install -g @openai/codex"
    [ "$TOS_OS" = "macos" ] && info "（macOS 亦可： brew install codex）"
  fi
  info "登入： codex（依提示用 ChatGPT 帳號或 OpenAI API key）"
  info "GitHub MCP（選用）：在 ~/.codex/config.toml 加 [mcp_servers.github]，指向 @modelcontextprotocol/server-github。"
  ok "Codex 完成。clone THOS 後，repo 內的 AGENTS.md 會自動生效。"
}

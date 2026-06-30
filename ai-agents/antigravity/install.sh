#!/usr/bin/env bash
# Google Antigravity 安裝器（給 Gemini 使用者）。桌面 App，非 CLI。
install_agent() {
  step "安裝 Google Antigravity（Gemini agentic IDE · 給 Gemini 使用者）"
  info "Antigravity 是桌面 App（非 CLI），無法用 npm 安裝。"
  case "$TOS_OS" in
    macos) run_soft "brew install --cask antigravity || open https://antigravity.google/" ;;
    linux) run_soft "xdg-open https://antigravity.google/ || true" ;;
    *)     run_soft "open https://antigravity.google/ || true" ;;
  esac
  info "若套件庫沒有，請到 https://antigravity.google/ 手動下載安裝。"
  info "安裝後在 Antigravity App 內用 Google 帳號登入。"
  ok "Antigravity 指引完成。clone THOS 後，repo 內的 GEMINI.md 會自動生效。"
}

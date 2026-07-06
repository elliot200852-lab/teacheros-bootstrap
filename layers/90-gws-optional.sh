#!/usr/bin/env bash
# Layer 90 —（最後才問，選用）Google Workspace CLI（gws）
# David 拍板：留到 clone 之後再問老師要不要設定。

gws_optional() {
  step "Layer 90 —（選用）Google Workspace CLI"

  if have gws && ! is_dryrun; then
    ok "gws 已安裝：$(gws --version 2>/dev/null | head -1)"
    return
  fi

  # 非互動（但非 dry-run）一律跳過選用的 gws，不自動安裝
  if is_noninteractive && ! is_dryrun; then
    info "非互動模式：略過選用的 gws（日後想用可重跑 bootstrap）。"
    return
  fi

  echo "  gws 讓 AI 能直接操作你個人的 Gmail / Drive / Calendar / Sheets / Docs。"
  echo "  每位老師自建 GCP OAuth，與 David 的帳號完全分離。可現在裝，也可日後再說。"
  if confirm "要現在安裝 gws 嗎？（之後仍需自行建立 OAuth 並 gws auth login）"; then
    case "$TOS_OS" in
      macos) run_soft "brew install googleworkspace-cli" ;;  # 勿用 brew install gws（同名衝突）
      *)     run_soft "npm install -g @googleworkspace/cli" ;;
    esac
    info "安裝完成。接著請依 THOS 文件 ai-core/reference/gws-cli-guide.md 建立你自己的 OAuth，"
    info "然後執行： gws auth login --account 你的@gmail.com"
  else
    info "略過 gws。日後想用，重跑 bootstrap 或見 gws-cli-guide.md。"
  fi
}

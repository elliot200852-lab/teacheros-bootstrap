#!/usr/bin/env bash
# Layer 20 — GitHub 存取：設定 git 身份 + gh 登入（一律 HTTPS，永不 SSH）
# TeacherOS 規則：身份比對吃 git user.email，必須與管理員登記的一致。

setup_github_access() {
  step "Layer 20 — GitHub 存取（git 身份 + gh 登入）"

  local cur_name cur_email
  cur_name="$(git config --global user.name 2>/dev/null || true)"
  cur_email="$(git config --global user.email 2>/dev/null || true)"

  if [ -z "$cur_name" ]; then
    local n; n="$(ask '請輸入你的姓名（git 用）：' '')"
    [ -n "$n" ] && run_soft "git config --global user.name \"$n\""
  fi
  if [ -z "$cur_email" ]; then
    warn "你的 Email 必須與管理員（David）在系統登記的「完全一致」，否則無法對到你的 workspace。"
    local e; e="$(ask '請輸入你的 Email：' '')"
    [ -n "$e" ] && run_soft "git config --global user.email \"$e\""
  fi
  ok "git 身份：$(git config --global user.name 2>/dev/null || echo '（dry-run 未設定）') <$(git config --global user.email 2>/dev/null || echo '?')>"

  # gh 登入（clone 私有 THOS 必需）
  if ! is_dryrun && gh auth status >/dev/null 2>&1; then
    ok "GitHub CLI 已登入"
  else
    info "需要登入 GitHub（會開瀏覽器；TeacherOS 一律 HTTPS，永不使用 SSH 金鑰）"
    if is_noninteractive && ! is_dryrun; then
      warn "非互動模式：請稍後自行執行： gh auth login --git-protocol https --web"
    else
      run_soft "gh auth login --hostname github.com --git-protocol https --web"
    fi
  fi
}

#!/usr/bin/env bash
# Layer 40 — 進入個人 workspace：依 git email 對 acl.yaml 找分支 → checkout
#            → 跑 THOS 內建 setup/start（自動帶出 env-preset）+ 安裝 git hooks

enter_workspace() {
  step "Layer 40 — 進入你的 workspace"

  if [ ! -d "$THOS_DIR/.git" ] && ! is_dryrun; then
    warn "找不到 TeacherOS clone（${THOS_DIR}）——上一步 clone 失敗，請見上方指引；本步驟略過。"
    return
  fi

  local email branch
  email="$(git config --global user.email 2>/dev/null || true)"
  local acl="$THOS_DIR/ai-core/acl.yaml"

  if is_dryrun; then
    run_soft "python3 '$TOS_HOME/lib/find_workspace.py' '$acl' '<你的Email>'  # → 解析出 workspace 分支"
    run_soft "git -C '$THOS_DIR' checkout workspace/Teacher_<你的姓名>"
  elif [ -f "$acl" ] && [ -n "$email" ]; then
    branch="$(python3 "$TOS_HOME/lib/find_workspace.py" "$acl" "$email" 2>/dev/null || true)"
    if [ -n "$branch" ] && [ "$branch" != "main" ]; then
      info "依你的 Email（${email}）對到分支：$branch"
      run_soft "git -C '$THOS_DIR' fetch origin '$branch'"
      run_soft "git -C '$THOS_DIR' checkout '$branch' 2>/dev/null || git -C '$THOS_DIR' checkout -b '$branch' 'origin/$branch'"
      ok "已切到你的工作分支：$branch"
    elif [ "$branch" = "main" ]; then
      ok "你是管理員，留在 main。"
    else
      warn "用 $email 在 acl.yaml 找不到對應老師——可能 Email 與登記的不一致，或尚未被加入名單。先留在 main，請聯絡 David。"
    fi
  fi

  # 跑 THOS 內建環境設定（setup/start.sh，其內部再串 quick-start 用 git email 建立 environment.env）+ 裝 git hooks
  if is_dryrun; then
    run_soft "( cd '$THOS_DIR' && bash setup/start.sh )"
    run_soft "( cd '$THOS_DIR' && python3 setup/install-hooks.py )"
  else
    if [ -f "$THOS_DIR/setup/start.sh" ]; then
      info "執行 TeacherOS 內建環境檢查／設定 …"
      run_soft "( cd '$THOS_DIR' && bash setup/start.sh )"
    fi
    if [ -f "$THOS_DIR/setup/install-hooks.py" ]; then
      run_soft "( cd '$THOS_DIR' && python3 setup/install-hooks.py )"
    fi
  fi
}

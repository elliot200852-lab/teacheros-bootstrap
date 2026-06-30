#!/usr/bin/env bash
# Layer 30 — clone 私有 TeacherOS repo 到指定位置（HTTPS，靠 gh auth）

clone_teacheros() {
  step "Layer 30 — 下載 TeacherOS"

  local default_dir="${TEACHEROS_DIR:-$HOME/TeacherOS/waldorf-teacher-os}"
  THOS_DIR="$(ask '要把 TeacherOS clone 到哪裡？' "$default_dir")"
  THOS_DIR="${THOS_DIR/#\~/$HOME}"      # 展開 ~
  export THOS_DIR

  if [ -d "$THOS_DIR/.git" ] && ! is_dryrun; then
    ok "已存在，改為更新：$THOS_DIR"
    run_soft "git -C '$THOS_DIR' pull --ff-only origin main || true"
    return
  fi

  run_soft "mkdir -p '$(dirname "$THOS_DIR")'"
  # 優先用 gh（自動帶 HTTPS token）；無 gh 時退回 git clone（會跳登入）
  if have gh; then
    run_soft "gh repo clone elliot200852-lab/waldorf-teacher-os '$THOS_DIR'"
  else
    run_soft "git clone https://github.com/elliot200852-lab/waldorf-teacher-os.git '$THOS_DIR'"
  fi
  ok "TeacherOS → $THOS_DIR"
}

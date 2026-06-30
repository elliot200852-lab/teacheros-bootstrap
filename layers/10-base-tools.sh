#!/usr/bin/env bash
# Layer 10 — 基礎工具（git / python3 / node / gh / pandoc），全部裝/升到最新版
# 需要 common.sh + detect-os.sh 已 source（TOS_PKG / run_soft / ok / info）

# ensure_tool <顯示名> <檢查指令> <brew裝> <brew升> <apt裝>
ensure_tool() {
  local name="$1" check="$2" binstall="$3" bupgrade="$4" ainstall="$5"
  if eval "$check" >/dev/null 2>&1 && ! is_dryrun; then
    ok "$name 已安裝：$(eval "$check" 2>/dev/null | head -1)（嘗試升級到最新）"
    case "$TOS_PKG" in
      brew) run_soft "$bupgrade" ;;
      apt)  run_soft "$ainstall" ;;
    esac
  else
    info "安裝 ${name}（最新版）…"
    case "$TOS_PKG" in
      brew) run_soft "$binstall" ;;
      apt)  run_soft "sudo apt-get update" ; run_soft "$ainstall" ;;
      *)    warn "未知套件管理器（${TOS_PKG}），請手動安裝 ${name}" ;;
    esac
  fi
}

install_base_tools() {
  step "Layer 10 — 基礎工具（裝最新版）"

  ensure_tool "Git" "git --version" \
    "brew install git" "brew upgrade git || true" \
    "sudo apt-get install -y git"

  ensure_tool "Python 3" "python3 --version" \
    "brew install python" "brew upgrade python || true" \
    "sudo apt-get install -y python3 python3-pip"

  ensure_tool "Node.js" "node --version" \
    "brew install node" "brew upgrade node || true" \
    "sudo apt-get install -y nodejs npm"

  ensure_tool "GitHub CLI" "gh --version" \
    "brew install gh" "brew upgrade gh || true" \
    "sudo apt-get install -y gh"

  ensure_tool "Pandoc" "pandoc --version" \
    "brew install pandoc" "brew upgrade pandoc || true" \
    "sudo apt-get install -y pandoc"

  # Python 依賴（acl 解析 / THOS 腳本）
  info "Python 套件：pyyaml"
  run_soft "python3 -m pip install --user --upgrade pyyaml 2>/dev/null || python3 -m pip install --upgrade --break-system-packages pyyaml"
}

#!/usr/bin/env bash
# Layer 10 — 基礎工具（git / python3 / node / gh / pandoc / pyyaml）
# 一個工具一個步驟、一次只下載一個：每個裝完（驗證通過）才進下一個，
# 不把所有依賴一次全部塞下來（下載負擔太重、又看不出進度）。
# 需要 common.sh + detect-os.sh 已 source（TOS_PKG / run_soft / ok / info / step / warn）

TOS_BASE_TOOL_TOTAL=6   # 進度分母：git / python / node / gh / pandoc / pyyaml

# ensure_tool <序號> <顯示名> <檢查指令> <brew裝> <brew升> <apt裝>
# 一次只處理一個工具：先印步驟標題 → 下載安裝（或升級）→ 立即驗證，
# 確認這一個好了才回主流程進下一個下載。
ensure_tool() {
  local idx="$1" name="$2" check="$3" binstall="$4" bupgrade="$5" ainstall="$6"
  step "基礎工具 [${idx}/${TOS_BASE_TOOL_TOTAL}] — ${name}"

  if eval "$check" >/dev/null 2>&1 && ! is_dryrun; then
    ok "$name 已安裝：$(eval "$check" 2>/dev/null | head -1)（嘗試升級到最新）"
    case "$TOS_PKG" in
      brew) run_soft "$bupgrade" ;;
      apt)  run_soft "$ainstall" ;;
    esac
  else
    info "下載並安裝 ${name}（最新版）…"
    case "$TOS_PKG" in
      brew) run_soft "$binstall" ;;
      apt)  run_soft "sudo apt-get update" ; run_soft "$ainstall" ;;
      *)    warn "未知套件管理器（${TOS_PKG}），請手動安裝 ${name}" ;;
    esac
  fi

  # 裝完立即驗證：確認這一個就緒，才進下一個下載（真正「一次一個」）。
  if ! is_dryrun; then
    if eval "$check" >/dev/null 2>&1; then
      ok "${name} 就緒。"
    else
      warn "${name} 安裝後仍偵測不到（可能需重開終端機刷新 PATH）；先繼續下一個。"
    fi
  fi
}

install_base_tools() {
  step "Layer 10 — 基礎工具（一個一個裝，一次只下載一個）"
  info "共 ${TOS_BASE_TOOL_TOTAL} 個依賴工具，會逐一下載安裝，不會一次全部塞下來。"

  ensure_tool 1 "Git" "git --version" \
    "brew install git" "brew upgrade git || true" \
    "sudo apt-get install -y git"

  ensure_tool 2 "Python 3" "python3 --version" \
    "brew install python" "brew upgrade python || true" \
    "sudo apt-get install -y python3 python3-pip"

  ensure_tool 3 "Node.js" "node --version" \
    "brew install node" "brew upgrade node || true" \
    "sudo apt-get install -y nodejs npm"

  ensure_tool 4 "GitHub CLI" "gh --version" \
    "brew install gh" "brew upgrade gh || true" \
    "sudo apt-get install -y gh"

  ensure_tool 5 "Pandoc" "pandoc --version" \
    "brew install pandoc" "brew upgrade pandoc || true" \
    "sudo apt-get install -y pandoc"

  # 第 6 個：Python 依賴 pyyaml（acl 解析 / THOS 腳本）——同樣自成一步，最後才下載。
  step "基礎工具 [6/${TOS_BASE_TOOL_TOTAL}] — Python 套件 pyyaml"
  info "下載並安裝 pyyaml…"
  run_soft "python3 -m pip install --user --upgrade pyyaml 2>/dev/null || python3 -m pip install --upgrade --break-system-packages pyyaml"
}

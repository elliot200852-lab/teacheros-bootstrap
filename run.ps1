# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# TeacherOS Bootstrap — 主流程（Windows）
# 由 bootstrap.ps1 clone 後呼叫；也可在 clone 後直接： .\run.ps1 [-DryRun]
#
#   -DryRun          只印出每一步會做什麼，不實際安裝/clone/登入
#   -NoInteractive   全程用預設值，不發問（AI / CI 用）
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
param(
  [switch]$DryRun,
  [switch]$NoInteractive
)
$ErrorActionPreference = "Stop"
if ($DryRun)        { $env:TOS_DRYRUN = "1" }
if ($NoInteractive) { $env:TOS_NONINTERACTIVE = "1" }

. (Join-Path $PSScriptRoot "lib\common.ps1")
. (Join-Path $PSScriptRoot "lib\detect-os.ps1")

$script:CloneOk = $false   # Layer 30 clone 成功才設 true；結尾據此分支

# winget/scoop 裝完的 PATH 變更只對新 session 生效；同 session 內要手動刷新 PATH
function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
}

# 偵測「真 Python」：全新 Win10/11 內建 Microsoft Store 的 python.exe stub，
# 落在 \WindowsApps\，Get-Command 找得到但一執行就彈 Store 視窗、根本不是 Python。
# 通用 Have python 會被它誤判為已安裝 → 跳過安裝 → 之後 python -m pip 靜默失敗。
# 故：python 指令存在且來源不在 \WindowsApps\ 才算真的裝好。
function Have-RealPython {
  $c = Get-Command python -ErrorAction SilentlyContinue
  return [bool]($c -and $c.Source -and ($c.Source -notlike "*\WindowsApps\*"))
}

Detect-OS
if (Is-DryRun) { Write-Warn2 "DRY-RUN 模式：以下只是「會執行的指令」，不會真的動到系統。" }
Write-Step "TeacherOS Bootstrap — 偵測到 $global:TOS_OS"
Ensure-PkgManager

# ── Layer 10：基礎工具（一個一個裝，一次只下載一個）──────────
# 共 6 個依賴：git / python / node / gh / pandoc / pyyaml；逐一下載、裝完驗證才進下一個。
$global:TOS_BASE_TOOL_TOTAL = 6

function Ensure-Tool-Win($idx, $name, $cmd, $wingetId, $scoopName = $null) {
  Write-Step "基礎工具 [$idx/$global:TOS_BASE_TOOL_TOTAL] — $name"
  if ((Have $cmd) -and -not (Is-DryRun)) {
    Write-OK "$name 已安裝（嘗試升級到最新）"
    if (Get-Command winget -ErrorAction SilentlyContinue) {
      Run-Soft "winget upgrade --id $wingetId -e --accept-source-agreements --accept-package-agreements"
    }
  } else {
    Write-Info "下載並安裝 $name（最新版）…"
    if (Have winget)               { Run-Soft "winget install --id $wingetId -e --accept-source-agreements --accept-package-agreements" }
    elseif ($scoopName -and (Have scoop)) { Run-Soft "scoop install $scoopName" }
    elseif (Is-DryRun)             { Run-Soft "winget install --id $wingetId -e --accept-source-agreements --accept-package-agreements" }
    else                           { Write-Warn2 "無套件管理器，請手動安裝 $name" }
  }
  # 裝完立即驗證：確認這一個就緒，才進下一個下載（真正「一次一個」）。
  if (-not (Is-DryRun)) {
    Refresh-Path
    if (Have $cmd) { Write-OK "$name 就緒。" }
    else           { Write-Warn2 "$name 安裝後仍偵測不到（可能需重開終端機刷新 PATH）；先繼續下一個。" }
  }
}

# Python 要特別處理：不能用通用 Have python（會被 WindowsApps stub 騙過）。
# 用 Have-RealPython 判斷真安裝；stub 或未裝一律走安裝路徑（與 Ensure-Tool-Win 同機制、冪等）。
function Ensure-Python-Win {
  Write-Step "基礎工具 [2/$global:TOS_BASE_TOOL_TOTAL] — Python 3"
  if (Is-DryRun) {
    Write-Info "下載並安裝 Python 3（最新版）…"
    Run-Soft "winget install --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements"
    return
  }
  if (Have-RealPython) {
    Write-OK "Python 3 已安裝（嘗試升級到最新）"
    if (Have winget) {
      Run-Soft "winget upgrade --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements"
    }
    return
  }
  if (Have python) { Write-Warn2 "偵測到 Microsoft Store 的 python.exe stub（非真 Python），改安裝真正的 Python 3。" }
  Write-Info "下載並安裝 Python 3（最新版）…"
  if (Have winget)    { Run-Soft "winget install --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements" }
  elseif (Have scoop) { Run-Soft "scoop install python" }
  else                { Write-Warn2 "無套件管理器，請手動安裝 Python 3：https://www.python.org/downloads/" }
  Refresh-Path
  if (-not (Have-RealPython)) {
    Write-Err2 "Python 安裝後仍偵測不到真 Python（Store stub 可能仍搶在 PATH 前面）。"
    Write-Warn2 "請開「設定 → 應用程式 → 進階應用程式設定 → 應用程式執行別名」關閉 python.exe / python3.exe 的別名；或手動執行 winget install --id Python.Python.3.12 -e，重開終端機後再重跑本安裝。"
  }
}

function Install-BaseTools {
  Write-Step "Layer 10 — 基礎工具（一個一個裝，一次只下載一個）"
  Write-Info "共 $global:TOS_BASE_TOOL_TOTAL 個依賴工具，會逐一下載安裝，不會一次全部塞下來。"
  Ensure-Tool-Win 1 "Git"        "git"    "Git.Git"                 "git"
  Ensure-Python-Win                                                          # [2/6]
  Ensure-Tool-Win 3 "Node.js"    "node"   "OpenJS.NodeJS.LTS"       "nodejs-lts"
  Ensure-Tool-Win 4 "GitHub CLI" "gh"     "GitHub.cli"              "gh"
  Ensure-Tool-Win 5 "Pandoc"     "pandoc" "JohnMacFarlane.Pandoc"   "pandoc"
  Refresh-Path   # 讓剛裝好的 python / gh / node 在本 session 立即可用
  # 第 6 個：pyyaml（find_workspace.py 的相依）——同樣自成一步，最後才下載。只在真 Python 可用時裝，失敗不得靜默。dry-run 照印。
  Write-Step "基礎工具 [6/$global:TOS_BASE_TOOL_TOTAL] — Python 套件 pyyaml"
  if (Is-DryRun) {
    Write-Info "下載並安裝 pyyaml…"
    Run-Soft "python -m pip install --upgrade pyyaml"
  } elseif (Have-RealPython) {
    Write-Info "下載並安裝 pyyaml…"
    Run-Soft "python -m pip install --upgrade pyyaml"
  } else {
    Write-Err2 "偵測不到可用的真 Python，略過 pyyaml 安裝——workspace 自動對應（find_workspace.py）會失敗。"
    Write-Warn2 "請依上方指引裝好真 Python 後重跑本安裝，或手動執行 python -m pip install --upgrade pyyaml。"
  }
}

# ── Layer 20：GitHub 存取 ───────────────────────────────────
function Setup-GitHubAccess {
  Write-Step "Layer 20 — GitHub 存取（git 身份 + gh 登入）"
  if (-not (git config --global user.name)) {
    $n = Ask-Value "請輸入你的姓名（git 用）："
    if ($n) { Run-Soft "git config --global user.name `"$n`"" }
  }
  if (-not (git config --global user.email)) {
    Write-Warn2 "你的 Email 必須與管理員登記的「完全一致」，否則無法對到你的 workspace。"
    $e = Ask-Value "請輸入你的 Email："
    if ($e) { Run-Soft "git config --global user.email `"$e`"" }
  }
  Write-OK "git 身份：$(git config --global user.name) <$(git config --global user.email)>"
  $logged = $false
  if (-not (Is-DryRun)) { gh auth status 2>$null; $logged = ($LASTEXITCODE -eq 0) }
  if ($logged) { Write-OK "GitHub CLI 已登入" }
  else {
    Write-Info "需要登入 GitHub（會開瀏覽器；一律 HTTPS，永不使用 SSH 金鑰）"
    Run-Soft "gh auth login --hostname github.com --git-protocol https --web"
  }
}

# ── Layer 25：選 AI 並安裝 ──────────────────────────────────
function Install-Agent-Win($choice) {
  switch ($choice) {
    "claude-code" {
      Write-Step "安裝 Claude Code（給 Claude 使用者）"
      if ((Have claude) -and -not (Is-DryRun)) { Write-OK "Claude Code 已安裝" }
      else { Run-Soft "irm https://claude.ai/install.ps1 | iex"; Write-Info "（或 npm install -g @anthropic-ai/claude-code）" }
      Refresh-Path   # 剛裝的 claude 需刷新 PATH 才找得到
      Write-Info "首次啟動瀏覽器登入： claude"
      if (Confirm-Yes "要幫 Claude Code 加上 GitHub MCP 嗎？（選用）") {
        Run-Soft "claude mcp add github -- npx -y @modelcontextprotocol/server-github"
      }
      Write-OK "Claude Code 完成。THOS 內的 CLAUDE.md 會自動生效。"
    }
    "codex" {
      Write-Step "安裝 OpenAI Codex CLI（給 ChatGPT 使用者）"
      if ((Have codex) -and -not (Is-DryRun)) { Write-OK "Codex 已安裝" }
      else { Run-Soft "npm install -g @openai/codex" }
      Refresh-Path   # 剛裝的 codex 需刷新 PATH 才找得到
      Write-Info "登入： codex（ChatGPT 帳號或 API key）"
      Write-OK "Codex 完成。THOS 內的 AGENTS.md 會自動生效。"
    }
    "antigravity" {
      Write-Step "安裝 Google Antigravity（給 Gemini 使用者）"
      Write-Info "Antigravity 是桌面 App（非 CLI）。"
      Run-Soft "winget install Google.Antigravity -e --accept-source-agreements --accept-package-agreements"
      Write-Info "若 winget 沒有此 ID，請到 https://antigravity.google/ 手動下載，並在 App 內用 Google 帳號登入。"
      Write-OK "Antigravity 指引完成。THOS 內的 GEMINI.md 會自動生效。"
    }
    "manual" { Write-Info "略過 AI 工具安裝（純手動）。" }
  }
}

function Choose-AI {
  Write-Step "Layer 25 — 選擇你的 AI 工具"
  Write-Host "    1) Claude Code   （給 Claude 使用者）"
  Write-Host "    2) Codex         （給 ChatGPT 使用者）"
  Write-Host "    3) Antigravity   （給 Gemini 使用者）"
  Write-Host "    4) 不指定 / 純手動"
  $c = Ask-Value "請輸入 1-4：" "1"
  switch ($c) {
    "2" { $global:AI_CHOICE = "codex" }
    "3" { $global:AI_CHOICE = "antigravity" }
    "4" { $global:AI_CHOICE = "manual" }
    default { $global:AI_CHOICE = "claude-code" }
  }
  Write-OK "已選擇：$global:AI_CHOICE"
  Install-Agent-Win $global:AI_CHOICE
}

# ── Layer 30：clone THOS ────────────────────────────────────
function Clone-TeacherOS {
  Write-Step "Layer 30 — 下載 TeacherOS"
  $default = if ($env:TEACHEROS_DIR) { $env:TEACHEROS_DIR } else { Join-Path $HOME "TeacherOS\waldorf-teacher-os" }
  $global:THOS_DIR = Ask-Value "要把 TeacherOS clone 到哪裡？" $default

  # dry-run：只印會做的事，不驗證結果（clone 沒真的跑）
  if (Is-DryRun) {
    Run-Soft "New-Item -ItemType Directory -Force -Path (Split-Path `"$global:THOS_DIR`") | Out-Null"
    Run-Soft "gh repo clone elliot200852-lab/waldorf-teacher-os `"$global:THOS_DIR`""
    return
  }

  if (Test-Path (Join-Path $global:THOS_DIR ".git")) {
    Write-OK "已存在，改為更新：$global:THOS_DIR"
    Run-Soft "git -C `"$global:THOS_DIR`" pull --ff-only origin main"
    $script:CloneOk = $true
    return
  }
  Run-Soft "New-Item -ItemType Directory -Force -Path (Split-Path `"$global:THOS_DIR`") | Out-Null"
  if (Have gh) { Run-Soft "gh repo clone elliot200852-lab/waldorf-teacher-os `"$global:THOS_DIR`"" }
  else { Run-Soft "git clone https://github.com/elliot200852-lab/waldorf-teacher-os.git `"$global:THOS_DIR`"" }

  # 驗證真的 clone 下來了；否則報明確指引並標記失敗（結尾據此分支）
  if (Test-Path (Join-Path $global:THOS_DIR ".git")) {
    Write-OK "TeacherOS → $global:THOS_DIR"
    $script:CloneOk = $true
  } else {
    $script:CloneOk = $false
    Write-Err2 "clone 失敗。若你已完成 gh auth login 仍看到 Repository not found，最可能是還沒接受 GitHub 協作者邀請——請登入 GitHub 後打開 https://github.com/elliot200852-lab/waldorf-teacher-os/invitations 按 Accept，然後重新執行本安裝。"
  }
}

# ── Layer 40：進入 workspace ────────────────────────────────
function Enter-Workspace {
  Write-Step "Layer 40 — 進入你的 workspace"
  $acl = Join-Path $global:THOS_DIR "ai-core\acl.yaml"
  if (Is-DryRun) {
    Run-Soft "python `"$PSScriptRoot\lib\find_workspace.py`" `"$acl`" <你的Email>"
    Run-Soft "git -C `"$global:THOS_DIR`" checkout workspace/Teacher_<你的姓名>"
  } else {
    $email = git config --global user.email
    if ((Test-Path $acl) -and $email) {
      $branch = (python "$PSScriptRoot\lib\find_workspace.py" $acl $email 2>$null)
      if ($branch -and $branch -ne "main") {
        Run-Soft "git -C `"$global:THOS_DIR`" fetch origin $branch"
        Run-Soft "git -C `"$global:THOS_DIR`" checkout $branch"
        Write-OK "已切到你的工作分支：$branch"
      } elseif ($branch -eq "main") { Write-OK "你是管理員，留在 main。" }
      else { Write-Warn2 "用 $email 在 acl.yaml 找不到對應老師（Email 不一致？）先留 main，請聯絡 David。" }
    }
  }
  if (Test-Path (Join-Path $global:THOS_DIR "setup\start.ps1")) {
    Run-Soft "Push-Location `"$global:THOS_DIR`"; .\setup\start.ps1; Pop-Location"
  }
  if (Test-Path (Join-Path $global:THOS_DIR "setup\install-hooks.py")) {
    Run-Soft "python `"$global:THOS_DIR\setup\install-hooks.py`""
  }
}

# ── Layer 90：選用 gws（最後才問）───────────────────────────
function GWS-Optional {
  Write-Step "Layer 90 —（選用）Google Workspace CLI"
  if ((Have gws) -and -not (Is-DryRun)) { Write-OK "gws 已安裝"; return }
  # 非互動（但非 dry-run）一律跳過選用的 gws，不自動安裝
  if ((Test-NonInteractive) -and -not (Is-DryRun)) {
    Write-Info "非互動模式：略過選用的 gws（日後想用可重跑 bootstrap）。"
    return
  }
  Write-Host "  gws 讓 AI 操作你的 Gmail / Drive / Calendar / Sheets / Docs（每位老師自建 OAuth）。"
  if (Confirm-Yes "要現在安裝 gws 嗎？（之後仍需自行建立 OAuth 並 gws auth login）") {
    Run-Soft "npm install -g @googleworkspace/cli"
    Write-Info "之後： gws auth login --account 你的@gmail.com（見 THOS ai-core/reference/gws-cli-guide.md）"
  } else { Write-Info "略過 gws。日後想用，重跑 bootstrap。" }
}

# ── 主流程 ──────────────────────────────────────────────────
Install-BaseTools
Setup-GitHubAccess
Choose-AI
Clone-TeacherOS
Enter-Workspace
GWS-Optional

# ── 結尾：dry-run 一律成功；否則依 clone 結果分支 ──────────────
if (Is-DryRun) {
  Write-Step "完成（DRY-RUN）"
  Write-OK "以上為 dry-run，未實際變更系統。"
  Write-Host ""
  exit 0
}

if (-not $script:CloneOk) {
  Write-Step "尚未完成"
  Write-Err2 "TeacherOS 尚未成功下載，安裝未完成。"
  Write-Host ""
  Write-Host "  最可能原因：還沒接受 GitHub 協作者邀請。"
  Write-Host "    1. 登入 GitHub（用管理員登記給你的帳號）"
  Write-Host "    2. 打開 https://github.com/elliot200852-lab/waldorf-teacher-os/invitations 按 Accept"
  Write-Host "    3. 重新執行本安裝指令"
  Write-Host ""
  exit 1
}

Write-Step "完成"
Write-OK "TeacherOS 已就緒。"
Write-Host ""
Write-Host "  下一步："
Write-Host "    1. cd `"$global:THOS_DIR`""
Write-Host "    2. 開啟你的 AI 工具（$global:AI_CHOICE），對它說「開工」"
Write-Host "    3. 系統會自動載入你的 workspace，你就能開始工作了。"
Write-Host ""

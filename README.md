# TeacherOS Bootstrap

一鍵把任何一台 Mac 或 Windows 電腦，從「幾乎空白」帶到「能在自己的 TeacherOS workspace 裡工作」。
跨平台、自動偵測系統、把所有 TeacherOS 用得到的工具裝到**最新版**，並支援三家 AI：
**Claude（Claude Code）／ChatGPT（Codex）／Gemini（Antigravity）**。

> 這個 repo **刻意公開**，內容只有腳本與說明文件，不含任何個資或機密。
> 它會去 clone 的 TeacherOS 主庫是私有的，需要你用 GitHub 帳號登入後才能取得。

---

## 兩種用法

### A. 你有 AI（推薦）— 把設定整包交給它
把這一份檔案的網址貼給你的 AI，叫它「照這個把我的環境設定好」：

```
https://github.com/elliot200852-lab/teacheros-bootstrap/blob/main/AI-SETUP.md
```

AI 會讀 [`AI-SETUP.md`](AI-SETUP.md)，該問你的會問（姓名 / Email / 要哪個 AI / clone 位置），
不用問的自己跑通，最後把你帶進你的 workspace。

### B. 自己跑一行指令

**macOS / Linux**（終端機）：
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/elliot200852-lab/teacheros-bootstrap/main/bootstrap.sh)"
```

**Windows**（PowerShell）：
```powershell
irm https://raw.githubusercontent.com/elliot200852-lab/teacheros-bootstrap/main/bootstrap.ps1 | iex
```

第一次想先看會做什麼，不實際安裝 → 加 dry-run：
```bash
# Mac/Linux：先 clone 再 dry-run
git clone https://github.com/elliot200852-lab/teacheros-bootstrap ~/.teacheros-bootstrap
bash ~/.teacheros-bootstrap/run.sh --dry-run
```
```powershell
# Windows：先 clone 再 dry-run
git clone https://github.com/elliot200852-lab/teacheros-bootstrap "$HOME\.teacheros-bootstrap"
& "$HOME\.teacheros-bootstrap\run.ps1" -DryRun
```

---

## 它會做什麼

| 層 | 內容 |
|---|---|
| 0 | 偵測 OS／套件管理器（mac=Homebrew、Win=winget→scoop、Linux=apt），缺則自動安裝 |
| 10 | 裝/升到最新：**git · Python 3 · Node.js · GitHub CLI · Pandoc**（+ pyyaml） |
| 20 | 設定 git 身份 + `gh auth login`（HTTPS，瀏覽器登入；永不使用 SSH） |
| 25 | 選你的 AI 並安裝：Claude Code／Codex／Antigravity／純手動 |
| 30 | clone 私有 TeacherOS → `~/TeacherOS/waldorf-teacher-os`（可改） |
| 40 | 依你的 Email 自動切到 `workspace/Teacher_<你的姓名>`，跑 TeacherOS 內建設定 |
| 90 | （最後才問）選用的 Google Workspace CLI（gws） |

完成後：`cd` 進 TeacherOS 資料夾，打開你的 AI，說「**開工**」即可。

---

## 重要前提
- 你的 **git Email 必須與管理員（David）登記給你的 Email 一致**，系統才對得到你的 workspace。
- 你需要先被加入 TeacherOS 名單並**接受 GitHub 協作者邀請**（會收到 GitHub 的 email）。若信箱找不到邀請信，直接開 <https://github.com/elliot200852-lab/waldorf-teacher-os/invitations> 按 Accept 即可；**沒接受邀請 → clone 會出現 `Repository not found`**。
- TeacherOS 主庫私有；clone 時用 `gh auth login` 取得存取權。

---

## 結構
```
bootstrap.sh / bootstrap.ps1   一行入口（自給自足：clone 本 repo → run）
run.sh / run.ps1               主流程（七層）
lib/                           OS 偵測 / 共用函式 / acl 分支解析
layers/                        10 基礎工具 · 20 GitHub · 25 選AI · 30 clone · 40 workspace · 90 gws
ai-agents/                     claude-code / codex / antigravity / manual
manifests/tools.yaml           所有工具的安裝指令（單一真相源）
AI-SETUP.md                    給 AI 讀的執行手冊
docs/                          quickstart / troubleshooting
```

維護者：David（林信宏）· TeacherOS

# TeacherOS Bootstrap — AI 執行手冊（餵給你的 AI，它就能把一切設定好）

> **這份檔案是給「使用者的 AI」讀的**（Claude Code / Codex / Antigravity 皆可）。
> 把整份貼給你的 AI、或叫它讀這個網址，它就會依下列步驟把環境裝好、clone TeacherOS、
> 並把你帶進你自己的 workspace。**該問你的會問，不必問的自己跑通。**

---

## 前置條件（開始前先確認）

使用者**必須已接受 `waldorf-teacher-os` 的 GitHub 協作者邀請**，clone 才會成功。
若在 clone 階段（Layer 30）看到 `Repository not found`——即使已完成 `gh auth login`——
最可能就是尚未接受邀請。請引導使用者：登入 GitHub → 打開
<https://github.com/elliot200852-lab/waldorf-teacher-os/invitations> → 按 **Accept** →
接受後重新執行本安裝。（信箱找不到邀請信時，直接開這個連結也能接受。）

---

## 你的任務（給 AI）

你要讓「一位新使用者」從一台幾乎空白的電腦，走到「能在自己的 TeacherOS workspace 裡工作」。
最省事、最可靠的方式：**直接跑這個 repo 的一鍵腳本**；它已經把所有判斷寫好了。

### 最短路徑（優先採用）

偵測作業系統，然後執行：

- **macOS / Linux：**
  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/elliot200852-lab/teacheros-bootstrap/main/bootstrap.sh)"
  ```
- **Windows（PowerShell）：**
  ```powershell
  irm https://raw.githubusercontent.com/elliot200852-lab/teacheros-bootstrap/main/bootstrap.ps1 | iex
  ```

腳本會：clone 本 repo 到 `~/.teacheros-bootstrap` → 跑 `run.sh` / `run.ps1` → 完成全部七層。
**第一次先用 `--dry-run`（PowerShell 用 `-DryRun`）跑一遍給使用者看會做什麼，再正式跑。**

---

## 它會做的七層（你可以據此監看 / 手動執行）

| 層 | 動作 | 需要問使用者嗎 |
|---|---|---|
| 0 | 偵測 OS / 套件管理器（mac=Homebrew、Win=winget→scoop、Linux=apt）；缺則自動裝 | 否 |
| 10 | 裝/升到**最新**：git · python3 · node/npm · gh CLI · pandoc（+ pip pyyaml） | 否 |
| 20 | 設 git 身份（**Email 必須與管理員登記的一致**）+ `gh auth login`（HTTPS，開瀏覽器） | 問姓名/Email；登入要本人按 |
| 25 | 選 AI 並安裝：1 Claude Code／2 Codex／3 Antigravity／4 手動 | 問一次（1-4） |
| 30 | clone 私有 TeacherOS 到 `~/TeacherOS/waldorf-teacher-os`（可改） | 問位置（給預設） |
| 40 | 依 git Email 對 `acl.yaml` 找到分支 → checkout `workspace/Teacher_<姓名>`；跑 THOS 內建 `setup/start` + 裝 git hooks | 否（自動對到本人） |
| 90 | （**最後才問**）要不要裝選用的 `gws`（Google Workspace CLI） | 問一次（可日後再說） |

### 決策原則（落實「該問就問、不需問就自己跑」）
- **一定要問**：姓名 / Email（身份比對用）、要哪個 AI、clone 位置（給預設按 Enter 即可）、最後的 gws 要不要裝。
- **不要問、直接做**：裝/升級工具、建立目錄、解析 acl.yaml、checkout 分支、跑 THOS 內建 setup。
- **本人親自做**：`gh auth login` 的瀏覽器授權、各 AI 工具的登入（你不要代填密碼/權杖）。
- 任一步失敗 → 回報該步、**繼續往下**（腳本本身就是優雅降級）；不要整個停掉。

---

## 關鍵細節（clone 位置與「進到 workspace」）

- **TeacherOS clone 位置**：預設 `~/TeacherOS/waldorf-teacher-os`。要改：設環境變數 `TEACHEROS_DIR`，或在第 30 層的提問輸入新路徑。
- **本 bootstrap 的位置**：`~/.teacheros-bootstrap`（之後重跑 / 更新都在這）。
- **「進到自己的 workspace」＝** 第 40 層用 `git config user.email` 去 `ai-core/acl.yaml` 查到本人，切到對應的 `workspace/Teacher_<姓名>` 分支（管理員則留 `main`）。
  - 若查不到：多半是 **Email 與管理員登記的不一致**，或**還沒被加入名單**。先留在 `main`，請使用者把 git Email 改成報名時填的那個，或聯絡管理員 David 加入後重跑。

---

## 完成後（給使用者的收尾）

1. `cd ~/TeacherOS/waldorf-teacher-os`
2. 打開你選的 AI（Claude Code / Codex / Antigravity），對它說 **「開工」**。
3. TeacherOS 會自動載入 `CLAUDE.md` / `AGENTS.md` / `GEMINI.md` → `ai-core/AI_HANDOFF.md`，把你帶進 workspace 開始工作。

---

## 若不想用一鍵腳本，要手動逐步

所有命令的「單一真相源」在 [`manifests/tools.yaml`](manifests/tools.yaml)（每個工具的 macOS / Windows / Linux 安裝、升級、檢查指令都在裡面）。
逐層腳本在 [`layers/`](layers/)，各 AI 安裝器在 [`ai-agents/`](ai-agents/)。照 tools.yaml 的 `install` / `upgrade` 欄位執行即可，效果與一鍵腳本相同。

---

## 安全與紀律（給 AI 切記）
- TeacherOS **一律 HTTPS，永不用 SSH 金鑰 / 部署金鑰** push。push 失敗就請使用者本人 `git push`，不要改 remote、不要建金鑰。
- 不要把任何人的密碼、token、OAuth 憑證寫進檔案或印在共享輸出。
- clone 下來的 TeacherOS 內含個資保護規則（`.gitignore` 排除 roster/students 等）；不要把學生個資加進 git。

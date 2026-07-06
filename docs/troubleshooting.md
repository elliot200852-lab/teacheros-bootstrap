# 疑難排解

## 「找不到你」/ 留在 main 沒切到 workspace
第 40 層用 `git config user.email` 去 `ai-core/acl.yaml` 找你。最常見原因：
- **git Email 與管理員登記的不一致** → `git config --global user.email 你報名時填的Email`，再重跑 `run.sh` / `run.ps1`。
- **還沒被加入名單 / 還沒接受協作者邀請** → 收 GitHub 寄來的邀請信點 Accept，並請 David 確認你已在 `acl.yaml`，之後重跑。

## clone TeacherOS 失敗（403 / 找不到 repo）
TeacherOS 是私有庫，要先登入：`gh auth login --git-protocol https --web`（用瀏覽器）。
登入後重跑。**不要**改 remote 成 SSH、不要建金鑰（TeacherOS 一律 HTTPS）。

**已登入卻仍出現 `Repository not found`** ＝ 極可能還沒接受協作者邀請。
請登入 GitHub 後打開 <https://github.com/elliot200852-lab/waldorf-teacher-os/invitations> 按 **Accept**，
接受後重新執行本安裝即可（若信箱找不到邀請信，直接開這個連結也能接受）。

## Windows：`irm ... | iex` 沒反應 / 被擋
- 用 **PowerShell**（不是 cmd）。若被執行原則擋下：
  `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`
- 沒有 `winget`：更新 Microsoft Store 的「應用程式安裝程式 (App Installer)」；腳本會自動退回 scoop。

## macOS：第一次要裝 Homebrew 很久 / 要密碼
Homebrew 安裝會問你的 Mac 登入密碼（sudo），這是正常的，輸入即可。裝完腳本會自動把 `brew` 加進 PATH。

## Pandoc / gws 沒裝到
- Pandoc 屬必裝，失敗時手動：mac `brew install pandoc`、win `winget install JohnMacFarlane.Pandoc`。
- gws 是選用，留到最後問；想日後再裝就重跑 bootstrap 選「要」。

## 想重跑 / 更新
直接再跑一次一行指令即可（冪等：已裝的會升級、已 clone 的會 `pull`）。
本 bootstrap 在 `~/.teacheros-bootstrap`，TeacherOS 在 `~/TeacherOS/waldorf-teacher-os`（除非你改過）。

## 先看會做什麼再跑
`run.sh --dry-run`（Mac/Linux）或 `run.ps1 -DryRun`（Windows）只印指令、不動系統。

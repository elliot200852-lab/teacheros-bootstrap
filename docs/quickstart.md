# 快速開始（給新使用者的最短說明）

## 你需要先有
1. 一個 **GitHub 帳號**，且已被管理員（David）加入 TeacherOS 名單。
2. 收到並**接受** GitHub 寄來的協作者邀請信（點 Accept）。
3. 你的 git Email 用**報名時填的那個**（系統靠它找到你的 workspace）。

## 三步上工

**① 跑一行指令**

- Mac：開「終端機」貼上
  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/elliot200852-lab/teacheros-bootstrap/main/bootstrap.sh)"
  ```
- Windows：開「PowerShell」貼上
  ```powershell
  irm https://raw.githubusercontent.com/elliot200852-lab/teacheros-bootstrap/main/bootstrap.ps1 | iex
  ```

**② 中途它會問你幾件事**（其餘自動）
- 你的姓名 / Email
- 用哪個 AI：Claude Code / Codex / Antigravity
- TeacherOS 放哪（直接按 Enter 用預設 `~/TeacherOS/waldorf-teacher-os`）
- GitHub 登入（瀏覽器點一下）
- 最後問要不要裝 gws（可先跳過）

**③ 完成後**
```text
cd ~/TeacherOS/waldorf-teacher-os
打開你的 AI，說「開工」
```
系統會把你帶進你自己的 workspace，開始工作。

> 想先看會做什麼不實際安裝？見 [troubleshooting.md](troubleshooting.md) 的 dry-run 段。

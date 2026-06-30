# 不指定 AI / 純手動

選這條路，bootstrap 只會幫你裝好**環境**（git / python / node / gh / pandoc）並 clone TeacherOS，
**不安裝任何 AI 工具**。日後你想用哪一家，再回來重跑一次 bootstrap 選對應選項即可。

TeacherOS repo 內已內建三家 AI 的入口檔，clone 後任何一家都讀得懂：

| 你用的 AI | 工具 | repo 內入口檔 |
|---|---|---|
| Claude | Claude Code | `CLAUDE.md` → `ai-core/AI_HANDOFF.md` |
| ChatGPT | Codex | `AGENTS.md` → `ai-core/AI_HANDOFF.md` |
| Gemini | Antigravity | `GEMINI.md` → `ai-core/AI_HANDOFF.md` |

開始使用時，在 clone 下來的 TeacherOS 資料夾打開你的 AI，對它說「開工」即可。

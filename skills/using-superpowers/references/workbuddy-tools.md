# WorkBuddy 工具映射

技能根目录：`C:\Users\lottl\.workbuddy\skills\<技能名>\SKILL.md`。
WorkBuddy 把技能扫描结果缓存在 `~/.workbuddy/.skill-list-cache.json`（`source: userSettings`），新增技能后如果目录里没立刻出现，重开一次工作区或重启 WorkBuddy 即可。
frontmatter 必填 `name` 与 `description`，另有 `disableModelInvocation` 开关可禁止模型自动调用。

## 工具对照

WorkBuddy 的工具名会随版本变化，**以下以常见等价为准，冲突时一律以你当前真实工具清单为准**：

| 技能里说的 | 在这里用什么 |
|---|---|
| 加载某个技能 / "Skill tool" | 技能工具按名加载；没有该工具就 `Read` 打开 `SKILL.md` 全文 |
| `Bash` / shell | Windows 上走 PowerShell；Linux/macOS 上走 shell 工具 |
| `Read` / `Write` / `Edit` | 同名或等价的文件读写编辑工具 |
| `Grep` / `Glob` | 内容搜索 / 文件查找工具 |
| `TodoWrite` | 任务或待办工具（没有就用文本清单写在计划文件里） |
| 派子 Agent / "Task tool" | 子 Agent 或任务派发工具；**没有就改走 `executing-plans` 串行执行** |

## 平台注意事项

- **沙箱**：WorkBuddy 有文件与命令的审批规则（`~/.workbuddy/settings.json` 里 `sandbox.orderedRules`，`read/write/delete` 可为 `allow`/`ask`）。往项目外写文件会弹审批，交付物尽量落在工作区目录内。
- **shell**：Windows 优先 PowerShell，别照抄技能里的 bash 命令；`export`、heredoc、`&&` 链都要改写。
- **子 Agent**：不确定是否可用时按"不可用"处理，直接串行执行，不要为了跑子 Agent 强行造工具。
- **长任务**：WorkBuddy 会跨会话保留 `sessions/`、`plans/`、`tasks/`，写计划文件比记在脑子里可靠。
- **脚本**：`scripts/*.sh` 若没有 bash 就跳过，这些都是可选辅助。

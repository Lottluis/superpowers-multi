# DSH（DeepSeek Harness）工具映射

技能根目录：`C:\Users\lottl\.dsh\skills`。格式是目录 bundle `<name>/SKILL.md`，也支持平铺的 `<name>.md`；只扫描根目录顶层，不递归。frontmatter 必填 `name` 与 `description`，可选 `whenToUse`、`metadata`、`disable-model-invocation`、`user-invocable`。
该提供方会**监视目录**，新增或改名技能不需要重启，下一轮目录就会更新。

根目录优先级（数字小者优先）：`<项目>\.dsh\skills`(100) → `<项目>\.agents\skills`(200) → 自定义目录(300) → `~/.dsh/skills`(400) → `~/.agents/skills`(500)。

## 工具对照

| 技能里说的 | 在这里用什么 |
|---|---|
| 加载某个技能 / "Skill tool" | `skill` 工具按名字加载完整指令；用户也可以用 `/技能名` 直接调用 |
| `TodoWrite` | `todo_write`，整表替换式的任务清单，跨轮次保留 |
| 派子 Agent / "Task tool" | subagent 委派工具（每次调用返回子任务 id，完成有通知）；实验性的 agent-team 可做多 Agent 协作 |
| `Bash` | 本机装了 `bash` 与 `pwsh` 两套 shell 工具。**Windows 上优先 `pwsh`**，涉及路径、编码、引号时尤其如此 |
| `Read` / `Write` / `Edit` | `fs` 系列文件工具；文本替换用 str-replace 编辑器 |
| `Grep` / `Glob` | `fs-search` |
| worktree 隔离 | 有独立的 worktree 工具，优先于手写 `git worktree` |

## 平台注意事项

- **沙箱**：DSH 在 Windows 上走 ACL 沙箱，写项目外的目录、访问用户级路径可能被拦，需要用户授权。写交付物尽量落在项目目录内。
- **脚本**：`scripts/*.sh` 需要用 bash 跑；如果只有 pwsh 可用，改写成 PowerShell，或直接跳过（这些脚本都是可选辅助）。
- **中文描述**：`catalogDescriptionMaxLength` 可以限制目录里描述的截断长度，描述要前置关键触发词，别把重点写在最后。
- **技能冲突**：同名技能按根目录优先级取一个，项目级会盖住用户级。

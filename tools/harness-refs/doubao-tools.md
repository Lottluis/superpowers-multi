# 豆包（Doubao 工作模式）工具映射

技能根目录：`C:\Users\lottl\Doubao\skills\<技能名>\SKILL.md`。
豆包在会话开始时把每个技能的 `name` 与 `description` 注入目录，因此中文描述写得越准，触发越准；没有 SessionStart 钩子，别指望 hooks 自动注入。

## 工具对照

| 技能里说的 | 在这里用什么 |
|---|---|
| 加载某个技能 / "Skill tool" | 直接用 `Read` 打开 `<技能根>\<name>\SKILL.md` 全文；目录里已有描述，不需要额外调用 |
| `Bash` / shell 命令 | `PowerShell` 工具（pwsh 7）。本机没有 Bash 工具 |
| `Read` / `Write` / `Edit` | 同名工具，行为一致 |
| `Grep` / `Glob` | 同名工具；搜文件内容用 Grep，找文件用 Glob |
| `TodoWrite` | `TaskCreate` 建任务、`TaskUpdate` 改状态、`TaskList` 查看 |
| 派子 Agent | `create_agent`，但只能创建 `OrganizerAgent`，属于重量级操作。只有任务确实需要并行且用户明确要多 Agent 时才用；否则在本会话里顺序执行 |

## 平台注意事项

- **shell**：所有 `bash scripts/xxx.sh`、`export FOO=1`、`&&` 链、heredoc 都要改写成 PowerShell 等价写法；`git` 已安装在 `D:\App01\Git\cmd`。
- **子 Agent 降级**：`subagent-driven-development` 在豆包里不可行（无法派普通子 Agent），遇到该技能时自动改走 `executing-plans`，在当前会话按计划逐条实现，最后统一评审。
- **任务清单**：TaskCreate / TaskUpdate 是本环境真实存在的工具，`TodoWrite` 的语义可以完全映射过去。
- **后台命令**：长命令用 `run_in_background`，再用 `TaskOutput` 取结果，不要傻等。
- **文件落盘**：用户偏好新文件放 `D:\doubao_app\doc01` 分类目录，不要往 C 盘堆。
- **工作区**：会话级 Agent 工作区在 `AppData` 下，属于临时区，交付物要写到项目目录。

# Superpowers 中文多工具适配版（非官方）

**中文** | [English](README.en.md)

把 [Superpowers](https://github.com/obra/superpowers)（v7.0.2，MIT）的 15 个开发流程技能，改造成豆包、WorkBuddy、DSH（DeepSeek Harness）、Codex 这些工具能直接加载的中文技能包。

> 非官方衍生版，与上游作者及 Prime Radiant 无关联，详见 [NOTICE.md](NOTICE.md)。

**English summary:** An unofficial Chinese adaptation of [Superpowers](https://github.com/obra/superpowers) 7.0.2 — a set of 15 composable skill files (`SKILL.md`) for AI coding agents, including brainstorming, writing plans, TDD, systematic debugging, subagent-driven development and code review. This fork rewrites the skill descriptions in Chinese for better automatic triggering, strips the `superpowers:` plugin namespace so the skills load as plain folders, and adds tool-mapping references for **Doubao (豆包), WorkBuddy, DSH (DeepSeek Harness) and Codex**. Install with `pwsh tools/install.ps1`; verify the skill format with `tools/verify.ps1` and `tools/verify_yaml.py`. Format checks pass 75/75 across five install locations; runtime loading must be confirmed locally in each app.

## 为什么需要改

上游技能是给 Claude Code 写的，直接复制到其它工具里有三处硬伤：

- **描述是英文**，中文工具的技能目录几乎匹配不到；
- **50 处 `superpowers:` 前缀**（如 `superpowers:brainstorming`），会指向不存在的技能；
- **工具名是 Claude 专属的**（`Skill` 工具、`TodoWrite`、`Task` 子 Agent、bash）。

本仓库把这三处都处理掉，并按各工具官方文档校验过格式。

## 支持的工具

| 工具 | 用户技能目录 | 安装目标 |
|---|---|---|
| 豆包（工作模式） | `~/Doubao/skills` | `doubao` |
| WorkBuddy | `~/.workbuddy/skills` | `workbuddy` |
| DSH（DeepSeek Harness） | `~/.dsh/skills` | `dsh` |
| Codex | `~/.agents/skills`（官方用户级） | `codex` |
| Codex（兼容位） | `~/.codex/skills` | `codexlegacy` |
| Qoder CN | `~/.qoder-cn/skills` | `qoder` |

Codex 的用户技能官方位置是 `~/.agents/skills`，不是 `~/.codex/skills`；两个都装是为了兼容不同构建。

## 快速开始

```powershell
git clone <this-repo> superpowers-multi
cd superpowers-multi
pwsh tools/install.ps1                      # 默认装 4 个工具
pwsh tools/install.ps1 -Tools dsh,qoder     # 只装指定的
```

macOS / Linux 把 `~` 路径换成对应目录即可，`install.ps1` 用 `$HOME` 解析，不写死盘符。

装完重启对应工具（豆包需要新开一个会话）；DSH 会热加载，不用重启。

## 装完自测

| 工具 | 动作 | 期望 |
|---|---|---|
| 豆包 | 新开会话，输入「我想做个小工具，先帮我想清楚需求」 | 先追问需求，不直接写代码 |
| WorkBuddy | 重开工作区，输入同样的话 | 同上 |
| DSH | 输入 `/brainstorming`，或在会话里说「用 brainstorming」 | 目录里能看到该技能 |
| Codex | 输入 `$brainstorming` | 技能被加载 |

若没反应，按 [VERIFICATION.md](VERIFICATION.md) 的排查步骤逐条核对。

## 改了什么

1. **中文触发描述**：15 个 `description` 全部重写，前置场景与禁止项（例如「禁止不问需求就直接写代码」）。实测最长 135 字符，在豆包 535、Codex 500 的上限内。
2. **去前缀**：`superpowers:brainstorming` → `brainstorming`，共 50 处。
3. **环境说明**：每个 `SKILL.md` 顶部一行 Windows/PowerShell 提示，避免照抄 bash 命令。
4. **工具映射**：在 `skills/using-superpowers/references/` 新增 `doubao-tools.md`、`workbuddy-tools.md`、`dsh-tools.md`。这是上游自己预留的扩展点（`## Platform Adaptation` 列表），`codex-tools.md` 是官方自带。

正文保持英文。指令里的 MUST / 禁止 这类强制语气，机翻会磨掉，模型读原文更准。

## 技能清单

主流程：`brainstorming` → `using-git-worktrees` → `writing-plans` → `subagent-driven-development` / `executing-plans` → `test-driven-development` → `requesting-code-review` → `finishing-a-development-branch`

辅助：`systematic-debugging`、`verification-before-completion`、`receiving-code-review`、`dispatching-parallel-agents`、`writing-skills`、`using-superpowers`、`diagnosing-superpowers`

## 验证状态

**静态校验全部通过**：5 个安装位置 × 15 个技能 = 75 个 `SKILL.md`，7 条规则 + PyYAML 实解析全部 PASS。数据与命令见 [VERIFICATION.md](VERIFICATION.md)。

**运行时加载未由仓库作者实测**：四家工具的技能目录都在进程/会话启动时扫描，作者无法在不启动这些应用的前提下证明「真的被加载」。所以本仓库给出的结论是：格式符合各工具官方规范，运行时需你本地跑一次上面的自测。

## 已知局限

- **豆包**：无法派普通子 Agent（只有 `create_agent`，且限 OrganizerAgent），`subagent-driven-development` 会降级为 `executing-plans` 串行执行。
- **WorkBuddy / DSH**：子 Agent 是否可用取决于多 Agent 开关，没开就走串行。
- **脚本**：`scripts/*.sh` 是 Unix 辅助脚本（brainstorming 可视化伴侣、debug 二分脚本），Windows 下跳过不影响主流程。
- **`diagnosing-superpowers`**：依赖读取会话日志，在上述工具里基本用不上，保留占位。
- **重复安装**：DSH 同时扫描 `~/.dsh/skills`(rank 400) 和 `~/.agents/skills`(rank 500)，两处同名技能按优先级取一个；若你的 DSH 不去重，目录里可能看到重复条目，删掉其中一份即可。

## 仓库结构

```
skills/                      15 个技能（已适配）
tools/
  install.ps1                安装到各工具技能目录
  verify.ps1                 静态规范校验（PowerShell）
  verify_yaml.py             frontmatter YAML 实解析校验（需要 PyYAML）
  build-from-upstream.ps1    从上游重新生成适配包
VERIFICATION.md              验证报告与自测步骤
NOTICE.md                    衍生说明
LICENSE                      MIT（沿用上游）
```

## 从上游重新生成

```powershell
git clone --depth 1 https://github.com/obra/superpowers.git upstream
pwsh tools/build-from-upstream.ps1 -Upstream ./upstream -Out ./skills
pwsh tools/verify.ps1
```

上游升级后重跑这一步即可，中文描述映射表在脚本里，新技能需要补一条。

## 许可与致谢

MIT，见 [LICENSE](LICENSE)，版权归 Jesse Vincent / Prime Radiant。技能方法论出自上游，本仓库只做适配。

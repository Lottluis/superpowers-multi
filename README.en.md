# Superpowers Multi-Harness (Unofficial Chinese Adaptation)

[中文](README.md) | **English**

An unofficial adaptation of [Superpowers](https://github.com/obra/superpowers) 7.0.2 (MIT) — 15 composable agent skills that impose a real software-development process on coding agents: brainstorm the requirement, isolate a branch, write a plan, implement test-first, review, then finish the branch.

This fork makes those skills loadable by **Doubao (豆包), WorkBuddy, DSH (DeepSeek Harness) and Codex**, which are not Claude Code and do not read the upstream plugin layout.

> Unofficial derivative work. Not affiliated with, endorsed by, or maintained by the upstream author or Prime Radiant. See [NOTICE.md](NOTICE.md).

## Why a fork is needed

The upstream skills are written for Claude Code. Copying them as-is into other harnesses breaks in three concrete ways:

1. **English descriptions.** These harnesses build a skill catalog from `description` and match it against user requests — in Chinese. English descriptions rarely fire.
2. **50 uses of the `superpowers:` namespace.** Entries like `superpowers:brainstorming` resolve to a skill name that does not exist outside Claude Code plugins.
3. **Claude-only tool references.** `Skill` tool, `TodoWrite`, `Task` subagents, `bash`, and paths like `~/.claude/skills`.

## Supported harnesses

| Harness | User skill directory | Install target |
|---|---|---|
| Doubao (豆包, work mode) | `~/Doubao/skills` | `doubao` |
| WorkBuddy | `~/.workbuddy/skills` | `workbuddy` |
| DSH (DeepSeek Harness) | `~/.dsh/skills` | `dsh` |
| Codex | `~/.agents/skills` (official user scope) | `codex` |
| Codex (legacy/compat) | `~/.codex/skills` | `codexlegacy` |
| Qoder CN | `~/.qoder-cn/skills` | `qoder` |

Codex's official user-level skill root is `~/.agents/skills`, not `~/.codex/skills`. Both are installed for compatibility across builds.

## Quick start

```powershell
git clone <this-repo> superpowers-multi
cd superpowers-multi
pwsh tools/install.ps1                      # installs doubao, workbuddy, dsh, codex
pwsh tools/install.ps1 -Tools dsh,qoder     # or pick targets
```

On macOS/Linux the same script works; paths resolve from `$HOME`, nothing is hard-coded to a drive letter.

Restart the target app afterwards (Doubao needs a new conversation; WorkBuddy needs a workspace reopen; Codex needs a restart). DSH hot-reloads skill directories.

## Self-test after installing

| Harness | Do this | Expect |
|---|---|---|
| Doubao | New conversation: "我想做个小工具，先帮我想清楚需求" | It asks questions instead of writing code |
| WorkBuddy | Restart, reopen workspace, same prompt | Same |
| DSH | Type `/brainstorming`, or ask to use the brainstorming skill | Skill appears in the catalog |
| Codex | Type `$brainstorming` | Skill loads |

If nothing happens, work through the troubleshooting order in [VERIFICATION.md](VERIFICATION.md).

## What changed

1. **Chinese trigger descriptions.** All 15 `description` values rewritten in Chinese, leading with the situation and the prohibition (e.g. "禁止不问需求就直接写代码"). Longest is 135 characters — under Doubao's 535 and Codex's 500 limit.
2. **Namespace removed.** `superpowers:brainstorming` → `brainstorming`, 50 occurrences.
3. **Environment note.** One line at the top of each `SKILL.md` stating Windows/PowerShell, so bash examples are not copied verbatim.
4. **Tool mapping references.** Added `doubao-tools.md`, `workbuddy-tools.md`, `dsh-tools.md` under `skills/using-superpowers/references/`. This is the extension point the upstream project itself defines (`## Platform Adaptation`); `codex-tools.md` ships upstream and is kept as-is.

Skill bodies remain in English on purpose. Machine-translating instructions like "MUST" and "do not" strips the force out of them, and models follow the original wording more reliably.

## Skills included

Main flow: `brainstorming` → `using-git-worktrees` → `writing-plans` → `subagent-driven-development` / `executing-plans` → `test-driven-development` → `requesting-code-review` → `finishing-a-development-branch`

Supporting: `systematic-debugging`, `verification-before-completion`, `receiving-code-review`, `dispatching-parallel-agents`, `writing-skills`, `using-superpowers`, `diagnosing-superpowers`

## Verification status

**Static format checks pass**: 5 install locations × 15 skills = 75 `SKILL.md` files, 7 rules plus a real PyYAML parse, all PASS. Numbers and commands in [VERIFICATION.md](VERIFICATION.md).

**Runtime loading was not verified by the author of this repo.** All four harnesses scan skill directories at process or conversation start; proving "actually loaded" requires launching each app. So the claim here is narrower: the files conform to each harness's documented skill format, and you should run the self-test above once locally.

## Known limitations

- **Doubao** cannot dispatch ordinary subagents (only `create_agent`, restricted to OrganizerAgent), so `subagent-driven-development` degrades to `executing-plans` — sequential implementation in one context.
- **WorkBuddy / DSH**: subagent availability depends on the multi-agent switch; off means sequential.
- **Scripts**: `scripts/*.sh` are Unix helper scripts (the brainstorming visual companion, a debug bisection script). Skipping them on Windows does not affect the main flow.
- **`diagnosing-superpowers`** reads session transcripts and is essentially unusable in these harnesses; kept for completeness.
- **Duplicate install**: DSH scans both `~/.dsh/skills` (rank 400) and `~/.agents/skills` (rank 500). If your build does not dedupe by name you may see both; keep one.

## Repository layout

```
skills/                      the 15 adapted skills
tools/
  install.ps1                install into each harness's skill directory
  verify.ps1                 static format checks (PowerShell)
  verify_yaml.py             real YAML frontmatter parse (needs PyYAML)
  build-from-upstream.ps1    regenerate the adaptation from upstream
VERIFICATION.md              verification report and self-test steps
NOTICE.md                    derivative-work notice
LICENSE                      MIT (upstream)
```

## Regenerating from upstream

```powershell
git clone --depth 1 https://github.com/obra/superpowers.git upstream
pwsh tools/build-from-upstream.ps1 -Upstream ./upstream -Out ./skills
pwsh tools/verify.ps1
```

The Chinese description map lives in the script; a new upstream skill needs one added entry. Rebuilding from this repo produces a byte-identical `skills/` (83 files, 0 diff), which is how the checked-in copy is reproduced.

## License and credits

MIT — see [LICENSE](LICENSE). Copyright (c) 2025 Jesse Vincent / Prime Radiant. The methodology is upstream work; this repo only adapts it.

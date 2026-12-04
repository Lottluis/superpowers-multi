# 验证报告

老实说清楚哪些是**实测**，哪些是**按规范核对**，哪些**没验证**。

- 验证环境：Windows 11 + PowerShell 7.6.4 + Python 3.12 + PyYAML 6.0.4
- 验证时间：2026-12-04
- 上游版本：superpowers 7.0.2（`package.json`）

## 一、静态规范校验：75/75 通过

覆盖 5 个安装位置 × 15 个技能 = 75 个 `SKILL.md`。

```powershell
pwsh tools/verify.ps1
```

| 规则 | 依据 | 结果 |
|---|---|---|
| 技能目录顶层有 `SKILL.md` | 豆包内置 64 个技能、DSH 技能扫描器、Codex 官方文档均为该结构 | 75/75 PASS |
| frontmatter 由 `---` 包裹 | 四个工具共同要求 | 75/75 PASS |
| `name` 与目录名完全一致 | 豆包内置 64 个技能实测 0 例不一致；DSH 用目录名作 bundle 名 | 75/75 PASS |
| `description` 存在且单行 | Codex 明确要求单行；豆包/DSH 同 | 75/75 PASS |
| `description` ≤ 535 字符 | 豆包内置最长 535；Codex 上限 500。本包最长 135 | 75/75 PASS |
| UTF-8 无 BOM | 带 BOM 会让部分 YAML 解析器把 `---` 读成乱码 | 75/75 PASS |
| LF 行尾 | 混入 CRLF 会让 frontmatter 第二行起解析失败 | 75/75 PASS |

## 二、YAML 真实解析：75/75 通过

正则能过不代表解析器能过——quoted scalar 里一个没转义的双引号就足以让整段 frontmatter 失效。所以用 PyYAML 真解析了一遍：

```powershell
pip install pyyaml
python tools/verify_yaml.py
```

结果：

```
[C:\Users\...\Doubao\skills] 本包技能 15 个
[C:\Users\...\.workbuddy\skills] 本包技能 15 个
[C:\Users\...\.dsh\skills] 本包技能 15 个
[C:\Users\...\.agents\skills] 本包技能 15 个
[C:\Users\...\.codex\skills] 本包技能 15 个

合计 75 个技能文件，YAML 解析 + 字段校验通过 75 个
全部通过
```

## 三、可重现性：0 差异

从上游重新生成一遍，再和仓库里的 `skills/` 逐文件比对 MD5：

```powershell
pwsh tools/build-from-upstream.ps1 -Upstream ./upstream -Out ./rebuild -Force
```

结果：两边各 83 个文件，**差异 0**。说明 `skills/` 不是手工拼出来的，可由脚本复现。

## 四、没验证的部分

**运行时加载：0 家实测。**

四家工具的技能目录都在进程启动或会话建立时扫描，而验证时不启动这些应用就无法证明「真被加载」。所以以下不是结论，是待你自测：

| 工具 | 为什么没测 | 自测方法 | 期望 |
|---|---|---|---|
| 豆包 | 技能目录在会话开始时注入，当前会话看不到新装的 | 新开一个会话，输入「我想做个小工具，先帮我想清楚需求」 | 先追问，不直接写代码 |
| WorkBuddy | 技能缓存 `.skill-list-cache.json` 还是 2026-11-17 的旧快照，未刷新 | 重启 WorkBuddy 后重开工作区，同样提问 | 同上 |
| DSH | 目录监视器只在应用运行时生效，未启动 | 会话里输入 `/brainstorming` | 技能可被加载 |
| Codex | 未启动 CLI | 输入 `$brainstorming` | 技能被加载 |

**排查顺序**（按这四个工具的失败模式）：

1. 技能名/目录名是否被改过 → `name` 必须等于目录名。
2. 是否有 BOM 或 CRLF → 用 `verify.ps1` 重查。
3. 是否装了多份同名技能互相覆盖 → 按优先级只留一份。
4. 工具是否需要重启（豆包需新会话，WorkBuddy 需重启，Codex 需重启，DSH 热加载）。

## 五、本机遗留问题

`C:\Users\lottl\.codex\skills` 这个目录被安全软件保护，**命令行创建/写入正常，但删除操作被静默忽略**（实测：`Remove-Item`、`cmd del`、`robocopy /MIR` 都无法删除文件，但 `Rename-Item` 可以）。

后果：早期一次同步脚本的路径计算错误，在每个技能目录下多建了一层同名子目录（如 `brainstorming\brainstorming\`），无法用命令行清理。这些嵌套目录不会被 Codex 当作技能加载（Codex 只扫技能目录顶层），但有洁癖的话，请在资源管理器里手动删除，或整体删掉 `~/.codex/skills` 里那 15 个目录——Codex 官方用户级技能根是 `~/.agents/skills`，删了不影响使用。

同一现象也解释了为什么 `install.ps1` 在 `.codex` 上重复安装时可能报「目录不是空的」：那是删除被拦截，不是脚本 bug。

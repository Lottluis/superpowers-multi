# NOTICE

本仓库是 [obra/superpowers](https://github.com/obra/superpowers) 的**非官方衍生版本**，不是上游项目的一部分，也没有得到上游作者或 Prime Radiant 的认可或背书。

## 上游信息

- 项目：Superpowers
- 版本：7.0.2（`package.json`）
- 作者：Jesse Vincent / Prime Radiant
- 许可：MIT
- 仓库：https://github.com/obra/superpowers

## 本仓库对上游内容的改动

`skills/` 目录下 15 个技能的正文来自上游，做了以下四类改动：

1. **frontmatter 重写**：`description` 从英文改写为中文，并前置触发词，便于中文语境下的技能目录匹配。
2. **命名空间去除**：删除 50 处 `superpowers:` 插件前缀（`superpowers:brainstorming` → `brainstorming`），否则在这些工具里会指向不存在的技能名。
3. **路径与环境通用化**：`~/.claude/skills` 等 Claude 专属路径改为通用表述；每个 `SKILL.md` 顶部插入一行 Windows/PowerShell 环境说明。
4. **新增工具映射**：`skills/using-superpowers/references/` 下新增 `doubao-tools.md`、`workbuddy-tools.md`、`dsh-tools.md`；上游自带的 `codex-tools.md` 原样保留。

技能正文（不含 frontmatter 的部分）未做机器翻译，保留英文原文。

## 商标

"Superpowers" 及上游相关标识归其所有者。本仓库名称与 README 均标注"非官方"，不使用上游商标暗示官方关系。若上游作者认为本仓库存在混淆风险，可提出下架要求。

## 许可

本仓库沿用上游 MIT 许可，见 [LICENSE](LICENSE)。下游再分发时请保留原版权声明。

# 从上游 superpowers 仓库重新生成适配包
# 用法：pwsh tools/build-from-upstream.ps1 -Upstream ./upstream [-Out ./skills] [-Force]
param(
    [Parameter(Mandatory = $true)][string]$Upstream,
    [string]$Out = (Join-Path (Split-Path -Parent $PSScriptRoot) 'skills'),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$SrcSkills = Join-Path $Upstream 'skills'
if (-not (Test-Path -LiteralPath $SrcSkills)) { throw "上游 skills 目录不存在：$SrcSkills" }
if ((Test-Path -LiteralPath $Out) -and -not $Force) { throw "$Out 已存在，加 -Force 覆盖" }
if (Test-Path -LiteralPath $Out) { Remove-Item -LiteralPath $Out -Recurse -Force }
New-Item -ItemType Directory -Path $Out -Force | Out-Null
Copy-Item -Path (Join-Path $SrcSkills '*') -Destination $Out -Recurse -Force

# 中文触发描述。上游新增技能时在这里补一条；缺项会回退成英文原描述。
$Desc = @{
    'brainstorming' = '动手做任何新东西之前必须先使用：通过提问把用户的真实目标、约束和验收标准问清楚，给出 2-3 个方案对比，再复述自己的理解让用户纠正。适用于新功能、新组件、新行为、新项目，也适用于写方案、做活动、装修等非软件创作。禁止不问需求就直接写代码或直接开工。'
    'writing-plans' = '设计已确认后使用：把工作拆成 2-5 分钟粒度的小任务，每个任务写明精确文件路径、完整代码、验证方式和完成标志，产出能直接交给执行者照做的实施计划。适用于多步骤任务、跨文件改动、需要分阶段验收的工程。'
    'executing-plans' = '已有实施计划、要在当前会话里自己逐条执行时使用：按计划顺序实现，每个任务跑验证，记录偏差，最后对整条分支做一次整体评审。适用于没有子 Agent 可用、或用户选择串行执行的场景。'
    'subagent-driven-development' = '有实施计划且环境支持子 Agent 时使用：每个任务派一个干净上下文的子 Agent，任务完成立即评审（先查是否符合规格，再查代码质量），通过后才进入下一个任务。适用于任务彼此独立、可并行推进的工程。环境不支持子 Agent 时改用 executing-plans。'
    'test-driven-development' = '写任何功能或修任何 bug 的代码之前必须使用：严格红-绿-重构，先写会失败的测试并亲眼看到它失败，再写最小实现让它通过，然后重构。禁止先写实现后补测试，发现实现先于测试必须删掉重来。'
    'systematic-debugging' = '遇到 bug、测试失败、行为异常时，在提出任何修复方案之前必须使用：四阶段定位根因（复现、缩小范围、构造假设、验证假设），禁止猜测式改代码，禁止一次改多处碰运气。'
    'verification-before-completion' = '准备宣称「做完了」「修好了」「测试过了」，或准备提交、创建 PR 之前必须使用：先真的运行验证命令并贴出输出证据，没有证据不许下结论。'
    'requesting-code-review' = '完成一个任务、实现较大功能、合并分支之前使用：按检查清单自查需求覆盖、测试、边界、错误处理、命名与一致性，按严重程度分级报问题，Critical 未解决不得继续。'
    'receiving-code-review' = '收到代码评审意见、准备照着改之前使用：逐条判断技术是否成立，先验证再采纳，不做表演式认同，也不盲目照改；有争议先讲清理由再决定。'
    'using-git-worktrees' = '开始需要隔离的功能开发、或执行实施计划之前使用：用 git worktree 或等价方式建立独立分支工作区，跑一遍项目安装与测试，确认基线干净后再动手。'
    'finishing-a-development-branch' = '实现完成、测试全绿、需要决定如何收尾时使用：核对测试与改动清单，给出合并、提 PR、保留分支、丢弃四个选项及其影响，并清理临时工作区。'
    'dispatching-parallel-agents' = '面对 2 个以上互不依赖、无需共享状态的任务时使用：拆分任务、并行派发子 Agent、汇总结果并逐个验收。'
    'writing-skills' = '要新建技能、修改现有技能、或验证技能是否真的能被正确触发时使用：按规范写 frontmatter、触发条件、步骤与反模式，并用测试用例验证触发准确率。'
    'using-superpowers' = '对话开始或接到任务时先读：规定在任何回答之前必须先检查是否存在匹配的技能，有就必须先加载再动手，并说明「正在用 XX 技能做 XX」。'
    'diagnosing-superpowers' = '排查某次会话里技能流程为何失常（该触发没触发、重复劳动、跑偏、耗时过长）时使用：读取会话记录，按行给出证据，并可导出脱敏报告。仅在能读到会话日志的环境可用。'
}

$EnvBlock = @"

> **运行环境（已适配 Windows）**：shell 用 PowerShell，不是 bash，示例中的 ``bash`` 命令请自行改写为等价 PowerShell；技能加载＝直接打开本目录的 ``SKILL.md``（有技能工具也可用）；任务清单用当前环境的待办/任务工具，没有就用文本清单；子 Agent 不可用时改用 ``executing-plans`` 串行执行；``scripts/*.sh`` 为 Unix 辅助脚本，跑不了可跳过，不影响主流程。

"@

function Convert-One {
    param([string]$Path, [string]$DirName)

    $text = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8) -replace "`r`n", "`n"
    if ($text -notmatch '(?s)^---\n(.*?)\n---\n') {
        Write-Warning "$DirName 没有 frontmatter，跳过"
        return
    }
    $fm = $Matches[1]
    $rest = $text.Substring($Matches[0].Length)

    $name = if ($fm -match '(?m)^name:\s*(.+)$') { $Matches[1].Trim() } else { $DirName }
    $d = $Desc[$DirName]
    if (-not $d) {
        # 回退：尽量保留上游英文描述
        $d = if ($fm -match '(?m)^description:\s*(.+)$') { $Matches[1].Trim().Trim('"') } else { $DirName }
        Write-Warning "缺少中文描述映射：$DirName（已回退为英文原描述）"
    }

    # 只替换正文，避免改到反向引用文案
    $rest = $rest -replace 'superpowers:', ''
    $rest = $rest -replace '~/.claude/skills/', '你的技能目录'
    $rest = $rest -replace 'Bash tool', 'shell 工具'
    $rest = $rest -creplace '`Bash`', '`shell`'
    $rest = $rest -creplace 'using Bash', 'using the shell'

    $out = "---`nname: $name`ndescription: `"$d`"`n---`n" + $EnvBlock + $rest
    [System.IO.File]::WriteAllText($Path, $out, (New-Object System.Text.UTF8Encoding($false)))
}

$count = 0
Get-ChildItem -LiteralPath $Out -Directory | ForEach-Object {
    $skillMd = Join-Path $_.FullName 'SKILL.md'
    if (-not (Test-Path -LiteralPath $skillMd)) { Write-Warning "缺少 SKILL.md：$($_.Name)"; return }
    Convert-One -Path $skillMd -DirName $_.Name
    $count++
}

# 其余 md 去掉插件前缀
Get-ChildItem -LiteralPath $Out -Recurse -Filter *.md | Where-Object { $_.DirectoryName -ne $Out -or $_.Name -ne 'SKILL.md' } | ForEach-Object {
    $t = [System.IO.File]::ReadAllText($_.FullName, [System.Text.Encoding]::UTF8)
    $n = $t -replace 'superpowers:', '' -replace '~/.claude/skills/', '你的技能目录'
    if ($n -ne $t) { [System.IO.File]::WriteAllText($_.FullName, $n, (New-Object System.Text.UTF8Encoding($false))) }
}

# 挂上新增的工具映射
$usingMd = Join-Path $Out 'using-superpowers\SKILL.md'
if (Test-Path -LiteralPath $usingMd) {
    $u = [System.IO.File]::ReadAllText($usingMd, [System.Text.Encoding]::UTF8)
    if ($u -notmatch 'doubao-tools') {
        $anchor = "- Muse: ``references/muse-tools.md``"
        $add = "$anchor`n- 豆包（Doubao 工作模式）: ``references/doubao-tools.md```n- WorkBuddy: ``references/workbuddy-tools.md```n- DSH（DeepSeek Harness）: ``references/dsh-tools.md``"
        $u = $u.Replace($anchor, $add)
        [System.IO.File]::WriteAllText($usingMd, $u, (New-Object System.Text.UTF8Encoding($false)))
    }
}

# 把本仓库自带的工具映射文件放回 references
$refSrc = Join-Path $PSScriptRoot 'harness-refs'
$refDst = Join-Path $Out 'using-superpowers\references'
if (Test-Path -LiteralPath $refSrc) {
    New-Item -ItemType Directory -Path $refDst -Force | Out-Null
    Copy-Item -Path (Join-Path $refSrc '*.md') -Destination $refDst -Force
}

Write-Host "已处理 $count 个技能 -> $Out"

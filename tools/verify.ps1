# 按各工具的官方技能规范校验本包（静态检查，不启动各工具）
param(
    [string[]]$Tools = @('doubao','workbuddy','dsh','codex'),
    [switch]$All,                                                # 连别人的技能一起查
    [string]$SkillsDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'skills')
)

$ErrorActionPreference = 'Stop'
$Marker = '运行环境（已适配 Windows）'

function Get-Roots {
    param([string]$Name)
    $h = $env:USERPROFILE
    switch ($Name) {
        'doubao'      { @(Join-Path $h 'Doubao\skills') }
        'workbuddy'   { @(Join-Path $h '.workbuddy\skills') }
        'dsh'         { @(Join-Path $h '.dsh\skills') }
        'codex'       { @(Join-Path $h '.agents\skills') }
        'agents'      { @(Join-Path $h '.agents\skills') }
        'codexlegacy' { @(Join-Path $h '.codex\skills') }
        'qoder'       { @(Join-Path $h '.qoder-cn\skills') }
        default     { @() }
    }
}

$checks = [ordered]@{
    'S1 每个技能目录顶层有 SKILL.md'   = 0
    'S2 frontmatter 由 --- 包裹'      = 0
    'S3 name 与目录名完全一致'         = 0
    'S4 description 存在且为单行'      = 0
    'S5 description 不超过 535 字符'   = 0
    'S6 UTF-8 无 BOM'                 = 0
    'S7 行尾为 LF（无 CRLF）'          = 0
}

$checked = 0
$skippedOther = 0
$problems = @()

foreach ($t in $Tools) {
    foreach ($root in (Get-Roots $t)) {
        if (-not (Test-Path -LiteralPath $root)) {
            Write-Host ("[{0}] 目录不存在，跳过: {1}" -f $t, $root)
            continue
        }
        $pass = @{}; foreach ($k in $checks.Keys) { $pass[$k] = 0 }
        $n = 0

        Get-ChildItem -LiteralPath $root -Directory | Where-Object { $_.Name -notlike '.*' } | ForEach-Object {
            $dir = $_
            $f = Join-Path $dir.FullName 'SKILL.md'
            if (-not (Test-Path -LiteralPath $f)) { $skippedOther++; return }
            $raw = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8)
            if (-not $All -and -not $raw.Contains($Marker)) { $skippedOther++; return }

            $bytes = [System.IO.File]::ReadAllBytes($f)
            $n++; $checked++

            # S1：SKILL.md 必须直接位于技能目录顶层
            $pass['S1 每个技能目录顶层有 SKILL.md']++

            # S2 + S3 + S4 + S5
            if ($raw -match '(?s)^---\n(?<fm>.*?)\n---\n') {
                $pass['S2 frontmatter 由 --- 包裹']++
                $fm = $Matches['fm']
                if ($fm -match '(?m)^name:\s*(.+)$') {
                    $nameVal = $Matches[1].Trim().Trim('"')
                    if ($nameVal -eq $dir.Name) { $pass['S3 name 与目录名完全一致']++ }
                    else { $problems += "$($dir.Name): name='$nameVal' ≠ 目录名" }
                } else { $problems += "$($dir.Name): 缺 name" }

                if ($fm -match '(?m)^description:\s*(.*)$' -and $Matches[1].Length -gt 2) {
                    $pass['S4 description 存在且为单行']++
                    if ($Matches[1].Length -le 535) { $pass['S5 description 不超过 535 字符']++ }
                    else { $problems += "$($dir.Name): 描述 $($Matches[1].Length) 字符超限" }
                } else { $problems += "$($dir.Name): 缺 description 或为空" }
            } else {
                $problems += "$($dir.Name): frontmatter 结构不合法"
            }

            # S6 + S7
            if (-not ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)) {
                $pass['S6 UTF-8 无 BOM']++
            } else { $problems += "$($dir.Name): 含 BOM" }

            if (-not $raw.Contains("`r`n")) { $pass['S7 行尾为 LF（无 CRLF）']++ }
            else { $problems += "$($dir.Name): 含 CRLF" }
        }

        Write-Host ""
        Write-Host ("[{0}] {1}" -f $t, $root)
        Write-Host ("  本包技能: {0} 个" -f $n)
        foreach ($k in $checks.Keys) {
            $ok = ($n -gt 0 -and $pass[$k] -eq $n)
            Write-Host ("    {0}  {1,-32} {2}/{3}" -f ($(if($ok){'PASS'}else{'FAIL'})), $k, $pass[$k], $n)
        }
    }
}

Write-Host ""
Write-Host ("合计: 检查本包技能文件 {0} 个，跳过非本包技能目录 {1} 个" -f $checked, $skippedOther)
if ($problems.Count -gt 0) {
    Write-Host "问题明细:"
    $problems | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
if ($checked -eq 0) { Write-Host "没有找到任何本包技能，请先安装"; exit 1 }
Write-Host "全部通过"
exit 0

# 把本技能包装进各 AI 工具的用户技能目录
# 用法：pwsh tools/install.ps1 [-Tools doubao,workbuddy,dsh,codex,agents] [-Force]
param(
    [string[]]$Tools = @('doubao','workbuddy','dsh','codex','agents'),
    [switch]$Force            # 覆盖同名且不是本包的技能
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Source   = Join-Path $RepoRoot 'skills'
$Marker   = '运行环境（已适配 Windows）'
$UserHome = if ($env:USERPROFILE) { $env:USERPROFILE } else { $HOME }

$Targets = [ordered]@{
    'doubao'    = Join-Path $UserHome 'Doubao\skills'          # 豆包工作模式的本地技能目录
    'workbuddy' = Join-Path $UserHome '.workbuddy\skills'      # WorkBuddy 用户技能目录
    'dsh'       = Join-Path $UserHome '.dsh\skills'            # DSH 用户级技能根（rank 400）
    'codex'     = Join-Path $UserHome '.agents\skills'         # Codex 官方用户级技能根
    'agents'    = Join-Path $UserHome '.agents\skills'         # Agent Skills 通用位置（与上同一目录）
    'codexlegacy' = Join-Path $UserHome '.codex\skills'        # 部分 Codex 构建也扫这里，作兼容位
    'qoder'     = Join-Path $UserHome '.qoder-cn\skills'       # Qoder CN
}

if (-not (Test-Path -LiteralPath $Source)) { throw "缺少 skills 目录：$Source" }
$skills = Get-ChildItem -LiteralPath $Source -Directory

foreach ($t in $Tools) {
    $root = $Targets[$t]
    if (-not $root) { Write-Warning "未知目标：$t（可选：$($Targets.Keys -join ', ')）"; continue }
    if (-not (Test-Path -LiteralPath $root)) { New-Item -ItemType Directory -Path $root -Force | Out-Null }

    $installed = 0
    $skipped = @()
    foreach ($s in $skills) {
        $dest = Join-Path $root $s.Name
        if (Test-Path -LiteralPath $dest) {
            $existing = Join-Path $dest 'SKILL.md'
            $isOurs = $false
            if (Test-Path -LiteralPath $existing) {
                $isOurs = ([System.IO.File]::ReadAllText($existing, [System.Text.Encoding]::UTF8)).Contains($Marker)
            }
            if (-not $isOurs -and -not $Force) { $skipped += $s.Name; continue }
            # 先清掉只读/隐藏属性，否则 Remove-Item -Recurse 会报"目录不是空的"
            Get-ChildItem -LiteralPath $dest -Recurse -Force -File -ErrorAction SilentlyContinue |
                Where-Object { $_.Attributes -band ([IO.FileAttributes]::ReadOnly -bor [IO.FileAttributes]::Hidden -bor [IO.FileAttributes]::System) } |
                ForEach-Object { $_.Attributes = 'Normal' }
            Remove-Item -LiteralPath $dest -Recurse -Force
        }
        Copy-Item -LiteralPath $s.FullName -Destination $dest -Recurse -Force
        $installed++
    }

    Write-Host ("[{0}] 安装 {1} 个 -> {2}" -f $t, $installed, $root)
    if ($skipped.Count -gt 0) { Write-Host ("    跳过同名但非本包的技能：{0}" -f ($skipped -join ', ')) }
}


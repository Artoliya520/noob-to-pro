<#
.SYNOPSIS
  按角色清单把技能分发到本机各 Agent 全局技能目录。
.DESCRIPTION
  数据流：profiles/*.txt 清单 -> 解析技能源（custom > overrides > upstream 分层叠加）-> 备份目标 -> 写入。
  角色隔离硬校验：execution 禁止 cv-planner；planning 禁止写代码类技能。
  非 DryRun 写入前强制备份目标目录到 %USERPROFILE%\skill-backups\deploy-<时间戳>\。
.PARAMETER Profile
  execution（CodeBuddy/Trae 执行端）| planning（Antigravity 规划端）| hybrid（规划+写码全能端，opt-in）| all。
.PARAMETER DryRun
  只打印计划与角色隔离核验，不写任何文件。
.PARAMETER Prune
  删除目标目录中不在清单内的技能目录（默认不删未知文件；删除前已有全量备份）。
.PARAMETER ConfigPath
  目标配置 JSON，默认仓库根目录 local-targets.json（本机私有，已 gitignore）。
  每个目标支持 "enabled": true|false（缺省视为 true）；enabled=false 的目标
  直接 SKIP，不创建目录、不备份。
.PARAMETER Target
  按目标名精准分发（如 -Target codex 或 -Target claude-code,codex），缺省分发全部匹配目标。
#>
param(
  [ValidateSet('execution', 'planning', 'hybrid', 'all')][string]$Profile = 'all',
  [switch]$DryRun,
  [switch]$Prune,
  [string]$ConfigPath,
  [string[]]$Target
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
if (-not $ConfigPath) { $ConfigPath = Join-Path $repoRoot 'local-targets.json' }
if (-not (Test-Path -LiteralPath $ConfigPath)) {
  throw "找不到配置 $ConfigPath，请复制 local-targets.example.json 为 local-targets.json 并填入本机路径"
}

# 角色隔离黑名单：规划端不写代码，执行端不做总控规划
$planningForbidden = @('implement', 'implement-spec', 'tdd', 'prototype', 'wizard', 'pr', 'setup-pre-commit', 'migrate-to-shoehorn', 'scaffold-exercises', 'git-guardrails-claude-code')
$executionForbidden = @('cv-planner')

function Read-ProfileList([string]$name) {
  $path = Join-Path $repoRoot "profiles\$name.txt"
  if (-not (Test-Path -LiteralPath $path)) { throw "缺少清单文件: $path" }
  @(Get-Content -LiteralPath $path -Encoding utf8 | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') })
}

# 分层解析技能源目录：custom 最后叠加（最高优先级）> overrides 覆盖同名 > upstream 原版
function Resolve-SkillSource([string]$name) {
  foreach ($layer in @('custom', 'overrides', 'upstream')) {
    $p = Join-Path $repoRoot "skills\$layer\$name"
    if (Test-Path -LiteralPath $p) { return @{ Path = $p; Layer = $layer } }
  }
  throw "清单中的技能 '$name' 在 skills/{upstream,overrides,custom} 均不存在"
}

function Get-DirFingerprint([string]$dir) {
  $map = @{}
  if (-not (Test-Path -LiteralPath $dir)) { return $map }
  Get-ChildItem -LiteralPath $dir -Recurse -File | ForEach-Object {
    $map[$_.FullName.Substring($dir.Length + 1)] = (Get-FileHash -LiteralPath $_.FullName -Algorithm MD5).Hash
  }
  return $map
}

function Test-SameTree([hashtable]$a, [hashtable]$b) {
  if ($a.Count -ne $b.Count) { return $false }
  foreach ($k in $a.Keys) { if (-not $b.ContainsKey($k) -or $a[$k] -ne $b[$k]) { return $false } }
  return $true
}

$lists = @{
  execution = Read-ProfileList 'execution'
  planning  = Read-ProfileList 'planning'
  hybrid    = Read-ProfileList 'hybrid'
}
# 硬校验角色隔离，违规直接终止（hybrid 为显式 opt-in 全能模式，不适用互斥校验）
foreach ($bad in $executionForbidden) {
  if ($lists.execution -contains $bad) { throw "角色隔离违规：execution 清单包含 '$bad'" }
}
foreach ($bad in $planningForbidden) {
  if ($lists.planning -contains $bad) { throw "角色隔离违规：planning 清单包含写代码类技能 '$bad'" }
}
# 空清单 + -Prune 会把该角色所有目标目录清空，属于危险组合，直接禁止
if ($Prune) {
  foreach ($role in @('execution', 'planning', 'hybrid')) {
    if ($Profile -in @($role, 'all') -and @($lists[$role]).Count -eq 0) {
      throw "profiles\$role.txt 清单为空，禁止 -Prune（会清空该角色的目标技能目录）"
    }
  }
}

$config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding utf8 | ConvertFrom-Json
# 配置结构 fail-fast：空配置 / 缺少 targets / targets 为空均给出友好报错
if ($null -eq $config) {
  throw "配置 $ConfigPath 内容为空，请参考 local-targets.example.json 填写 targets 目标数组"
}
if ($null -eq $config.PSObject.Properties['targets'] -or $null -eq $config.targets -or @($config.targets).Count -eq 0) {
  throw "配置 $ConfigPath 缺少 targets 或 targets 为空，请参考 local-targets.example.json 至少填写一个目标"
}
# 逐目标硬校验：profile 只允许 execution/planning/hybrid，path 必须非空
foreach ($tgt in $config.targets) {
  if ($tgt.profile -notin @('execution', 'planning', 'hybrid')) {
    throw "目标 '$($tgt.name)' 的 profile 非法: '$($tgt.profile)'（只允许 execution、planning 或 hybrid）"
  }
  if ([string]::IsNullOrWhiteSpace([string]$tgt.path)) {
    throw "目标 '$($tgt.name)' 的 path 为空，请在配置中填入该 Agent 的技能目录路径"
  }
}
# -Target 名称 fail-fast：拼错目标名立即报错，避免静默空跑
if ($Target) {
  $unknown = @($Target | Where-Object { $config.targets.name -notcontains $_ })
  if ($unknown.Count -gt 0) { throw "配置中不存在目标: $($unknown -join ', ')（可用: $($config.targets.name -join ', ')）" }
}
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupRoot = Join-Path $env:USERPROFILE "skill-backups\deploy-$stamp"
$mode = if ($DryRun) { 'DRY-RUN（只打印，不写入）' } else { '实际写入' }
Write-Host "== deploy.ps1 | Profile=$Profile | $mode | Prune=$Prune =="

# 注意：循环变量用 $tgt 而非 $target——PowerShell 变量名不区分大小写，
# $target 会与 [string[]]$Target 参数撞名并被强制转型，导致循环对象损坏
foreach ($tgt in $config.targets) {
  if ($Profile -ne 'all' -and $tgt.profile -ne $Profile) { continue }
  if ($Target -and $Target -notcontains $tgt.name) { continue }
  # enabled 缺省视为 true（向后兼容）；禁用目标严禁创建目录或备份
  $enabled = if ($null -ne $tgt.PSObject.Properties['enabled']) { [bool]$tgt.enabled } else { $true }
  if (-not $enabled) {
    Write-Host "`n-- 目标 [$($tgt.name)] SKIP (disabled)（未启用，不创建目录、不备份）"
    continue
  }
  $skillNames = $lists[$tgt.profile]
  $dest = [Environment]::ExpandEnvironmentVariables($tgt.path)
  $note = if ($tgt.PSObject.Properties['note']) { " | $($tgt.note)" } else { '' }
  Write-Host "`n-- 目标 [$($tgt.name)] profile=$($tgt.profile)$note -> $dest （清单 $($skillNames.Count) 项）"

  # 逐技能分类：新增 / 更新 / 不变
  $plan = @()
  foreach ($name in $skillNames) {
    $src = Resolve-SkillSource $name
    $dstSkill = Join-Path $dest $name
    $action = if (-not (Test-Path -LiteralPath $dstSkill)) { 'ADD' }
      elseif (Test-SameTree (Get-DirFingerprint $src.Path) (Get-DirFingerprint $dstSkill)) { 'SAME' }
      else { 'UPDATE' }
    $plan += [pscustomobject]@{ Name = $name; Layer = $src.Layer; Src = $src.Path; Dst = $dstSkill; Action = $action }
  }
  $extra = @()
  if (Test-Path -LiteralPath $dest) {
    $extra = @((Get-ChildItem -LiteralPath $dest -Directory).Name | Where-Object { $skillNames -notcontains $_ })
  }
  foreach ($p in $plan) { Write-Host ("  [{0}] {1} ({2})" -f $p.Action, $p.Name, $p.Layer) }
  Write-Host ("  统计: ADD={0} UPDATE={1} SAME={2}" -f @($plan | Where-Object Action -eq 'ADD').Count, @($plan | Where-Object Action -eq 'UPDATE').Count, @($plan | Where-Object Action -eq 'SAME').Count)
  if ($extra.Count -gt 0) {
    $verb = if ($Prune) { '将删除(-Prune)' } else { '保留不动（本地私有技能）' }
    Write-Host "  清单外目录 ${verb}: $($extra -join ', ')"
  }
  # 角色隔离核验输出
  $names = $plan.Name
  if ($tgt.profile -eq 'execution') {
    Write-Host ("  隔离核验: cv-planner 在清单中 = {0}（必须 False）" -f ($names -contains 'cv-planner'))
  } elseif ($tgt.profile -eq 'planning') {
    Write-Host ("  隔离核验: implement 在清单中 = {0}（必须 False）" -f ($names -contains 'implement'))
  } else {
    Write-Host ("  模式核验: hybrid 全能清单（cv-planner={0}，implement={1}；只读规划时以 cv-planner 边界为准）" -f ($names -contains 'cv-planner'), ($names -contains 'implement'))
  }

  if ($DryRun) { continue }

  # 写入前强制全量备份目标目录
  if (Test-Path -LiteralPath $dest) {
    $bk = Join-Path $backupRoot $tgt.name
    New-Item -ItemType Directory -Path $bk -Force | Out-Null
    Copy-Item -LiteralPath $dest -Destination (Join-Path $bk 'skills') -Recurse -Force
    Write-Host "  已备份 -> $bk\skills"
  } else {
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
  }
  # 同名技能先删后拷，保证与源完全一致（无旧文件残留）
  foreach ($p in $plan) {
    if ($p.Action -eq 'SAME') { continue }
    if (Test-Path -LiteralPath $p.Dst) { Remove-Item -LiteralPath $p.Dst -Recurse -Force }
    Copy-Item -LiteralPath $p.Src -Destination $p.Dst -Recurse -Force
  }
  if ($Prune) {
    foreach ($e in $extra) { Remove-Item -LiteralPath (Join-Path $dest $e) -Recurse -Force }
  }
  $finalCount = (Get-ChildItem -LiteralPath $dest -Directory).Count
  Write-Host "  写入完成，目标目录现有技能数: $finalCount"
}
Write-Host "`n== deploy 结束 =="
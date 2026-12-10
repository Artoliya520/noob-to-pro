<#
.SYNOPSIS
  同步上游 mattpocock/skills 最新原版，重建 skills/upstream/ 并更新 UPSTREAM_META.json。
.DESCRIPTION
  数据流：浅克隆上游 -> 提取 engineering/misc/productivity 正式技能 -> 重建 upstream/ -> 对比新旧差异。
  绝不触碰 skills/overrides/ 与 skills/custom/；结束时打印新增/删除/变更及与 overrides 的潜在冲突。
.PARAMETER GitPath
  git.exe 完整路径（PATH 中找不到 git 时手动指定）。
#>
param(
  [string]$GitPath
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$upstreamDir = Join-Path $repoRoot 'skills\upstream'
$overridesDir = Join-Path $repoRoot 'skills\overrides'
$metaPath = Join-Path $repoRoot 'UPSTREAM_META.json'
$categories = @('engineering', 'misc', 'productivity')   # in-progress 半成品与 deprecated 不入库

# 解析 git：优先显式参数 -> PATH -> 常见安装位置
function Resolve-Git([string]$explicit) {
  if ($explicit) {
    if (Test-Path -LiteralPath $explicit) { return $explicit }
    throw "指定的 GitPath 不存在: $explicit"
  }
  $cmd = Get-Command git -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  foreach ($c in @("$env:ProgramFiles\Git\cmd\git.exe", "${env:ProgramFiles(x86)}\Git\cmd\git.exe", "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe")) {
    if (Test-Path -LiteralPath $c) { return $c }
  }
  throw '找不到 git，请用 -GitPath 指定 git.exe 完整路径'
}

# 目录指纹：相对路径 -> MD5，用于判断技能内容是否变化
function Get-DirFingerprint([string]$dir) {
  $map = @{}
  if (-not (Test-Path -LiteralPath $dir)) { return $map }
  Get-ChildItem -LiteralPath $dir -Recurse -File | ForEach-Object {
    $map[$_.FullName.Substring($dir.Length + 1)] = (Get-FileHash -LiteralPath $_.FullName -Algorithm MD5).Hash
  }
  return $map
}

$git = Resolve-Git $GitPath
$temp = Join-Path $env:TEMP ("mp-sync-" + [guid]::NewGuid().ToString('N'))
try {
  & $git clone --depth 1 https://github.com/mattpocock/skills.git $temp
  if ($LASTEXITCODE -ne 0) { throw "git clone 失败 (exit $LASTEXITCODE)" }
  $sha = & $git -C $temp rev-parse HEAD
  $cdate = & $git -C $temp log -1 --format='%cI'

  # 旧 upstream 指纹（按技能名）
  $old = @{}
  if (Test-Path -LiteralPath $upstreamDir) {
    Get-ChildItem -LiteralPath $upstreamDir -Directory | ForEach-Object { $old[$_.Name] = Get-DirFingerprint $_.FullName }
  }

  # 重建 upstream/（只重建本目录，overrides/custom 不动）
  if (Test-Path -LiteralPath $upstreamDir) { Remove-Item -LiteralPath $upstreamDir -Recurse -Force }
  New-Item -ItemType Directory -Path $upstreamDir -Force | Out-Null
  $new = @{}
  foreach ($cat in $categories) {
    Get-ChildItem -LiteralPath (Join-Path $temp "skills\$cat") -Directory | ForEach-Object {
      Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $upstreamDir $_.Name) -Recurse -Force
      $new[$_.Name] = Get-DirFingerprint (Join-Path $upstreamDir $_.Name)
    }
  }

  # 保留上游原版 MIT 许可证声明（重建 upstream/ 后必须同步复制，开源合规不可丢）
  Copy-Item -LiteralPath (Join-Path $temp 'LICENSE') -Destination (Join-Path $upstreamDir 'LICENSE') -Force

  # 更新元数据
  $meta = [ordered]@{
    upstream_repo        = 'https://github.com/mattpocock/skills'
    commit               = $sha
    commit_date          = $cdate
    synced_at            = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'")
    upstream_skill_count = $new.Count
    categories_included  = $categories
    categories_skipped   = @('in-progress', 'deprecated')
  }
  $meta | ConvertTo-Json | Out-File -LiteralPath $metaPath -Encoding utf8NoBOM

  # 差异报告
  $added = @($new.Keys | Where-Object { -not $old.ContainsKey($_) } | Sort-Object)
  $removed = @($old.Keys | Where-Object { -not $new.ContainsKey($_) } | Sort-Object)
  $changed = @($new.Keys | Where-Object {
    $old.ContainsKey($_) -and (
      ($old[$_].Count -ne $new[$_].Count) -or
      @($old[$_].Keys | Where-Object { -not $new[$_].ContainsKey($_) -or $old[$_][$_] -ne $new[$_][$_] }).Count -gt 0 -or
      @($new[$_].Keys | Where-Object { -not $old[$_].ContainsKey($_) }).Count -gt 0
    )
  } | Sort-Object)

  Write-Host "== 同步完成: commit $sha ($cdate) =="
  Write-Host "新增 ($($added.Count)): $($added -join ', ')"
  Write-Host "删除 ($($removed.Count)): $($removed -join ', ')"
  Write-Host "变更 ($($changed.Count)): $($changed -join ', ')"

  # overrides 冲突提示：上游有变更/删除且本地存在同名覆写时需要人工三方合并
  if (Test-Path -LiteralPath $overridesDir) {
    $ovNames = (Get-ChildItem -LiteralPath $overridesDir -Directory -ErrorAction SilentlyContinue).Name
    $conflicts = @(($changed + $removed) | Where-Object { $ovNames -contains $_ } | Sort-Object -Unique)
    if ($conflicts.Count -gt 0) {
      Write-Host "!! overrides 潜在冲突（上游已变更/删除，请人工三方合并）: $($conflicts -join ', ')"
    } else {
      Write-Host 'overrides 无潜在冲突。'
    }
  }
}
finally {
  if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
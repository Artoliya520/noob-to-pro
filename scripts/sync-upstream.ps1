<#
.SYNOPSIS
  同步上游 mattpocock/skills 最新原版，重建 skills/upstream/ 并更新 UPSTREAM_META.json。
.DESCRIPTION
  数据流：浅克隆上游 -> 提取 engineering/misc/productivity 正式技能 -> staging 暂存 -> 全部成功后替换 upstream/ -> 对比新旧差异。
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
# staging 与 upstream 同盘：先完整复制到 staging，全部成功后才一次性替换正式目录
$staging = Join-Path $repoRoot ('skills\.upstream-staging-' + [guid]::NewGuid().ToString('N'))
try {
  & $git clone --quiet --depth 1 https://github.com/mattpocock/skills.git $temp
  if ($LASTEXITCODE -ne 0) { throw "git clone 失败 (exit $LASTEXITCODE)" }
  $sha = & $git -C $temp rev-parse HEAD
  $cdate = & $git -C $temp log -1 --format='%cI'

  # 旧 upstream 指纹（按技能名）
  $old = @{}
  if (Test-Path -LiteralPath $upstreamDir) {
    Get-ChildItem -LiteralPath $upstreamDir -Directory | ForEach-Object { $old[$_.Name] = Get-DirFingerprint $_.FullName }
  }

  # 先把全部技能复制到 staging/：克隆或任何复制失败都不会动现有 upstream/（overrides/custom 始终不动）
  New-Item -ItemType Directory -Path $staging -Force | Out-Null
  $new = @{}
  foreach ($cat in $categories) {
    Get-ChildItem -LiteralPath (Join-Path $temp "skills\$cat") -Directory | ForEach-Object {
      Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $staging $_.Name) -Recurse -Force
      $new[$_.Name] = Get-DirFingerprint (Join-Path $staging $_.Name)
    }
  }

  # 保留上游原版 MIT 许可证声明（重建 upstream/ 后必须同步复制，开源合规不可丢）
  Copy-Item -LiteralPath (Join-Path $temp 'LICENSE') -Destination (Join-Path $staging 'LICENSE') -Force

  # 全部成功后再替换 upstream/：旧目录先改名保底，staging 移入正式位置；移入失败则回滚旧目录
  $retired = $null
  if (Test-Path -LiteralPath $upstreamDir) {
    $retired = "$upstreamDir.old"
    if (Test-Path -LiteralPath $retired) { Remove-Item -LiteralPath $retired -Recurse -Force }
    Move-Item -LiteralPath $upstreamDir -Destination $retired
  }
  try {
    Move-Item -LiteralPath $staging -Destination $upstreamDir
  } catch {
    if ($retired) { Move-Item -LiteralPath $retired -Destination $upstreamDir }
    throw
  }
  if ($retired) { Remove-Item -LiteralPath $retired -Recurse -Force }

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
  # WriteAllText 显式无 BOM UTF-8：Out-File -Encoding utf8NoBOM 仅 PS7 支持，5.1 会报错
  [IO.File]::WriteAllText($metaPath, ($meta | ConvertTo-Json), (New-Object Text.UTF8Encoding $false))

  # 差异报告
  $added = @($new.Keys | Where-Object { -not $old.ContainsKey($_) } | Sort-Object)
  $removed = @($old.Keys | Where-Object { -not $new.ContainsKey($_) } | Sort-Object)
  # 显式循环替代嵌套 $_：内层 Where-Object 的 $_ 会遮蔽外层技能名，导致差异误判
  $changed = @($(foreach ($name in $new.Keys) {
    if (-not $old.ContainsKey($name)) { continue }
    $oldFiles = $old[$name]
    $newFiles = $new[$name]
    $isChanged = ($oldFiles.Count -ne $newFiles.Count)
    if (-not $isChanged) {
      # 数量相等时单向核对即可：旧键全部在新键中且哈希一致 => 键集必然一致
      foreach ($f in $oldFiles.Keys) {
        if (-not $newFiles.ContainsKey($f) -or $oldFiles[$f] -ne $newFiles[$f]) { $isChanged = $true; break }
      }
    }
    if ($isChanged) { $name }
  }) | Sort-Object)

  Write-Host "== 同步完成: commit $sha ($cdate) =="
  Write-Host "新增 ($($added.Count)): $($added -join ', ')"
  Write-Host "删除 ($($removed.Count)): $($removed -join ', ')"
  Write-Host "变更 ($($changed.Count)): $($changed -join ', ')"
  if ($added.Count -gt 0) {
    Write-Host '提示：上游有新增技能，请同步更新 profiles/*.txt（按需加入 execution / planning 清单）后再运行 deploy.ps1。'
  }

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
  if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
}
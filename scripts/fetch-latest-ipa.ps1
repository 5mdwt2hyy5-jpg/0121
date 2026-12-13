#requires -Version 5.1
<#
.SYNOPSIS
  Download the newest successful GlassKit IPA from GitHub Actions and verify it.

.DESCRIPTION
  Only uses GitHub authentication (gh). It never asks for, stores or forwards an
  Apple ID password or verification code. Signing is still done by you in 爱思助手.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\fetch-latest-ipa.ps1
#>
[CmdletBinding()]
param(
    [string]$Repo = "5mdwt2hyy5-jpg/0121",
    [string]$Workflow = "ios.yml",
    [string]$ArtifactName = "GlassKit-unsigned-ipa",
    [string]$Destination = "$env:USERPROFILE\Desktop"
)

$ErrorActionPreference = "Stop"
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

function Resolve-Gh {
    $command = Get-Command gh -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    $portable = Join-Path $env:LOCALAPPDATA "gh-portable\bin\gh.exe"
    if (Test-Path $portable) { return $portable }
    throw "gh (GitHub CLI) 未找到。安装 gh 后执行 gh auth login（只登录 GitHub，不涉及 Apple ID）。"
}

$gh = Resolve-Gh
& $gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
    throw "gh 未登录 GitHub。请执行：gh auth login（选择 GitHub.com，浏览器/设备码登录）。"
}

Write-Host "查询最近一次成功的构建..." -ForegroundColor Cyan
$runsJson = & $gh run list -R $Repo --workflow $Workflow --status success --limit 1 --json databaseId,displayTitle,headSha,createdAt,number
$runs = @($runsJson | ConvertFrom-Json)
if ($runs.Count -eq 0 -or -not $runs[0]) {
    throw "没有找到成功的构建。请先在 GitHub Actions 里运行 iOS Build。"
}
$run = $runs[0]
Write-Host ("run #{0}  {1}  {2}" -f $run.number, $run.createdAt, $run.displayTitle)

$temp = Join-Path $env:TEMP ("glasskit-ipa-" + $run.databaseId)
Remove-Item $temp -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $temp -Force | Out-Null

Write-Host "下载 IPA artifact..." -ForegroundColor Cyan
& $gh run download $run.databaseId -R $Repo -n $ArtifactName -D $temp
if ($LASTEXITCODE -ne 0) { throw "artifact 下载失败。" }

$ipa = Get-ChildItem $temp -Filter *.ipa -File | Select-Object -First 1
if (-not $ipa) { throw "artifact 中没有 IPA 文件。" }

$infoJson = & python (Join-Path $scriptRoot "ipa_info.py") $ipa.FullName
if ($LASTEXITCODE -ne 0) { throw "无法读取 IPA 内的 Info.plist。" }
$info = $infoJson | ConvertFrom-Json

if ($info.bundleId -ne "com.glasskit.app") {
    throw "Bundle ID 异常：$($info.bundleId)（应为 com.glasskit.app）"
}

$outName = "GlassKit-$($info.version)-$($info.build)-unsigned.ipa"
$outPath = Join-Path $Destination $outName
Copy-Item $ipa.FullName $outPath -Force

$dist = Join-Path $projectRoot "dist"
New-Item -ItemType Directory -Path $dist -Force | Out-Null
Copy-Item $ipa.FullName (Join-Path $dist "GlassKit-unsigned.ipa") -Force

Write-Host "校验 IPA..." -ForegroundColor Cyan
$reportPath = Join-Path $Destination "GlassKit-ipa-report.txt"
python (Join-Path $scriptRoot "verify_ipa.py") `
    --ipa $outPath `
    --expected-bundle-id "com.glasskit.app" `
    --expected-version $info.version `
    --expected-build $info.build `
    --report $reportPath
if ($LASTEXITCODE -ne 0) {
    throw "IPA 校验失败，详情见 $reportPath"
}

Write-Host ""
Write-Host "已就绪：$outPath" -ForegroundColor Green
Write-Host "版本：$($info.version)  Build：$($info.build)  Bundle：$($info.bundleId)"
Write-Host "校验报告：$reportPath"
Write-Host ""
Write-Host "下一步：打开爱思助手 → 工具箱 → IPA 签名 → 选择上面的 IPA → 使用已保存的 Apple ID 签名 → 安装。"
Write-Host "覆盖安装（不卸载）即可保留本地数据。" -ForegroundColor Yellow

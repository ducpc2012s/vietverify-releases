<#
.SYNOPSIS
  Publish a locally built VietVerify Windows MSI + Portable ZIP to ducpc2012s/vietverify-releases
  and update its auto-update channel manifest JSON.
#>
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('vietverigrid', 'vietveriword', 'vietvericad')]
  [string] $AppSlug,

  [Parameter(Mandatory = $true)]
  [ValidateSet('VietVeriGrid', 'VietVeriWord', 'VietVeriCAD')]
  [string] $AppName,

  [Parameter(Mandatory = $true)]
  [string] $Version,

  [Parameter(Mandatory = $true)]
  [string] $MsiPath,

  [string] $ZipPath = '',
  [string] $Notes = '',
  [string] $ReleaseRepo = 'ducpc2012s/vietverify-releases'
)

$ErrorActionPreference = 'Stop'
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$MsiFull = (Resolve-Path $MsiPath).Path
$MsiName = Split-Path -Leaf $MsiFull
$MsiHash = (Get-FileHash -Algorithm SHA256 $MsiFull).Hash.ToLowerInvariant()
$MsiSize = (Get-Item $MsiFull).Length

$Tag = "$AppSlug-v$Version"
$TempDir = Join-Path ([System.IO.Path]::GetTempPath()) "vv-pub-$AppSlug-$PID"
New-Item -ItemType Directory -Force -Path $TempDir | Out-Null

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$SumLines = [System.Collections.Generic.List[string]]::new()
$SumLines.Add("$MsiHash  $MsiName")
$UploadFiles = [System.Collections.Generic.List[string]]::new()
$UploadFiles.Add($MsiFull)

if ($ZipPath -and (Test-Path -LiteralPath $ZipPath)) {
  $ZipFull = (Resolve-Path $ZipPath).Path
  $ZipName = Split-Path -Leaf $ZipFull
  $ZipHash = (Get-FileHash -Algorithm SHA256 $ZipFull).Hash.ToLowerInvariant()
  $SumLines.Add("$ZipHash  $ZipName")
  $UploadFiles.Add($ZipFull)
}

$SumsFile = Join-Path $TempDir 'SHA256SUMS.txt'
[System.IO.File]::WriteAllText($SumsFile, (($SumLines -join "`n") + "`n"), $utf8NoBom)
$UploadFiles.Add($SumsFile)

$ReleaseNotes = if ($Notes.Trim()) {
  $Notes.Trim()
} else {
  "Phát hành chính thức $AppName $Version (Windows x64 MSI & Portable ZIP)."
}

Write-Output "==> Publishing GitHub Release $Tag on $ReleaseRepo"
$prevPref = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
gh release view $Tag --repo $ReleaseRepo *> $null
$exists = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = $prevPref

if ($exists) {
  gh release upload $Tag @UploadFiles --repo $ReleaseRepo --clobber
  if ($LASTEXITCODE -ne 0) { throw "gh release upload failed" }
  gh release edit $Tag --repo $ReleaseRepo --title "$AppName v$Version" --notes $ReleaseNotes
  if ($LASTEXITCODE -ne 0) { throw "gh release edit failed" }
} else {
  gh release create $Tag @UploadFiles --repo $ReleaseRepo --title "$AppName v$Version" --notes $ReleaseNotes
  if ($LASTEXITCODE -ne 0) { throw "gh release create failed" }
}

$ChannelsDir = Join-Path $RepoRoot 'channels'
New-Item -ItemType Directory -Force -Path $ChannelsDir | Out-Null

$Manifest = [ordered]@{
  app         = $AppSlug
  name        = $AppName
  version     = $Version
  pub_date    = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd')
  notes       = $ReleaseNotes
  release_url = "https://github.com/$ReleaseRepo/releases/tag/$Tag"
  platforms   = [ordered]@{
    'windows-x64' = [ordered]@{
      url    = "https://github.com/$ReleaseRepo/releases/download/$Tag/$MsiName"
      sha256 = $MsiHash
      size   = $MsiSize
    }
  }
}

$ManifestPath = Join-Path $ChannelsDir "$AppSlug.json"
[System.IO.File]::WriteAllText($ManifestPath, (($Manifest | ConvertTo-Json -Depth 6) + "`n"), $utf8NoBom)
Write-Output "==> Updated $ManifestPath"
Remove-Item -Recurse -Force $TempDir -ErrorAction SilentlyContinue

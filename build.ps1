$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$dist = Join-Path $root "dist"
$firefoxManifest = Join-Path $root "manifest.json"
$chromeManifest = Join-Path $root "manifest.chrome.json"

$firefox = Get-Content -Raw -LiteralPath $firefoxManifest | ConvertFrom-Json
$chrome = Get-Content -Raw -LiteralPath $chromeManifest | ConvertFrom-Json

if ($firefox.version -ne $chrome.version) {
  throw "Firefox and Chrome manifest versions must match."
}

$version = $firefox.version
$sharedFiles = @(
  "content.js",
  "icons/flags"
)

function Assert-InDist {
  param(
    [Parameter(Mandatory)]
    [string] $Path
  )

  $resolvedDist = [System.IO.Path]::GetFullPath($dist)
  $resolvedPath = [System.IO.Path]::GetFullPath($Path)
  $distPrefix = $resolvedDist.TrimEnd("\", "/") + [System.IO.Path]::DirectorySeparatorChar

  if (-not $resolvedPath.StartsWith($distPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to modify a path outside dist: $resolvedPath"
  }
}

function New-ExtensionPackage {
  param(
    [Parameter(Mandatory)]
    [string] $Browser,

    [Parameter(Mandatory)]
    [string] $Manifest,

    [Parameter(Mandatory)]
    [string[]] $BrowserFiles
  )

  $stage = Join-Path $dist "$Browser-stage"
  $archive = Join-Path $dist "wrong-layout-$Browser-$version.zip"

  Assert-InDist $stage
  Assert-InDist $archive

  if (Test-Path -LiteralPath $stage) {
    Remove-Item -LiteralPath $stage -Recurse -Force
  }

  New-Item -ItemType Directory -Path $stage -Force | Out-Null
  Copy-Item -LiteralPath $Manifest -Destination (Join-Path $stage "manifest.json")

  foreach ($item in $sharedFiles + $BrowserFiles) {
    $source = Join-Path $root $item
    $destination = Join-Path $stage $item
    $parent = Split-Path -Parent $destination

    New-Item -ItemType Directory -Path $parent -Force | Out-Null
    Copy-Item -LiteralPath $source -Destination $destination -Recurse
  }

  if (Test-Path -LiteralPath $archive) {
    Remove-Item -LiteralPath $archive -Force
  }

  Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $archive
  Remove-Item -LiteralPath $stage -Recurse -Force

  Write-Host "Built $archive"
}

New-Item -ItemType Directory -Path $dist -Force | Out-Null

New-ExtensionPackage `
  -Browser "firefox" `
  -Manifest $firefoxManifest `
  -BrowserFiles @("icons/icon.svg")

New-ExtensionPackage `
  -Browser "chrome" `
  -Manifest $chromeManifest `
  -BrowserFiles @("icons/chrome")

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$dist = Join-Path $root "dist"
$firefoxManifest = Join-Path $root "manifest.json"
$chromeManifest = Join-Path $root "manifest.chrome.json"

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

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

  $archive = Join-Path $dist "wrong-layout-$Browser-$version.zip"

  Assert-InDist $archive

  if (Test-Path -LiteralPath $archive) {
    Remove-Item -LiteralPath $archive -Force
  }

  $stream = [System.IO.File]::Open(
    $archive,
    [System.IO.FileMode]::CreateNew
  )
  $zip = [System.IO.Compression.ZipArchive]::new(
    $stream,
    [System.IO.Compression.ZipArchiveMode]::Create
  )

  try {
    $files = @(
      @{
        Source = $Manifest
        Entry = "manifest.json"
      }
    )

    foreach ($item in $sharedFiles + $BrowserFiles) {
      $source = Join-Path $root $item

      if (Test-Path -LiteralPath $source -PathType Container) {
        $files += Get-ChildItem -LiteralPath $source -File -Recurse |
          ForEach-Object {
            $relativePath = $_.FullName.Substring(
              $root.TrimEnd("\", "/").Length + 1
            )

            @{
              Source = $_.FullName
              Entry = $relativePath.Replace("\", "/")
            }
          }
      } else {
        $files += @{
          Source = $source
          Entry = $item.Replace("\", "/")
        }
      }
    }

    foreach ($file in $files) {
      [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
        $zip,
        $file.Source,
        $file.Entry,
        [System.IO.Compression.CompressionLevel]::Optimal
      ) | Out-Null
    }
  } finally {
    $zip.Dispose()
    $stream.Dispose()
  }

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

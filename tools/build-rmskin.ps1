<#
  Builds a Rainmeter .rmskin package of Realmforge into dist\.

  Only files tracked by Git under Skins/Realmforge are packaged, plus the
  repository's license files (LICENSE -> Skins\Realmforge\LICENSE.txt and
  LICENSE-ARTWORK.md -> Skins\Realmforge\LICENSE-ARTWORK.md) (as checked
  out, so UTF-16 files keep their working-tree encoding). Nothing from the
  user data folder (%APPDATA%\Rainmeter\Realmforge: settings, Credentials.ini,
  WeatherCache.ini) can be included.

  On install, Rainmeter loads Realmforge\Setup\Step1.ini: the first-run
  wizard. This script does not publish anything.

  Format: a ZIP archive containing RMSKIN.ini and Skins\..., followed by a
  16-byte footer: archive size (uint64, little-endian), one flags byte (0)
  and the 7 bytes "RMSKIN\0".
#>
param([string]$Version)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

if (-not $Version) {
  $line = Select-String -Path 'Skins\Realmforge\@Resources\Core\Defaults.inc' -Pattern '^RF_Version=(.+)$'
  $Version = $line.Matches[0].Groups[1].Value.Trim()
}

$dirty = git status --porcelain -- Skins/Realmforge
if ($dirty) { Write-Warning "Uncommitted changes under Skins/Realmforge are packaged as they are on disk:`n$($dirty -join "`n")" }

$files = git ls-files -- Skins/Realmforge | Where-Object { $_ -notmatch '/_Probe/' }
if (-not $files) { throw 'No tracked skin files found.' }

$stage = Join-Path ([IO.Path]::GetTempPath()) ("rf_rmskin_" + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $stage | Out-Null
try {
  foreach ($f in $files) {
    $dest = Join-Path $stage $f
    New-Item -ItemType Directory (Split-Path $dest) -Force | Out-Null
    Copy-Item -LiteralPath $f -Destination $dest
  }
  # License files travel with the installed skin.
  foreach ($l in @(@('LICENSE', 'LICENSE.txt'), @('LICENSE-ARTWORK.md', 'LICENSE-ARTWORK.md'))) {
    if (-not (git ls-files -- $l[0])) { throw "$($l[0]) is not tracked by Git." }
    Copy-Item -LiteralPath $l[0] -Destination (Join-Path $stage "Skins\Realmforge\$($l[1])")
  }
  @"
[rmskin]
Name=Realmforge
Author=Raven Six Creative
Version=$Version
MinimumRainmeter=4.5.0
MinimumWindows=10.0
LoadType=Skin
Load=Realmforge\Setup\Step1.ini
"@ | Set-Content (Join-Path $stage 'RMSKIN.ini') -Encoding unicode

  New-Item -ItemType Directory 'dist' -Force | Out-Null
  $out = Join-Path $root "dist\Realmforge_$Version.rmskin"
  $zip = "$out.zip"
  Remove-Item $out, $zip -ErrorAction SilentlyContinue
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::CreateFromDirectory($stage, $zip, [IO.Compression.CompressionLevel]::Optimal, $false)

  $bytes = [IO.File]::ReadAllBytes($zip)
  $footer = [BitConverter]::GetBytes([UInt64]$bytes.Length) + [byte]0 + [Text.Encoding]::ASCII.GetBytes("RMSKIN") + [byte]0
  [IO.File]::WriteAllBytes($out, [byte[]]($bytes + $footer))
  Remove-Item $zip
  "$out ($($files.Count) files, $([Math]::Round((Get-Item $out).Length / 1KB)) KB)"
} finally {
  Remove-Item -Recurse -Force $stage
}

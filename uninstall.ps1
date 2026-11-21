#Requires -Version 7
param(
  [Parameter(Mandatory = $true)]
  [string]$GameDirectory
)

$ErrorActionPreference = "Stop"

$runningGame = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue
if ($runningGame) {
  throw "Cyberpunk2077 is running. Close the game before uninstalling NaxAutoLoot."
}

if (-not (Test-Path -LiteralPath $GameDirectory)) {
  throw "Game directory not found: $GameDirectory"
}

$manifestPath = Join-Path $GameDirectory "NaxAutoLoot.uninstall.json"
$defaultRelativePaths = @(
  "r6/scripts/NaxAutoLoot/NaxAutoLoot.reds",
  "bin/x64/plugins/cyber_engine_tweaks/mods/NaxAutoLoot/init.lua"
)

$relativePaths = $defaultRelativePaths
if (Test-Path -LiteralPath $manifestPath) {
  $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
  if ($manifest.installedFiles) {
    $relativePaths = @($manifest.installedFiles | ForEach-Object { $_.relativePath })
  }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$uninstallBackupDir = Join-Path $PSScriptRoot ("build\uninstall-backups\NaxAutoLoot-$timestamp")

foreach ($rel in $relativePaths) {
  $target = Join-Path $GameDirectory ($rel.Replace("/", "\"))
  if (Test-Path -LiteralPath $target) {
    $backupTarget = Join-Path $uninstallBackupDir ($rel.Replace("/", "\"))
    $backupParent = Split-Path -Path $backupTarget -Parent
    New-Item -ItemType Directory -Path $backupParent -Force | Out-Null
    Copy-Item -LiteralPath $target -Destination $backupTarget -Force

    Remove-Item -LiteralPath $target -Force
    Write-Host "Removed: $rel"
  }
  $parentDir = Split-Path -Path $target -Parent
  if ((Test-Path -LiteralPath $parentDir) -and -not (Get-ChildItem -LiteralPath $parentDir -Force)) {
    Remove-Item -LiteralPath $parentDir -Force
  }
}

if (Test-Path -LiteralPath $manifestPath) {
  Remove-Item -LiteralPath $manifestPath -Force
}

Write-Host "Uninstall complete."

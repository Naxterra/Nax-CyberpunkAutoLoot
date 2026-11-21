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
$backupDir = ""
$backedUpFiles = @()

if (Test-Path -LiteralPath $manifestPath) {
  $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
  if ($manifest.installedFiles) {
    $relativePaths = @($manifest.installedFiles | ForEach-Object { $_.relativePath })
  }
  if ($manifest.backupDir) {
    $backupDir = [string]$manifest.backupDir
  }
  if ($manifest.backedUpFiles) {
    $backedUpFiles = @($manifest.backedUpFiles)
  }
}

foreach ($rel in $relativePaths) {
  $target = Join-Path $GameDirectory ($rel.Replace("/", "\"))
  if ($backedUpFiles -contains $rel -and $backupDir) {
    $backupSource = Join-Path $backupDir ($rel.Replace("/", "\"))
    if (Test-Path -LiteralPath $backupSource) {
      $parent = Split-Path -Path $target -Parent
      New-Item -ItemType Directory -Path $parent -Force | Out-Null
      Copy-Item -LiteralPath $backupSource -Destination $target -Force
      Write-Host "Restored backup: $rel"
      continue
    }
  }
  if (Test-Path -LiteralPath $target) {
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

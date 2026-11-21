#Requires -Version 7
param(
  [Parameter(Mandatory = $true)]
  [string]$GameDirectory
)

$ErrorActionPreference = "Stop"

$runningGame = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue
if ($runningGame) {
  throw "Cyberpunk2077 is running. Close the game before installing NaxAutoLoot."
}

$repoRoot = $PSScriptRoot
$packageDir = Join-Path $repoRoot "package"
$verificationPath = Join-Path $repoRoot "build\verification.json"

if (-not (Test-Path -LiteralPath $GameDirectory)) {
  throw "Game directory not found: $GameDirectory"
}
if (-not (Test-Path -LiteralPath (Join-Path $GameDirectory "r6")) -or -not (Test-Path -LiteralPath (Join-Path $GameDirectory "bin\x64"))) {
  throw "Target directory does not look like a Cyberpunk 2077 installation: $GameDirectory"
}
if (-not (Test-Path -LiteralPath $verificationPath)) {
  throw "Build verification file missing ($verificationPath). Run build.ps1 before install.ps1."
}

$verification = Get-Content -LiteralPath $verificationPath -Raw | ConvertFrom-Json
$resolvedPackageRoot = [System.IO.Path]::GetFullPath($packageDir).TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
$sourceFiles = @(Get-ChildItem -LiteralPath $packageDir -Recurse -File)

$expectedProps = @($verification.packageFiles.PSObject.Properties)
if ($sourceFiles.Count -ne $expectedProps.Count) {
  throw "Package file count ($($sourceFiles.Count)) does not match build/verification.json ($($expectedProps.Count)). Re-run build.ps1."
}

$fileEntries = @()
foreach ($file in $sourceFiles) {
  $rel = [System.IO.Path]::GetFullPath($file.FullName).Substring($resolvedPackageRoot.Length).Replace("\", "/")
  $expectedHash = $verification.packageFiles.$rel
  $actualHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
  if (-not $expectedHash -or $actualHash -ne $expectedHash) {
    throw "Package hash mismatch for $rel. Re-run build.ps1 before installing."
  }
  $fileEntries += [pscustomobject]@{
    RelativePath = $rel
    SourcePath = $file.FullName
    TargetPath = Join-Path $GameDirectory ($rel.Replace("/", "\"))
    Sha256 = $actualHash
  }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $repoRoot ("build\backups\NaxAutoLoot-$timestamp")
$backedUpFiles = @()
$copiedTargets = @()

try {
  if (Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue) {
    throw "Cyberpunk2077 started during preflight. Installation cancelled."
  }
  foreach ($entry in $fileEntries) {
    if (Test-Path -LiteralPath $entry.TargetPath) {
      $backupTarget = Join-Path $backupDir ($entry.RelativePath.Replace("/", "\"))
      $backupParent = Split-Path -Path $backupTarget -Parent
      New-Item -ItemType Directory -Path $backupParent -Force | Out-Null
      Copy-Item -LiteralPath $entry.TargetPath -Destination $backupTarget -Force
      $backedUpFiles += $entry.RelativePath
    }

    $targetParent = Split-Path -Path $entry.TargetPath -Parent
    New-Item -ItemType Directory -Path $targetParent -Force | Out-Null
    Copy-Item -LiteralPath $entry.SourcePath -Destination $entry.TargetPath -Force
    $copiedTargets += $entry.TargetPath

    $installedHash = (Get-FileHash -LiteralPath $entry.TargetPath -Algorithm SHA256).Hash
    if ($installedHash -ne $entry.Sha256) {
      throw "Installed SHA-256 mismatch at $($entry.TargetPath)."
    }
  }

  $manifest = [ordered]@{
    version = $verification.version
    installedAtUtc = [DateTime]::UtcNow.ToString("o")
    preInstallBackupDir = if ($backedUpFiles.Count -gt 0) { $backupDir } else { "" }
    installedFiles = @($fileEntries | ForEach-Object {
      [ordered]@{
        relativePath = $_.RelativePath
        sha256 = $_.Sha256
      }
    })
  }
  $manifestPath = Join-Path $GameDirectory "NaxAutoLoot.uninstall.json"
  $manifest | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $manifestPath -Encoding utf8NoBOM

  Write-Host "Installed Nax-CyberpunkAutoLoot $($verification.version) into $GameDirectory ($($fileEntries.Count) files verified)."
}
catch {
  Write-Warning "Install failed ($($_.Exception.Message)). Rolling back changes..."
  foreach ($target in $copiedTargets) {
    if (Test-Path -LiteralPath $target) {
      Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
    }
  }
  foreach ($rel in $backedUpFiles) {
    $backupSource = Join-Path $backupDir ($rel.Replace("/", "\"))
    $restoreTarget = Join-Path $GameDirectory ($rel.Replace("/", "\"))
    if (Test-Path -LiteralPath $backupSource) {
      $restoreParent = Split-Path -Path $restoreTarget -Parent
      New-Item -ItemType Directory -Path $restoreParent -Force | Out-Null
      Copy-Item -LiteralPath $backupSource -Destination $restoreTarget -Force
    }
  }
  throw
}

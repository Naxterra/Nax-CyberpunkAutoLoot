#Requires -Version 7
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$GameDirectory,

  [Parameter(Mandatory = $true)]
  [string]$LuaExecutable
)

$ErrorActionPreference = "Stop"

$repoRoot = $PSScriptRoot
$version = "1.2.0"
$packageDir = Join-Path $repoRoot "package"
$buildDir = Join-Path $repoRoot "build"
$distDir = Join-Path $repoRoot "dist"
$testsDir = Join-Path $repoRoot "tests"

$redsFile = Join-Path $packageDir "r6\scripts\NaxAutoLoot\NaxAutoLoot.reds"
$luaFile = Join-Path $packageDir "bin\x64\plugins\cyber_engine_tweaks\mods\NaxAutoLoot\init.lua"
$licenseFile = Join-Path $repoRoot "LICENSE"
$noticesFile = Join-Path $repoRoot "THIRD-PARTY-NOTICES.txt"
$luaTestFile = Join-Path $testsDir "test-lifecycle.lua"

$sccExe = (Resolve-Path -LiteralPath (Join-Path $GameDirectory "engine\tools\scc.exe")).Path
$vanillaCache = Join-Path $GameDirectory "r6\cache\final.redscripts"
$gameScriptsDir = Join-Path $GameDirectory "r6\scripts"
$red4extDir = Join-Path $GameDirectory "red4ext\plugins"

foreach ($required in @($GameDirectory, $LuaExecutable, $sccExe, $vanillaCache, $redsFile, $luaFile, $licenseFile, $noticesFile, $luaTestFile)) {
  if (-not (Test-Path -LiteralPath $required)) {
    throw "Required path does not exist: $required"
  }
}

New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
Get-ChildItem -LiteralPath $buildDir -Force | Where-Object { $_.Name -ne "backups" -and $_.Name -ne "disabled-third-party" } | Remove-Item -Recurse -Force
if (Test-Path -LiteralPath $distDir) {
  Remove-Item -LiteralPath $distDir -Recurse -Force
}
New-Item -ItemType Directory -Path $distDir -Force | Out-Null

function Invoke-RedscriptCheck {
  param(
    [string]$Mode,
    [bool]$IncludeAllGameScripts,
    [string[]]$PluginScripts
  )

  $modeRoot = Join-Path $buildDir ("compile-" + $Mode)
  $scripts = Join-Path $modeRoot "r6\scripts"
  $cache = Join-Path $modeRoot "r6\cache"
  $pathsFile = Join-Path $modeRoot "plugin-scripts.txt"
  $outputCache = Join-Path $cache "final.redscripts.modded"
  $stdoutPath = Join-Path $modeRoot "stdout.txt"
  $stderrPath = Join-Path $modeRoot "stderr.txt"
  $logPath = Join-Path $modeRoot "r6\logs\redscript_rCURRENT.log"

  New-Item -ItemType Directory -Path $scripts, $cache -Force | Out-Null
  if ($IncludeAllGameScripts) {
    Get-ChildItem -LiteralPath $gameScriptsDir -Force | Where-Object { $_.Name -ne "NaxAutoLoot" } | ForEach-Object {
      Copy-Item -LiteralPath $_.FullName -Destination $scripts -Recurse -Force
    }
  }
  else {
    $modSettingsDir = Join-Path $gameScriptsDir "mod_settings"
    if (Test-Path -LiteralPath $modSettingsDir) {
      Copy-Item -LiteralPath $modSettingsDir -Destination $scripts -Recurse -Force
    }
  }

  Copy-Item -LiteralPath (Join-Path $packageDir "r6\scripts\NaxAutoLoot") -Destination $scripts -Recurse -Force
  Copy-Item -LiteralPath $vanillaCache -Destination (Join-Path $cache "final.redscripts") -Force
  $hintsDir = Join-Path $GameDirectory "r6\config\redsUserHints"
  if (Test-Path -LiteralPath $hintsDir) {
    $destHints = Join-Path $modeRoot "r6\config\redsUserHints"
    New-Item -ItemType Directory -Path (Split-Path -Path $destHints -Parent) -Force | Out-Null
    Copy-Item -LiteralPath $hintsDir -Destination $destHints -Recurse -Force
  }
  Set-Content -LiteralPath $pathsFile -Value @($PluginScripts) -Encoding utf8NoBOM

  $stagedCount = @(Get-ChildItem -LiteralPath $scripts -Recurse -File -Filter "*.reds").Count
  Write-Host "Compiling Redscript ($Mode mode, $stagedCount staged script files, $($PluginScripts.Count) plugin scripts)..."

  $process = Start-Process -FilePath $sccExe `
    -ArgumentList @("-compile", ('"' + $scripts + '"'), "-compilePathsFile", ('"' + $pathsFile + '"'), ('"' + $outputCache + '"')) `
    -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath

  if (-not $process.WaitForExit(30000)) {
    $identity = Get-CimInstance Win32_Process -Filter "ProcessId=$($process.Id)" -ErrorAction SilentlyContinue
    if ($identity -and $identity.ExecutablePath -eq $sccExe -and $identity.CommandLine -and $identity.CommandLine.Contains($modeRoot)) {
      Stop-Process -Id $process.Id -Force
      $process.WaitForExit()
    }
    throw "Compiler timed out in $Mode mode. Inspect $modeRoot"
  }

  if (-not (Test-Path -LiteralPath $logPath)) {
    throw "Expected compiler log missing in $Mode mode: $logPath"
  }
  $log = Get-Content -LiteralPath $logPath -Raw
  if ($process.ExitCode -ne 0 -or $log -match "\[ERROR" -or -not (Test-Path -LiteralPath $outputCache)) {
    Get-Content -LiteralPath $logPath -Tail 70 | ForEach-Object { Write-Host $_ }
    throw "Redscript compilation failed in $Mode mode (exit code $($process.ExitCode)). Inspect $modeRoot"
  }

  $naxWarnings = @($log -split "`r?`n" | Where-Object { $_ -match "\[WARN" -and $_ -match "NaxAutoLoot" })
  if ($naxWarnings.Count -gt 0) {
    $naxWarnings | ForEach-Object { Write-Host $_ }
    throw "NaxAutoLoot compiler warnings must be resolved in $Mode mode."
  }
  Write-Host "Redscript $Mode build passed."
}

$pluginScripts = @()
if (Test-Path -LiteralPath $red4extDir) {
  $allPluginScripts = @(Get-ChildItem -LiteralPath $red4extDir -Recurse -File -Filter "*.reds" | Sort-Object FullName | ForEach-Object { $_.FullName })
  $redFuncGameDir = Join-Path $red4extDir "RedFunctions\scripts\game"
  if (Test-Path -LiteralPath $redFuncGameDir) {
    $latestVerDir = Get-ChildItem -LiteralPath $redFuncGameDir -Directory | Sort-Object Name -Descending | Select-Object -First 1
    if ($latestVerDir) {
      $latestPrefix = [System.IO.Path]::GetFullPath($latestVerDir.FullName) + [System.IO.Path]::DirectorySeparatorChar
      $gamePrefix = [System.IO.Path]::GetFullPath($redFuncGameDir) + [System.IO.Path]::DirectorySeparatorChar
      $allPluginScripts = @($allPluginScripts | Where-Object {
        $full = [System.IO.Path]::GetFullPath($_)
        -not $full.StartsWith($gamePrefix, [System.StringComparison]::OrdinalIgnoreCase) -or $full.StartsWith($latestPrefix, [System.StringComparison]::OrdinalIgnoreCase)
      })
    }
  }
  $pluginScripts = $allPluginScripts
}

Invoke-RedscriptCheck -Mode "full" -IncludeAllGameScripts $true -PluginScripts $pluginScripts
Invoke-RedscriptCheck -Mode "minimal" -IncludeAllGameScripts $false -PluginScripts $pluginScripts

Write-Host "Running Lua lifecycle tests..."
& $LuaExecutable $luaTestFile $repoRoot
if ($LASTEXITCODE -ne 0) {
  throw "Lua lifecycle tests failed with exit code $LASTEXITCODE."
}

Write-Host "Running Python contract tests..."
$pyCmd = if (Get-Command py -ErrorAction SilentlyContinue) { "py" } else { "python" }
& $pyCmd -m unittest discover -s $testsDir -v
if ($LASTEXITCODE -ne 0) {
  throw "Python contract tests failed with exit code $LASTEXITCODE."
}

$zipStage = Join-Path $buildDir "zip-stage"
$zipPath = Join-Path $distDir ("Nax-CyberpunkAutoLoot-$version.zip")

New-Item -ItemType Directory -Path $zipStage -Force | Out-Null
Copy-Item -Path (Join-Path $packageDir "*") -Destination $zipStage -Recurse -Force
Copy-Item -LiteralPath $licenseFile -Destination (Join-Path $zipStage "LICENSE") -Force
Copy-Item -LiteralPath $noticesFile -Destination (Join-Path $zipStage "THIRD-PARTY-NOTICES.txt") -Force

Compress-Archive -Path (Join-Path $zipStage "*") -DestinationPath $zipPath -Force

$zipHashes = @()
foreach ($file in (Get-ChildItem -LiteralPath $zipStage -Recurse -File | Sort-Object FullName)) {
  $rel = [IO.Path]::GetRelativePath($zipStage, $file.FullName).Replace("\", "/")
  $zipHashes += [ordered]@{
    path = $rel
    sha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
  }
}

$zip = [IO.Compression.ZipFile]::OpenRead($zipPath)
try {
  $entries = @($zip.Entries | Where-Object { $_.Name -ne "" })
  if ($entries.Count -ne $zipHashes.Count) {
    throw "Archive file count mismatch: expected $($zipHashes.Count), got $($entries.Count)."
  }
  foreach ($item in $zipHashes) {
    $entry = $zip.GetEntry($item.path)
    if (-not $entry) {
      throw "Archive is missing $($item.path)."
    }
    $stream = $entry.Open()
    try {
      $actualHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream))
    }
    finally {
      $stream.Dispose()
    }
    if ($actualHash -ne $item.sha256) {
      throw "Archive readback SHA-256 mismatch for $($item.path)."
    }
  }
}
finally {
  $zip.Dispose()
}

$packageHashes = @{}
foreach ($file in (Get-ChildItem -LiteralPath $packageDir -Recurse -File | Sort-Object FullName)) {
  $rel = [IO.Path]::GetRelativePath($packageDir, $file.FullName).Replace("\", "/")
  $packageHashes[$rel] = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
}

$verification = [ordered]@{
  version = $version
  builtAtUtc = [DateTime]::UtcNow.ToString("o")
  archive = "dist/Nax-CyberpunkAutoLoot-$version.zip"
  archiveSha256 = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash
  packageFiles = $packageHashes
}
$verificationPath = Join-Path $buildDir "verification.json"
$verification | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $verificationPath -Encoding utf8NoBOM

Write-Host "Build, tests, and SHA-256 archive verification succeeded: $zipPath"

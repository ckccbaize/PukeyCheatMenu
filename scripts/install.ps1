param([string]$GameBinDir)
$ErrorActionPreference = "Stop"
if (-not $GameBinDir) { throw "Pass -GameBinDir '...\PUKEY_GODDESS_SHOT_TRICK\Binaries\Win64'." }
$GameBinDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($GameBinDir)
$exe = Join-Path $GameBinDir "PUKEY_GODDESS_SHOT_TRICK-Win64-Shipping.exe"
if (-not (Test-Path $exe)) { throw "Game executable not found: $exe" }
$running = Get-Process -Name "PUKEY_GODDESS_SHOT_TRICK-Win64-Shipping" -ErrorAction SilentlyContinue
foreach ($process in $running) {
    if ($process.Path -and ([IO.Path]::GetFullPath($process.Path) -eq [IO.Path]::GetFullPath($exe))) {
        throw "Close the game before installing PukeyCheatMenu."
    }
}

$source = Join-Path (Split-Path -Parent $PSScriptRoot) "ue4ss\Mods\PukeyCheatMenu"
$modsRoot = Join-Path $GameBinDir "ue4ss\Mods"
$target = Join-Path $modsRoot "PukeyCheatMenu"
$modsTxt = Join-Path $modsRoot "mods.txt"
if (-not (Test-Path (Join-Path $modsRoot "shared\PukeyFramework\PukeyFramework.lua"))) {
    throw "PukeyFramework is required. Existing shared files will not be replaced."
}
if (-not (Test-Path $modsTxt)) { throw "UE4SS mods.txt not found: $modsTxt" }

$stamp = (Get-Date -Format "yyyyMMdd-HHmmss") + "-" + (Get-Random -Maximum 9999).ToString("0000")
$backup = Join-Path $GameBinDir "ue4ss\Backups\PukeyCheatMenu\$stamp"
New-Item -ItemType Directory -Path $backup -Force | Out-Null
if (Test-Path $target) { Copy-Item -Path $target -Destination (Join-Path $backup "PukeyCheatMenu") -Recurse -Force }
Copy-Item -Path $modsTxt -Destination (Join-Path $backup "mods.txt") -Force
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -Path (Join-Path $source "*") -Destination $target -Recurse -Force

$content = [IO.File]::ReadAllText($modsTxt)
$pattern = '(?m)^[ \t]*PukeyCheatMenu[ \t]*:[ \t]*[01][ \t]*\r?$'
if ([regex]::IsMatch($content, $pattern)) {
    $content = [regex]::Replace($content, $pattern, "PukeyCheatMenu : 1")
} elseif ($content -match '(?m)^; Built-in keybinds') {
    $content = $content -replace '(?m)^; Built-in keybinds', "PukeyCheatMenu : 1`r`n`r`n; Built-in keybinds"
} else {
    $content = $content.TrimEnd() + "`r`n`r`nPukeyCheatMenu : 1`r`n"
}
[IO.File]::WriteAllText($modsTxt, $content, (New-Object Text.UTF8Encoding($false)))
if (-not (Test-Path (Join-Path $target "Scripts\main.lua"))) { throw "Installation verification failed." }
Write-Host "PukeyCheatMenu installed: $target" -ForegroundColor Green
Write-Host "Backup: $backup"
Write-Host "Open it from Mod Manager, or use the configurable F1 fallback."

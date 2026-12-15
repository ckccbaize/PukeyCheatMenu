param([string]$GameBinDir)
$ErrorActionPreference = "Stop"
if (-not $GameBinDir) { throw "Pass -GameBinDir '...\PUKEY_GODDESS_SHOT_TRICK\Binaries\Win64'." }
$GameBinDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($GameBinDir)
$exe = Join-Path $GameBinDir "PUKEY_GODDESS_SHOT_TRICK-Win64-Shipping.exe"
if (-not (Test-Path $exe)) { throw "Game executable not found: $exe" }
$running = Get-Process -Name "PUKEY_GODDESS_SHOT_TRICK-Win64-Shipping" -ErrorAction SilentlyContinue
foreach ($process in $running) {
    if ($process.Path -and ([IO.Path]::GetFullPath($process.Path) -eq [IO.Path]::GetFullPath($exe))) {
        throw "Close the game before uninstalling PukeyCheatMenu."
    }
}
$modsRoot = Join-Path $GameBinDir "ue4ss\Mods"
$target = Join-Path $modsRoot "PukeyCheatMenu"
$modsTxt = Join-Path $modsRoot "mods.txt"
$stamp = (Get-Date -Format "yyyyMMdd-HHmmss") + "-" + (Get-Random -Maximum 9999).ToString("0000")
$backup = Join-Path $GameBinDir "ue4ss\Backups\PukeyCheatMenu\$stamp"
New-Item -ItemType Directory -Path $backup -Force | Out-Null
if (Test-Path $target) { Move-Item -Path $target -Destination (Join-Path $backup "PukeyCheatMenu") }
if (Test-Path $modsTxt) {
    Copy-Item -Path $modsTxt -Destination (Join-Path $backup "mods.txt") -Force
    $content = [IO.File]::ReadAllText($modsTxt)
    $pattern = '(?m)^[ \t]*PukeyCheatMenu[ \t]*:[ \t]*[01][ \t]*(?:\r?\n|$)'
    $content = [regex]::Replace($content, $pattern, '')
    [IO.File]::WriteAllText($modsTxt, $content, (New-Object Text.UTF8Encoding($false)))
}
Write-Host "PukeyCheatMenu uninstalled. Backup: $backup" -ForegroundColor Green
Write-Host "Mod Manager, shared framework files, other mods, and game files were not changed."

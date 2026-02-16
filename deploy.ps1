# ============================================
# Gates of Hell Mod Deployment Script
# Copies your mod folder to the game directory
# ============================================

# Common Steam install locations - edit if yours is different
$possiblePaths = @(
    "C:\SteamLibrary\steamapps\common\Call to Arms - Gates of Hell",
    "C:\Program Files (x86)\Steam\steamapps\common\Call to Arms - Gates of Hell",
    "C:\Program Files\Steam\steamapps\common\Call to Arms - Gates of Hell",
    "D:\Steam\steamapps\common\Call to Arms - Gates of Hell",
    "D:\SteamLibrary\steamapps\common\Call to Arms - Gates of Hell",
    "E:\Steam\steamapps\common\Call to Arms - Gates of Hell",
    "E:\SteamLibrary\steamapps\common\Call to Arms - Gates of Hell"
)

$modName = "SticksAndStones"
$sourcePath = Join-Path $PSScriptRoot "mod"

# Find game directory
$gamePath = $null
foreach ($path in $possiblePaths) {
    if (Test-Path $path) {
        $gamePath = $path
        break
    }
}

if (-not $gamePath) {
    Write-Host "Could not find Gates of Hell install directory automatically." -ForegroundColor Yellow
    Write-Host "Common locations checked:"
    foreach ($path in $possiblePaths) {
        Write-Host "  - $path"
    }
    Write-Host ""
    $gamePath = Read-Host "Enter your Gates of Hell install path manually"
    
    if (-not (Test-Path $gamePath)) {
        Write-Host "ERROR: Path does not exist: $gamePath" -ForegroundColor Red
        exit 1
    }
}

$destPath = Join-Path $gamePath "mods\$modName"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Gates of Hell Mod Deployer" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Source:      $sourcePath"
Write-Host "Destination: $destPath"
Write-Host ""

# Create mods directory if it doesn't exist
$modsDir = Join-Path $gamePath "mods"
if (-not (Test-Path $modsDir)) {
    New-Item -ItemType Directory -Path $modsDir -Force | Out-Null
}

# Clean out old deployment first to avoid nested folder issues
if (Test-Path $destPath) {
    Write-Host "Removing old deployment..." -ForegroundColor Yellow
    Remove-Item -Path $destPath -Recurse -Force
}

# Copy mod files
Write-Host "Deploying mod..." -ForegroundColor Yellow
Copy-Item -Path $sourcePath -Destination $destPath -Recurse -Force
Write-Host "Done! Mod deployed to: $destPath" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Launch Gates of Hell"
Write-Host "  2. Go to Extras -> Workshop"
Write-Host "  3. Activate '$modName'"
Write-Host "  4. Restart if you changed textures"
Write-Host ""
Write-Host "Recommended lobby settings for Sticks & Stones:" -ForegroundColor Magenta
Write-Host "  - Mode: Domination"
Write-Host "  - BOTH TEAMS: Germany (mirror balance - this is intentional!)" -ForegroundColor Yellow
Write-Host "  - War Stage: Late (we override availability via the mod)"
Write-Host "  - Total Manpower: Low (forces reliance on zone income)"
Write-Host "  - Unit Timer Factor: 1.5x or higher (slows escalation)"

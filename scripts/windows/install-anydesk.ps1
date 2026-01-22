# AnyDesk Silent Installation Script for Windows
# Run this script in PowerShell as Administrator

param(
    [switch]$Silent
)

$ErrorActionPreference = "Stop"

# AnyDesk download URL (free version)
$downloadUrl = "https://download.anydesk.com/AnyDesk.exe"
$installerPath = "$env:TEMP\AnyDesk.exe"

Write-Host "=== AnyDesk Installation Script ===" -ForegroundColor Cyan

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Warning: Not running as Administrator. Some features may not work." -ForegroundColor Yellow
}

# Download AnyDesk
Write-Host "Downloading AnyDesk from $downloadUrl..." -ForegroundColor Yellow
try {
    Invoke-WebRequest -Uri $downloadUrl -OutFile $installerPath -UseBasicParsing
    Write-Host "Download complete: $installerPath" -ForegroundColor Green
} catch {
    Write-Host "Failed to download AnyDesk: $_" -ForegroundColor Red
    exit 1
}

# Install AnyDesk
Write-Host "Installing AnyDesk..." -ForegroundColor Yellow
if ($Silent) {
    # Silent installation with default settings
    Start-Process -FilePath $installerPath -ArgumentList "--install", "C:\Program Files (x86)\AnyDesk", "--silent" -Wait
} else {
    # Run installer normally (user will see the GUI)
    Start-Process -FilePath $installerPath -Wait
}

Write-Host "AnyDesk installation initiated." -ForegroundColor Green
Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Cyan
Write-Host "1. Open AnyDesk from the Start Menu or Desktop"
Write-Host "2. Note your AnyDesk Address (9-digit number)"
Write-Host "3. Share this address with your support person"
Write-Host "4. When they connect, click 'Accept' to allow access"
Write-Host ""
Write-Host "Your AnyDesk Address will appear in the 'This Desk' section of the AnyDesk window."

# Clean up
if (Test-Path $installerPath) {
    Remove-Item $installerPath -Force
}
